import { first, run, query } from '../services/db.js';
import { ok, errors, readJson, readBody, sanitizeText } from '../utils/http.js';
import { v, validate, validateFileUpload } from '../utils/validate.js';
import { hashPassword, verifyPassword } from '../utils/crypto.js';
import { validateImage } from '../utils/image.js';
import { config } from '../config.js';
import { levelProgress, masteryForUser } from '../services/gamification.js';
import { putObject, deleteObject } from '../services/r2.js';

const LANGUAGES = ['javascript', 'python', 'html', 'css', 'sql', 'php', 'java', 'kotlin', 'xml'];

export async function getProfile(c) {
  const username = c.params.username;
  const user = await first(
    c.env,
    'SELECT id, username, role, bio, avatar_key, xp, level, streak, longest_streak, created_at FROM users WHERE username = ? AND banned = 0',
    [username]
  );
  if (!user) throw errors.notFound('User not found');
  const achievements = await query(
    c.env,
    `SELECT a.code, a.name, a.description, a.icon, ua.earned_at
     FROM user_achievements ua JOIN achievements a ON a.code = ua.achievement_code
     WHERE ua.user_id = ? ORDER BY ua.earned_at DESC`,
    [user.id]
  );
  const snippetCount = await first(c.env, "SELECT COUNT(*) AS n FROM snippets WHERE user_id = ? AND is_public = 1", [user.id]);
  const friendCount = await first(
    c.env,
    "SELECT COUNT(*) AS n FROM friendships WHERE status = 'accepted' AND (requester_id = ? OR addressee_id = ?)",
    [user.id, user.id]
  );
  let relation = null;
  if (c.user && c.user.id !== user.id) {
    relation = await first(
      c.env,
      `SELECT id, status, requester_id FROM friendships
       WHERE (requester_id = ? AND addressee_id = ?) OR (requester_id = ? AND addressee_id = ?)`,
      [c.user.id, user.id, user.id, c.user.id]
    );
  }
  return ok({
    profile: {
      id: user.id,
      username: user.username,
      role: user.role,
      accent: (await first(c.env, 'SELECT accent FROM wallets WHERE user_id = ?', [user.id]))?.accent || 'lime',
      bio: user.bio || '',
      avatar_url: user.avatar_key ? `/files/${user.avatar_key}` : null,
      ...levelProgress(user.xp),
      streak: user.streak,
      longest_streak: user.longest_streak,
      created_at: user.created_at
    },
    achievements: achievements.results || [],
    public_snippets: snippetCount?.n || 0,
    friends: friendCount?.n || 0,
    viewer_relation: relation
      ? { id: relation.id, status: relation.status, direction: relation.requester_id === (c.user?.id) ? 'outgoing' : 'incoming' }
      : null
  });
}

export async function updateMe(c) {
  const body = await readJson(c);
  const input = validate({
    bio: v.string({ min: 0, max: 500, optional: true }),
    theme: v.enum(['dark', 'light'], { optional: true })
  }, body);
  if (input.bio !== undefined) {
    await run(c.env, 'UPDATE users SET bio = ? WHERE id = ?', [sanitizeText(input.bio, 500), c.user.id]);
  }
  if (input.theme !== undefined) {
    const settings = JSON.parse(c.user.settings_json || '{}');
    settings.theme = input.theme;
    await run(c.env, 'UPDATE users SET settings_json = ? WHERE id = ?', [JSON.stringify(settings), c.user.id]);
  }
  return ok({ updated: true });
}

export async function changePassword(c) {
  const cfg = config(c.env);
  const body = await readJson(c);
  const input = validate({
    current_password: v.string({ min: 1, max: 128 }),
    new_password: v.string({ min: 8, max: 128 })
  }, body);
  const row = await first(c.env, 'SELECT password_hash FROM users WHERE id = ?', [c.user.id]);
  if (!(await verifyPassword(input.current_password, row.password_hash, cfg.pbkdf2Iterations))) {
    throw errors.unauthorized('Current password is incorrect');
  }
  await run(c.env, 'UPDATE users SET password_hash = ? WHERE id = ?', [
    await hashPassword(input.new_password, cfg.jwtSecret, cfg.pbkdf2Iterations), c.user.id
  ]);
  await run(c.env, 'UPDATE refresh_tokens SET revoked = 1 WHERE user_id = ?', [c.user.id]);
  return ok({ changed: true });
}

export async function uploadAvatar(c) {
  const contentType = c.req.headers.get('Content-Type') || '';
  const allowed = ['image/png', 'image/jpeg', 'image/webp'];
  validateFileUpload({
    mime: contentType,
    size: Number(c.req.headers.get('Content-Length') || 0),
    allowedMimes: allowed,
    maxSize: config(c.env).maxAvatarBytes
  });
  const buf = await readBody(c, config(c.env).maxAvatarBytes);
  validateFileUpload({ mime: contentType, size: buf.byteLength, allowedMimes: allowed, maxSize: config(c.env).maxAvatarBytes });

  validateImage(buf, contentType);

  if (typeof c.env.IMAGE_SERVICE !== 'undefined' && c.env.IMAGE_SERVICE) {
    try {
      const check = await c.env.IMAGE_SERVICE.fetch('https://img/inspect', {
        method: 'POST',
        body: buf,
        headers: { 'Content-Type': contentType }
      });
      if (!check.ok) throw errors.badRequest('Image could not be processed');
    } catch (err) {
      if (err.status === 400) throw err;
      throw errors.unavailable('Image validation is temporarily unavailable');
    }
  }

  const ext = contentType === 'image/png' ? 'png' : contentType === 'image/webp' ? 'webp' : 'jpg';
  const key = `avatars/${crypto.randomUUID()}.${ext}`;
  if (c.user.avatar_key) await deleteObject(c.env, c.user.avatar_key).catch(() => {});
  await putObject(c.env, {
    key, body: buf, mime: contentType, userId: c.user.id, kind: 'avatar',
    originalName: c.req.headers.get('X-Filename') || key, size: buf.byteLength, isPublic: true
  });
  await run(c.env, 'UPDATE users SET avatar_key = ? WHERE id = ?', [key, c.user.id]);
  return ok({ avatar_url: `/files/${key}`, key });
}

export async function deleteAvatar(c) {
  if (c.user.avatar_key) {
    await deleteObject(c.env, c.user.avatar_key).catch(() => {});
    await run(c.env, 'UPDATE users SET avatar_key = NULL WHERE id = ?', [c.user.id]);
  }
  return ok({ deleted: true });
}

export async function leaderboard(c) {
  const scope = c.query.scope === 'friends' ? 'friends' : 'global';
  const metric = c.query.metric === 'streak' ? 'streak' : 'xp';
  const limit = Math.min(Number(c.query.limit) || 50, 100);

  let rows;
  if (scope === 'friends' && c.user) {
    rows = await query(
      c.env,
      `SELECT u.username, u.role, u.avatar_key, u.xp, u.level, u.streak FROM users u
       WHERE u.banned = 0 AND u.id IN (
         SELECT CASE WHEN requester_id = ? THEN addressee_id ELSE requester_id END
         FROM friendships WHERE status = 'accepted' AND (requester_id = ? OR addressee_id = ?)
       )
       ORDER BY ${metric === 'xp' ? 'u.xp DESC' : 'u.streak DESC'} LIMIT ?`,
      [c.user.id, c.user.id, c.user.id, limit]
    );
  } else {
    rows = await query(
      c.env,
      `SELECT username, role, avatar_key, xp, level, streak FROM users WHERE banned = 0
       ORDER BY ${metric === 'xp' ? 'xp DESC' : 'streak DESC'} LIMIT ?`,
      [limit]
    );
  }
  return ok({
    scope,
    metric,
    entries: (rows.results || []).map((u, i) => ({
      rank: i + 1,
      username: u.username,
      role: u.role,
      avatar_url: u.avatar_key ? `/files/${u.avatar_key}` : null,
      xp: u.xp,
      level: u.level,
      streak: u.streak
    }))
  });
}

export async function dashboard(c) {
  const userId = c.user.id;
  const masteryRows = await masteryForUser(c.env, userId);
  const masteryByLang = Object.fromEntries(masteryRows.map(m => [m.language, m]));

  const courses = LANGUAGES.map(lang => {
    const m = masteryByLang[lang] || { total: 10, passed: 0, percent: 0 };
    return { language: lang, total_levels: m.total, passed: m.passed, percent: m.percent };
  });

  const nextLesson = await first(
    c.env,
    `SELECT l.id, l.language, l.level_num, l.title FROM lessons l
     WHERE l.level_num BETWEEN 1 AND 400 AND NOT EXISTS (SELECT 1 FROM progress p WHERE p.lesson_id = l.id AND p.user_id = ? AND p.passed = 1)
       AND (l.level_num = 1
            OR EXISTS (SELECT 1 FROM progress pp JOIN lessons pl ON pl.id = pp.lesson_id
                       WHERE pl.language = l.language AND pl.level_num = l.level_num - 1
                         AND pp.user_id = ? AND pp.passed = 1))
     ORDER BY CASE l.language ${LANGUAGES.map((l, i) => `WHEN '${l}' THEN ${i}`).join(' ')} END,
              l.level_num ASC LIMIT 1`,
    [userId, userId]
  );

  const rankRow = await first(
    c.env,
    'SELECT COUNT(*) + 1 AS rank FROM users WHERE banned = 0 AND xp > (SELECT xp FROM users WHERE id = ?)',
    [userId]
  );

  const dailyDone = await first(
    c.env,
    `SELECT 1 AS x FROM submissions s JOIN challenges ch ON ch.id = s.challenge_id
     JOIN lessons l ON l.id = ch.lesson_id
     WHERE s.user_id = ? AND s.passed = 1 AND date(s.created_at) = date('now') LIMIT 1`,
    [userId]
  );

  return ok({
    stats: { ...levelProgress(c.user.xp), streak: c.user.streak, longest_streak: c.user.longest_streak },
    rank: rankRow?.rank || null,
    courses,
    recommended_lesson: nextLesson || null,
    daily_challenge_completed: Boolean(dailyDone)
  });
}

export async function skillTree(c) {
  const mastery = await masteryForUser(c.env, c.user.id);
  const tiers = mastery.map(m => {
    const tier = m.percent >= 100 ? 'master' : m.percent >= 50 ? 'adept' : m.percent >= 20 ? 'apprentice' : 'novice';
    return { ...m, tier };
  });
  return ok({ languages: tiers });
}
