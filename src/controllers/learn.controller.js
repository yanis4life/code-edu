import { first, run, query } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { grade, publicChallengeView } from '../services/grader.js';
import { awardXp, touchStreak, levelProgress, evaluateAchievements } from '../services/gamification.js';
import { enqueue } from '../services/jobs.js';

const LANGUAGES = ['javascript', 'python', 'html', 'css', 'sql', 'php', 'java', 'kotlin', 'xml'];
const LANG_META = {
  javascript: { name: 'JavaScript', accent: '#f0db4f' },
  python: { name: 'Python', accent: '#4b8bbe' },
  html: { name: 'HTML', accent: '#e34c26' },
  css: { name: 'CSS', accent: '#264de4' },
  sql: { name: 'SQL', accent: '#00758f' },
  php: { name: 'PHP', accent: '#777bb3' },
  java: { name: 'Java', accent: '#f89820' },
  kotlin: { name: 'Kotlin', accent: '#7f52ff' },
  xml: { name: 'XML', accent: '#ff6600' }
};

export async function listLanguages(c) {
  const rows = await query(
    c.env,
    `SELECT language, COUNT(*) AS total,
       SUM(CASE WHEN p.passed = 1 THEN 1 ELSE 0 END) AS passed
     FROM lessons l
     LEFT JOIN progress p ON p.lesson_id = l.id AND p.user_id = ?
     WHERE l.level_num BETWEEN 1 AND 400
     GROUP BY language`,
    [c.user?.id || '']
  );
  const byLang = Object.fromEntries((rows.results || []).map(r => [r.language, r]));
  return ok({
    languages: LANGUAGES.map(slug => ({
      slug,
      name: LANG_META[slug].name,
      accent: LANG_META[slug].accent,
      total_levels: byLang[slug]?.total || 0,
      passed: byLang[slug]?.passed || 0
    }))
  });
}

async function lessonWithUnlockState(c, lesson) {
  const prev = lesson.level_num > 1
    ? await first(
        c.env,
        `SELECT p.passed FROM lessons pl LEFT JOIN progress p ON p.lesson_id = pl.id AND p.user_id = ?
         WHERE pl.language = ? AND pl.level_num = ?`,
        [c.user.id, lesson.language, lesson.level_num - 1]
      )
    : null;
  const unlocked = !c.user ? lesson.level_num === 1 : lesson.level_num === 1 || (prev && prev.passed === 1);
  return Boolean(unlocked);
}

export async function listLevels(c) {
  const slug = c.params.slug;
  if (!LANGUAGES.includes(slug)) throw errors.notFound('Unknown language');
  const rows = await query(
    c.env,
    `SELECT l.id, l.level_num, l.title, l.difficulty, p.passed, p.attempts
     FROM lessons l LEFT JOIN progress p ON p.lesson_id = l.id AND p.user_id = ?
     WHERE l.language = ? AND l.level_num BETWEEN 1 AND 400 ORDER BY l.level_num`,
    [c.user?.id || '', slug]
  );
  const levels = [];
  let prevPassed = true;
  for (const row of rows.results || []) {
    const unlocked = c.user ? prevPassed : row.level_num === 1;
    levels.push({
      id: row.id,
      level_num: row.level_num,
      title: row.title,
      difficulty: row.difficulty || 'beginner',
      passed: Boolean(row.passed),
      attempts: row.attempts || 0,
      unlocked: Boolean(unlocked)
    });
    prevPassed = Boolean(row.passed);
  }
  return ok({ language: slug, levels });
}

export async function getLesson(c) {
  const id = Number(c.params.id);
  const lesson = await first(c.env, 'SELECT * FROM lessons WHERE id = ? AND level_num BETWEEN 1 AND 400', [id]);
  if (!lesson) throw errors.notFound('Lesson not found');
  if (!c.user) throw errors.unauthorized();
  const unlocked = await lessonWithUnlockState(c, lesson);
  if (!unlocked) throw errors.forbidden('Complete the previous level first');

  const challengeRow = await first(
    c.env,
    'SELECT * FROM challenges WHERE lesson_id = ? ORDER BY id LIMIT 1',
    [lesson.id]
  );
  const progress = await first(
    c.env,
    'SELECT passed, attempts, hints_used, completed_at FROM progress WHERE user_id = ? AND lesson_id = ?',
    [c.user.id, lesson.id]
  );
  return ok({
    lesson: {
      id: lesson.id,
      language: lesson.language,
      level_num: lesson.level_num,
      title: lesson.title,
      difficulty: lesson.difficulty || 'beginner',
      theory: lesson.theory,
      example_code: lesson.example_code
    },
    challenge: challengeRow ? publicChallengeView(challengeRow) : null,
    hint_available: Boolean(challengeRow?.hint),
    hint_revealed: Boolean(progress && progress.hints_used > 0),
    progress: progress
      ? { passed: Boolean(progress.passed), attempts: progress.attempts, completed_at: progress.completed_at }
      : null
  });
}

export async function revealHint(c) {
  const challengeId = Number(c.params.id);
  const challenge = await first(c.env, 'SELECT * FROM challenges WHERE id = ?', [challengeId]);
  if (!challenge || !challenge.hint) throw errors.notFound('No hint available');
  const lesson = await first(c.env, 'SELECT * FROM lessons WHERE id = ? AND level_num BETWEEN 1 AND 400', [challenge.lesson_id]);
  if (!lesson || !(await lessonWithUnlockState(c, lesson))) throw errors.forbidden('Complete the previous level first');
  const claimed = await first(c.env,
    `INSERT INTO progress (user_id, lesson_id, hints_used) VALUES (?, ?, 1)
     ON CONFLICT(user_id, lesson_id) DO UPDATE SET hints_used = 1 WHERE progress.hints_used = 0 RETURNING lesson_id`,
    [c.user.id, challenge.lesson_id]);
  if (claimed) {
    const result = await awardXp(c.env, c.user.id, -challenge.hint_cost);
    return ok({ hint: challenge.hint, xp_spent: challenge.hint_cost, ...levelProgress(result?.xp ?? c.user.xp) });
  }
  return ok({ hint: challenge.hint, xp_spent: 0 });
}

export async function submitChallenge(c) {
  const challengeId = Number(c.params.challengeId);
  const body = await readJson(c);
  const input = validate({
    answer: v.string({ max: 2000, optional: true }),
    code: v.string({ max: 50000, optional: true }),
    order: v.string({ max: 200, optional: true })
  }, body);

  const challenge = await first(c.env, 'SELECT * FROM challenges WHERE id = ?', [challengeId]);
  if (!challenge) throw errors.notFound('Challenge not found');
  const lesson = await first(c.env, 'SELECT * FROM lessons WHERE id = ? AND level_num BETWEEN 1 AND 400', [challenge.lesson_id]);
  const unlocked = await lessonWithUnlockState(c, lesson);
  if (!unlocked) throw errors.forbidden('Complete the previous level first');

  let orderArray;
  if (input.order !== undefined) {
    try {
      orderArray = JSON.parse(input.order);
    } catch {
      throw errors.badRequest('order must be a JSON array');
    }
  }

  const submission = { answer: input.answer, code: input.code, order: orderArray };
  const verdict = grade(challenge, submission);
  const isWebLanguage = ['html', 'css', 'javascript'].includes(lesson.language);

  await run(
    c.env,
    'INSERT INTO submissions (user_id, challenge_id, code, answer, passed) VALUES (?, ?, ?, ?, ?)',
    [
      c.user.id, challenge.id, input.code || '',
      input.order !== undefined ? JSON.stringify(orderArray) : (input.answer || ''),
      verdict.passed ? 1 : 0
    ]
  );



  const saved = await first(
    c.env,
    `INSERT INTO progress (user_id, lesson_id, attempts, passed, score, completed_at)
     VALUES (?, ?, ?, ?, ?, ?)
     ON CONFLICT(user_id, lesson_id) DO UPDATE SET
       attempts = progress.attempts + 1,
       passed = MAX(COALESCE(progress.passed, 0), excluded.passed),
       score = CASE WHEN excluded.passed = 1 THEN MAX(COALESCE(progress.score, 0), excluded.score) ELSE COALESCE(progress.score, 0) END,
       completed_at = CASE WHEN excluded.passed = 1 AND progress.completed_at IS NULL THEN excluded.completed_at ELSE progress.completed_at END
       WHERE progress.passed = 0 RETURNING attempts`,
    [c.user.id, lesson.id, 1, verdict.passed ? 1 : 0, verdict.passed ? challenge.xp_reward : 0, verdict.passed ? new Date().toISOString() : null]
  );

  const firstTryPass = verdict.passed && saved?.attempts === 1;
  let xpAwarded = 0;
  let gamification = null;
  if (verdict.passed && saved) {
    xpAwarded = challenge.xp_reward + (firstTryPass ? 10 : 0);
    gamification = await awardXp(c.env, c.user.id, xpAwarded);
    await touchStreak(c.env, c.user.id);
  }

  const newlyAwarded = await evaluateAchievements(c.env, c.user.id);
  if (newlyAwarded.length > 0) {
    await enqueue(c.env, 'achievement_detected', { userId: c.user.id, achievements: newlyAwarded });
  }

  const nextLevel = await first(
    c.env,
    'SELECT id, level_num FROM lessons WHERE language = ? AND level_num = ?',
    [lesson.language, lesson.level_num + 1]
  );

  return ok({
    passed: verdict.passed,
    results: verdict.results,
    xp_awarded: xpAwarded,
    first_try_bonus: firstTryPass ? 10 : 0,
    leveled_up: gamification?.leveledUp || false,
    progress: levelProgress(gamification?.xp ?? c.user.xp),
    preview_eligible: isWebLanguage && verdict.passed,
    next_lesson_id: nextLevel?.id || null
  });
}

export async function dailyChallenge(c) {
  const totalRow = await first(c.env, 'SELECT COUNT(*) AS n FROM challenges');
  const total = totalRow?.n || 0;
  if (!total) throw errors.unavailable('Curriculum not loaded');
  const dayNumber = Math.floor(Date.now() / 86400000);
  const offset = dayNumber % total;
  const row = await first(c.env, 'SELECT * FROM challenges ORDER BY id LIMIT 1 OFFSET ?', [offset]);
  const lesson = await first(c.env, 'SELECT id, language, title, level_num FROM lessons WHERE id = ?', [row.lesson_id]);
  const done = c.user
    ? await first(
        c.env,
        "SELECT 1 AS x FROM submissions WHERE user_id = ? AND challenge_id = ? AND passed = 1 AND date(created_at) = date('now')",
        [c.user.id, row.id]
      )
    : null;
  return ok({
    challenge: publicChallengeView(row),
    lesson,
    completed_today: Boolean(done),
    streak: c.user?.streak || 0
  });
}
