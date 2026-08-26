import { ok, created, errors, readJson, sanitizeText } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { first, run, query } from '../services/db.js';
import { enqueue } from '../services/jobs.js';
import { deleteObject } from '../services/r2.js';
import { invalidateLeaderboard } from '../services/gamification.js';

export async function adminStats(c) {
  const one = async (sql, params = []) => (await first(c.env, sql, params)) || {};
  const users = await one('SELECT COUNT(*) AS n FROM users');
  const banned = await one('SELECT COUNT(*) AS n FROM users WHERE banned = 1');
  const activeToday = await one("SELECT COUNT(*) AS n FROM users WHERE last_active_date = date('now')");
  const lessons = await one('SELECT COUNT(*) AS n FROM lessons');
  const submissions = await one('SELECT COUNT(*) AS n FROM submissions');
  const passedSubs = await one('SELECT COUNT(*) AS n FROM submissions WHERE passed = 1');
  const storage = await one('SELECT COUNT(*) AS n, COALESCE(SUM(size),0) AS bytes FROM files WHERE deleted = 0');
  const jobsQueued = await one("SELECT COUNT(*) AS n FROM jobs WHERE status = 'queued'");
  const jobsError = await one("SELECT COUNT(*) AS n FROM jobs WHERE status = 'error'");
  const openContest = await one("SELECT COUNT(*) AS n FROM contests WHERE status = 'open'");
  return ok({
    users: users.n || 0,
    banned_users: banned.n || 0,
    active_today: activeToday.n || 0,
    lessons: lessons.n || 0,
    submissions: submissions.n || 0,
    pass_rate: submissions.n ? Math.round(((passedSubs.n || 0) / submissions.n) * 100) : 0,
    stored_files: storage.n || 0,
    storage_bytes: storage.bytes || 0,
    jobs_queued: jobsQueued.n || 0,
    jobs_failed: jobsError.n || 0,
    open_contests: openContest.n || 0
  });
}

export async function adminListUsers(c) {
  const q = String(c.query.q || '').trim();
  const limit = Math.min(Number(c.query.limit) || 50, 200);
  const rows = q
    ? await query(
        c.env,
        `SELECT id, username, email, xp, level, streak, role, banned, created_at FROM users
         WHERE username LIKE ? OR email LIKE ? ORDER BY created_at DESC LIMIT ?`,
        [`%${q}%`, `%${q}%`, limit]
      )
    : await query(
        c.env,
        'SELECT id, username, email, xp, level, streak, role, banned, created_at FROM users ORDER BY created_at DESC LIMIT ?',
        [limit]
      );
  return ok({ users: rows.results || [] });
}

export async function adminSetBan(c) {
  const body = await readJson(c);
  const input = validate({ banned: v.boolean() }, body);
  const target = await first(c.env, 'SELECT id, role FROM users WHERE id = ?', [c.params.id]);
  if (!target) throw errors.notFound('User not found');
  if (target.role === 'admin' && input.banned) throw errors.badRequest('Cannot ban an admin');
  await run(c.env, 'UPDATE users SET banned = ? WHERE id = ?', [input.banned ? 1 : 0, target.id]);
  if (input.banned) {
    await run(c.env, 'UPDATE refresh_tokens SET revoked = 1 WHERE user_id = ?', [target.id]);
  }
  return ok({ banned: input.banned });
}

export async function adminResetProgress(c) {
  const target = await first(c.env, 'SELECT id FROM users WHERE id = ?', [c.params.id]);
  if (!target) throw errors.notFound('User not found');
  const batchOps = [
    run(c.env, 'DELETE FROM progress WHERE user_id = ?', [target.id]),
    run(c.env, 'DELETE FROM user_achievements WHERE user_id = ?', [target.id]),
    run(c.env, 'DELETE FROM duels WHERE user_id = ?', [target.id]),
    run(c.env, 'DELETE FROM contest_participants WHERE user_id = ?', [target.id]),
    run(c.env, "UPDATE users SET xp = 0, level = 1, streak = 0, longest_streak = 0, last_active_date = NULL WHERE id = ?", [target.id])
  ];
  await Promise.all(batchOps);
  await invalidateLeaderboard(c.env);
  return ok({ reset: true });
}

export async function adminCreateLesson(c) {
  const body = await readJson(c);
  const input = validate({
    language: v.string({ min: 2, max: 20 }),
    level_num: v.number({ min: 1, max: 100, int: true }),
    title: v.string({ min: 3, max: 120 }),
    theory: v.string({ min: 20, max: 8000 }),
    example_code: v.string({ max: 8000 })
  }, body);
  const result = await run(c.env, 'INSERT INTO lessons (language, level_num, title, theory, example_code) VALUES (?, ?, ?, ?, ?)', [
    input.language, input.level_num, sanitizeText(input.title, 120), input.theory, input.example_code
  ]);
  return created({ lesson_id: result.meta?.last_row_id });
}

export async function adminUpdateLesson(c) {
  const body = await readJson(c);
  const input = validate({
    title: v.string({ min: 3, max: 120, optional: true }),
    theory: v.string({ min: 20, max: 8000, optional: true }),
    example_code: v.string({ max: 8000, optional: true }),
    level_num: v.number({ min: 1, max: 100, int: true, optional: true })
  }, body);
  const lesson = await first(c.env, 'SELECT id FROM lessons WHERE id = ?', [Number(c.params.id)]);
  if (!lesson) throw errors.notFound('Lesson not found');
  await run(
    c.env,
    `UPDATE lessons SET title = COALESCE(?, title), theory = COALESCE(?, theory),
     example_code = COALESCE(?, example_code), level_num = COALESCE(?, level_num) WHERE id = ?`,
    [
      input.title !== undefined ? sanitizeText(input.title, 120) : null,
      input.theory ?? null,
      input.example_code ?? null,
      input.level_num ?? null,
      lesson.id
    ]
  );
  return ok({ updated: true });
}

export async function adminDeleteLesson(c) {
  const lesson = await first(c.env, 'SELECT id FROM lessons WHERE id = ?', [Number(c.params.id)]);
  if (!lesson) throw errors.notFound('Lesson not found');
  await run(c.env, 'DELETE FROM lessons WHERE id = ?', [lesson.id]);
  return ok({ deleted: true });
}

export async function adminCreateChallenge(c) {
  const body = await readJson(c);
  const input = validate({
    lesson_id: v.number({ min: 1, int: true }),
    type: v.enum(['mcq', 'output', 'complete', 'fix', 'order']),
    prompt: v.string({ min: 5, max: 500 }),
    payload_json: v.string({ min: 2, max: 20000 }),
    solution_json: v.string({ min: 2, max: 20000 }),
    tests_json: v.string({ max: 40000 }),
    hint: v.string({ max: 300 }),
    xp_reward: v.number({ min: 1, max: 500, int: true })
  }, body);
  for (const field of ['payload_json', 'solution_json', 'tests_json']) {
    try {
      JSON.parse(input[field]);
    } catch {
      throw errors.badRequest(`${field} must be valid JSON`);
    }
  }
  const result = await run(
    c.env,
    'INSERT INTO challenges (lesson_id, type, prompt, payload_json, solution_json, tests_json, hint, hint_cost, xp_reward) VALUES (?, ?, ?, ?, ?, ?, ?, 15, ?)',
    [input.lesson_id, input.type, input.prompt, input.payload_json, input.solution_json, input.tests_json || '[]', input.hint, input.xp_reward]
  );
  return created({ challenge_id: result.meta?.last_row_id });
}

export async function adminDeleteChallenge(c) {
  const challenge = await first(c.env, 'SELECT id FROM challenges WHERE id = ?', [Number(c.params.id)]);
  if (!challenge) throw errors.notFound('Challenge not found');
  await run(c.env, 'DELETE FROM challenges WHERE id = ?', [challenge.id]);
  return ok({ deleted: true });
}

export async function adminListLessons(c) {
  const rows = await query(
    c.env,
    `SELECT l.id, l.language, l.level_num, l.title, COUNT(ch.id) AS challenge_count
     FROM lessons l LEFT JOIN challenges ch ON ch.lesson_id = l.id
     GROUP BY l.id ORDER BY l.language, l.level_num LIMIT 300`
  );
  return ok({ lessons: rows.results || [] });
}

export async function adminStorage(c) {
  const byKind = await query(
    c.env,
    `SELECT kind, COUNT(*) AS count, COALESCE(SUM(size),0) AS bytes FROM files WHERE deleted = 0 GROUP BY kind`
  );
  const orphans = await query(
    c.env,
    `SELECT key, kind, size, created_at FROM files f WHERE deleted = 0 AND (
       (kind = 'avatar' AND NOT EXISTS (SELECT 1 FROM users u WHERE u.avatar_key = f.key))
       OR (kind = 'attachment' AND NOT EXISTS (SELECT 1 FROM messages m WHERE m.attachment_key = f.key))
       OR (kind = 'snippet' AND NOT EXISTS (SELECT 1 FROM snippets s WHERE s.file_key = f.key))
       OR (kind IN ('export','temp') AND f.created_at < datetime('now', '-7 days'))
     ) LIMIT 200`
  );
  return ok({
    by_kind: byKind.results || [],
    orphan_candidates: orphans.results || [],
    orphan_bytes: (orphans.results || []).reduce((sum, r) => sum + (r.size || 0), 0)
  });
}

export async function adminCleanupStorage(c) {
  const job = await enqueue(c.env, 'storage_cleanup', {});
  return ok({ job_id: job.id, queued: job.queued, message: 'Orphan cleanup scheduled.' });
}

export async function adminJobs(c) {
  const status = c.query.status;
  const rows = status
    ? await query(c.env, 'SELECT * FROM jobs WHERE status = ? ORDER BY created_at DESC LIMIT 100', [status])
    : await query(c.env, 'SELECT * FROM jobs ORDER BY created_at DESC LIMIT 100');
  return ok({ jobs: rows.results || [] });
}

export async function adminRetryJob(c) {
  const job = await first(c.env, 'SELECT * FROM jobs WHERE id = ? AND status = ?', [c.params.jobId, 'error']);
  if (!job) throw errors.notFound('Failed job not found');
  await enqueue(c.env, job.type, JSON.parse(job.payload_json || '{}'));
  return ok({ requeued: true });
}

export async function adminTriggerContest(c) {
  const job = await enqueue(c.env, 'create_weekly_contest', { force: true });
  return ok({ job_id: job.id, message: 'Weekly contest creation queued.' });
}

export async function adminFinalizeContests(c) {
  const ended = await query(
    c.env,
    "SELECT id FROM contests WHERE ends_at < datetime('now') AND status = 'open'"
  );
  for (const contest of ended.results || []) {
    await run(c.env, "UPDATE contests SET status = 'closed' WHERE id = ?", [contest.id]);
    await awardPodiumAchievements(c.env, contest.id);
  }
  return ok({ closed: (ended.results || []).length });
}

async function awardPodiumAchievements(env, contestId) {
  const top3 = await query(
    env,
    `SELECT user_id FROM contest_participants WHERE contest_id = ? ORDER BY score DESC, finished_at ASC LIMIT 3`,
    [contestId]
  );
  for (const row of top3.results || []) {
    const has = await first(env, 'SELECT 1 AS x FROM user_achievements WHERE user_id = ? AND achievement_code = ?', [row.user_id, 'CONTEST_TOP3']);
    if (has) continue;
    await run(env, 'INSERT OR IGNORE INTO user_achievements (user_id, achievement_code) VALUES (?, ?)', [row.user_id, 'CONTEST_TOP3']);
    await run(
      env,
      "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'contest', ?, ?, '/contests')",
      [row.user_id, 'You finished top 3 in a weekly contest', 'Podium badge unlocked with bonus XP.']
    );
    await run(env, 'UPDATE users SET xp = xp + 250 WHERE id = ?', [row.user_id]);
  }
}
