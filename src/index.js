import { config } from './config.js';
import { buildApiRouter } from './routes/api.js';
import { withErrors } from './router.js';
import { optionalAuth } from './middleware/auth.js';
import { enforceOrigin, csrfProtection, issueCsrfCookie } from './middleware/csrf.js';
import { rateLimit } from './middleware/ratelimit.js';
import { securityHeaders, corsHeaders } from './middleware/common.js';
import { fail, parseCookies } from './utils/http.js';
import { logger } from './utils/logger.js';
import { first, run, query } from './services/db.js';
import { enqueue, markDone, markError } from './services/jobs.js';
import { putObject } from './services/r2.js';
import { levelProgress } from './services/gamification.js';
import { sha256Hex } from './utils/crypto.js';

const router = buildApiRouter();
const handleApi = withErrors(async c => {
  const res = await router.dispatch(c);
  return applyCookies(c, securityHeaders(corsHeaders(c.env, c.req, res)));
});

function applyCookies(c, res) {
  for (const cookie of c.setCookies || []) {
    res.headers.append('Set-Cookie', cookie);
  }
  return res;
}

async function createContext(request, env, ctx) {
  const url = new URL(request.url);
  const c = {
    req: request,
    env,
    ctx,
    url,
    query: Object.fromEntries(url.searchParams.entries()),
    params: {},
    user: null,
    setCookies: [],
    responseStatus: 200
  };
  c.json = (data, status = 200) => {
    c.responseStatus = status;
    return Response.json(data, { status });
  };
  return c;
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);

    if (request.method === 'OPTIONS') {
      return corsHeaders(env, request, new Response(null, { status: 204 }));
    }

    if (!url.pathname.startsWith('/api/') && !url.pathname.startsWith('/files/')) {
      try {
        const asset = await env.ASSETS.fetch(request);
        if (asset.status !== 404) return asset;
        const notFound = await env.ASSETS.fetch(new Request(new URL('/404.html', url), { method: 'GET' }));
        return new Response(notFound.body, { status: 404, headers: notFound.headers });
      } catch {
        return new Response('Static assets unavailable', { status: 503 });
      }
    }

    if (url.pathname.startsWith('/api/')) {
      const c = await createContext(request, env, ctx);
      try {
        await enforceOrigin(request);
        c.user = await optionalAuth(c);
        await rateLimit(c);
        await csrfProtection(c);
        if ((request.method === 'GET' || request.method === 'HEAD') && url.pathname.startsWith('/api/v1/')) {
          const csrfCookie = issueCsrfCookie(c);
          if (csrfCookie) c.setCookies.push(csrfCookie);
        }
        const res = await handleApi(c);
        c.responseStatus = res.status;
        logger.info('request', {
          requestId: crypto.randomUUID(),
          method: request.method,
          path: url.pathname,
          status: res.status,
          userId: c.user?.id
        });
        return res;
      } catch (err) {
        logger.error('fetch_failed', { path: url.pathname, message: err.message });
        return securityHeaders(corsHeaders(env, request, fail(err)));
      }
    }

    const c = await createContext(request, env, ctx);
    try {
      c.user = await optionalAuth(c);
      await rateLimit(c);
      return await handleApi(c);
    } catch (err) {
      return securityHeaders(fail(err));
    }
  },

  async scheduled(event, env, ctx) {
    const cron = event.cron;
    logger.info('cron_triggered', { cron });

    if (cron === '0 12 * * 1') {
      await createWeeklyContest(env);
    }
    await refreshLeaderboards(env);
    await closeEndedContests(env);
    await queueStreakReminders(env);
    await cleanupOldJobs(env);
  },

  async queue(batch, env, ctx) {
    for (const message of batch.messages) {
      const { jobId, type, payload } = message.body;
      try {
        const result = await processJob(env, type, payload || {});
        if (jobId) {
          const serialized = typeof result === 'string' ? result : JSON.stringify(result ?? '');
          await markDone(env, jobId, serialized === '""' ? '' : serialized);
        }
        message.ack();
      } catch (err) {
        logger.error('queue_job_failed', { type, message: err.message });
        if (jobId) await markError(env, jobId, err.message);
        message.retry();
      }
    }
  }
};

async function processJob(env, type, payload) {
  switch (type) {
    case 'pdf_export':
      return generateResumePdf(env, payload.userId);
    case 'storage_cleanup':
      return cleanupOrphanedFiles(env);
    case 'leaderboard_refresh':
      return refreshLeaderboards(env);
    case 'create_weekly_contest':
      return createWeeklyContest(env);
    case 'achievement_detected':
      return notifyAchievements(env, payload.userId, payload.achievements || []);
    case 'comment_notification':
      return deliverWebhook(env, 'comment', payload);
    case 'email_notification':
      return deliverWebhook(env, 'email', payload);
    case 'streak_reminders':
      return queueStreakReminders(env);
    default:
      logger.warn('unknown_job_type', { type });
  }
}

async function generateResumePdf(env, userId) {
  if (typeof env.PDF_SERVICE === 'undefined' || !env.PDF_SERVICE) {
    throw new Error('PDF service binding not configured');
  }
  const user = await first(env, 'SELECT username, xp, level, streak FROM users WHERE id = ?', [userId]);
  if (!user) throw new Error('User missing');
  const mastery = await query(
    env,
    `SELECT l.language AS language, COUNT(*) AS total, SUM(CASE WHEN p.passed = 1 THEN 1 ELSE 0 END) AS passed
     FROM lessons l LEFT JOIN progress p ON p.lesson_id = l.id AND p.user_id = ?1 GROUP BY l.language`,
    [userId]
  );
  const achievements = await query(
    env,
    `SELECT a.name, a.description FROM user_achievements ua JOIN achievements a ON a.code = ua.achievement_code WHERE ua.user_id = ?1`,
    [userId]
  );
  const report = {
    username: user.username,
    generated_at: new Date().toISOString(),
    stats: levelProgress(user.xp),
    streak: user.streak,
    languages: mastery.results || [],
    achievements: achievements.results || []
  };
  const pdfResponse = await env.PDF_SERVICE.fetch('https://pdf/render', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(report)
  });
  if (!pdfResponse.ok) throw new Error(`PDF service returned ${pdfResponse.status}`);
  const pdfBytes = await pdfResponse.arrayBuffer();
  const key = `exports/${crypto.randomUUID()}.pdf`;
  await putObject(env, {
    key, body: pdfBytes, mime: 'application/pdf', userId, kind: 'export',
    originalName: `${user.username}-progress-resume.pdf`, size: pdfBytes.byteLength, isPublic: false
  });
  await run(
    env,
    "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'export', ?, ?, '/profile')",
    [userId, 'Your progress resume is ready', 'Download link valid for 10 minutes.']
  );
  return { file_key: key };
}

async function cleanupOrphanedFiles(env) {
  const orphans = await query(
    env,
    `SELECT key FROM files f WHERE deleted = 0 AND (
       (kind = 'avatar' AND NOT EXISTS (SELECT 1 FROM users u WHERE u.avatar_key = f.key))
       OR (kind = 'attachment' AND NOT EXISTS (SELECT 1 FROM messages m WHERE m.attachment_key = f.key))
       OR (kind = 'snippet' AND NOT EXISTS (SELECT 1 FROM snippets s WHERE s.file_key = f.key))
       OR (kind IN ('export','temp') AND f.created_at < datetime('now', '-7 days'))
     ) LIMIT 500`
  );
  let removed = 0;
  for (const row of orphans.results || []) {
    try {
      await env.STORAGE.delete(row.key);
      await run(env, 'UPDATE files SET deleted = 1 WHERE key = ?', [row.key]);
      removed++;
    } catch {}
  }
  logger.info('storage_cleanup_done', { removed });
  return { removed };
}

async function refreshLeaderboards(env) {
  const top = await query(
    env,
    'SELECT username, xp, level, streak FROM users WHERE banned = 0 ORDER BY xp DESC LIMIT 100'
  );
  if (env.CACHE) {
    await env.CACHE.put('leaderboard:global:xp', JSON.stringify(top.results || []), { expirationTtl: 86400 });
  }
  return { refreshed: true };
}

export async function createWeeklyContest(env, force = false) {
  if (!force) {
    const weekLabel = currentWeekLabel();
    const existing = await first(env, 'SELECT id FROM contests WHERE week_label = ?', [weekLabel]);
    if (existing) return { created: false };
  }
  const pool = await query(env, "SELECT id FROM challenges WHERE type IN ('mcq','output','order')");
  const ids = (pool.results || []).map(r => r.id);
  const picked = [];
  while (picked.length < Math.min(5, ids.length)) {
    const idx = crypto.getRandomValues(new Uint32Array(1))[0] % ids.length;
    if (!picked.includes(ids[idx])) picked.push(ids[idx]);
  }
  const now = new Date();
  const endsAt = new Date(now.getTime() + 7 * 86400000).toISOString().replace('T', ' ').slice(0, 19);
  const startsAt = now.toISOString().replace('T', ' ').slice(0, 19);
  await run(
    env,
    "INSERT OR IGNORE INTO contests (title, week_label, starts_at, ends_at, challenge_ids_json, status) VALUES (?, ?, ?, ?, ?, 'open')",
    [`Weekly Contest ${currentWeekLabel()}`, currentWeekLabel(), startsAt, endsAt, JSON.stringify(picked)]
  );
  logger.info('contest_created', { week: currentWeekLabel() });
  return { created: true };
}

function currentWeekLabel() {
  const now = new Date();
  const target = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
  const dayNum = (target.getUTCDay() + 6) % 7;
  target.setUTCDate(target.getUTCDate() - dayNum + 3);
  const firstThursday = new Date(Date.UTC(target.getUTCFullYear(), 0, 4));
  const week = 1 + Math.round(((target - firstThursday) / 86400000 - 3 + ((firstThursday.getUTCDay() + 6) % 7)) / 7);
  return `${target.getUTCFullYear()}-W${String(week).padStart(2, '0')}`;
}

async function closeEndedContests(env) {
  const ended = await query(
    env,
    "SELECT id FROM contests WHERE ends_at < datetime('now') AND status = 'open'"
  );
  for (const contest of ended.results || []) {
    await run(env, "UPDATE contests SET status = 'closed' WHERE id = ?", [contest.id]);
    const top3 = await query(
      env,
      'SELECT user_id FROM contest_participants WHERE contest_id = ? ORDER BY score DESC, finished_at ASC LIMIT 3',
      [contest.id]
    );
    for (const row of top3.results || []) {
      const has = await first(env, 'SELECT 1 AS x FROM user_achievements WHERE user_id = ? AND achievement_code = ?', [
        row.user_id, 'CONTEST_TOP3'
      ]);
      if (!has) {
        await run(env, 'INSERT OR IGNORE INTO user_achievements (user_id, achievement_code) VALUES (?, ?)', [row.user_id, 'CONTEST_TOP3']);
        await run(env, 'UPDATE users SET xp = xp + 250 WHERE id = ?', [row.user_id]);
      }
    }
    const participants = await query(
      env,
      'SELECT DISTINCT user_id FROM contest_participants WHERE contest_id = ?',
      [contest.id]
    );
    for (const p of participants.results || []) {
      await run(
        env,
        "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'contest', ?, ?, '/contests')",
        [p.user_id, `Contest results are in`, 'Check where you landed on the weekly leaderboard.']
      );
    }
  }
  return { closed: (ended.results || []).length };
}

async function queueStreakReminders(env) {
  const atRisk = await query(
    env,
    `SELECT id, streak FROM users
     WHERE banned = 0 AND streak >= 2 AND last_active_date = date('now', '-1 day') LIMIT 500`
  );
  let queued = 0;
  for (const user of atRisk.results || []) {
    await run(
      env,
      "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'streak', ?, ?, '/dashboard')",
      [user.id, `Keep your ${user.streak} day streak alive`, 'Complete one lesson today to continue your streak.']
    );
    await enqueue(env, 'email_notification', {
      kind: 'streak_reminder',
      userId: user.id,
      streak: user.streak
    });
    queued++;
  }
  return { queued };
}

async function notifyAchievements(env, userId, achievements) {
  for (const name of achievements) {
    await run(
      env,
      "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'achievement', ?, ?, '/profile')",
      [userId, `Achievement unlocked: ${name}`, 'Bonus XP has been added to your account.']
    );
  }
}

async function deliverWebhook(env, kind, payload) {
  const webhookUrl = env.EMAIL_WEBHOOK_URL;
  if (!webhookUrl) {
    logger.info('webhook_skipped', { kind, reason: 'EMAIL_WEBHOOK_URL not configured' });
    return { skipped: true };
  }
  const res = await fetch(webhookUrl, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ kind, ...payload })
  });
  if (!res.ok) throw new Error(`Webhook returned ${res.status}`);
  return { delivered: true };
}

async function cleanupOldJobs(env) {
  await run(env, "DELETE FROM jobs WHERE created_at < datetime('now', '-30 days')");
}
