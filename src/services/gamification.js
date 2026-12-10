import { first, run, query } from './db.js';
import { cacheDelete } from './kv.js';

const XP_PER_LEVEL_BASE = 50;

export function xpForLevel(level) {
  return XP_PER_LEVEL_BASE * (level - 1) * (level - 1);
}

export function levelFromXp(xp) {
  let level = 1;
  while (xpForLevel(level + 1) <= xp) level++;
  return level;
}

export function levelProgress(xp) {
  const level = levelFromXp(xp);
  const currentFloor = xpForLevel(level);
  const nextAt = xpForLevel(level + 1);
  return {
    level,
    xp,
    xpIntoLevel: xp - currentFloor,
    xpForNextLevel: nextAt - currentFloor,
    nextLevelAt: nextAt
  };
}

export async function awardXp(env, userId, amount) {
  if (amount === 0) return null;
  const user = await first(env, 'UPDATE users SET xp = MAX(0, xp + ?) WHERE id = ? RETURNING xp', [amount, userId]);
  if (!user) return null;
  const newLevel = levelFromXp(user.xp);
  await run(env, 'UPDATE users SET level = ? WHERE id = ? AND xp = ?', [newLevel, userId, user.xp]);
  await invalidateLeaderboard(env);
  return { xp: user.xp, level: newLevel, leveledUp: amount > 0 && newLevel > levelFromXp(Math.max(0, user.xp - amount)) };
}

function todayStr() {
  return new Date().toISOString().slice(0, 10);
}

function yesterdayStr() {
  const d = new Date();
  d.setUTCDate(d.getUTCDate() - 1);
  return d.toISOString().slice(0, 10);
}

export async function touchStreak(env, userId) {
  const user = await first(env, 'SELECT streak, longest_streak, last_active_date FROM users WHERE id = ?', [userId]);
  if (!user) return null;
  const today = todayStr();
  if (user.last_active_date === today) {
    return { streak: user.streak };
  }
  const streak = user.last_active_date === yesterdayStr() ? user.streak + 1 : 1;
  const longest = Math.max(streak, user.longest_streak || 0);
  await run(env, 'UPDATE users SET streak = ?, longest_streak = ?, last_active_date = ? WHERE id = ?', [
    streak, longest, today, userId
  ]);
  return { streak, streakIncreased: true };
}

export async function masteryForUser(env, userId) {
  const rows = await query(
    env,
    `SELECT l.language AS language, COUNT(*) AS total, COUNT(p.lesson_id) AS passed
     FROM lessons l
     LEFT JOIN progress p ON p.lesson_id = l.id AND p.user_id = ?1 AND p.passed = 1
     WHERE l.level_num BETWEEN 1 AND 400
     GROUP BY l.language`,
    [userId]
  );
  return (rows.results || []).map(row => ({
    language: row.language,
    total: row.total,
    passed: row.passed,
    percent: row.total ? Math.round((row.passed / row.total) * 100) : 0
  }));
}

export async function evaluateAchievements(env, userId) {
  const user = await first(env, 'SELECT * FROM users WHERE id = ?', [userId]);
  if (!user) return [];
  const stats = await first(
    env,
    `SELECT
      (SELECT COUNT(DISTINCT challenge_id) FROM submissions WHERE user_id = ?1 AND passed = 1) AS challenges_passed,
      (SELECT COUNT(*) FROM duels WHERE user_id = ?1 AND winner = 'user') AS duel_wins,
      (SELECT COUNT(*) FROM friendships WHERE (requester_id = ?1 OR addressee_id = ?1) AND status = 'accepted') AS friend_count,
      (SELECT COUNT(*) FROM snippets WHERE user_id = ?1 AND is_public = 1) AS public_snippets`,
    [userId]
  );
  const mastery = await masteryForUser(env, userId);
  const earnedCodes = [];

  const has = code => earnedCodes.includes(code);
  if (stats.challenges_passed >= 1) earnedCodes.push('FIRST_CODE');
  if (stats.challenges_passed >= 10) earnedCodes.push('CHALLENGER_10');
  if (stats.friend_count >= 5) earnedCodes.push('SOCIAL_5');
  if (stats.duel_wins >= 1) earnedCodes.push('DUEL_WIN_1');
  if (stats.public_snippets >= 5) earnedCodes.push('SNIPPET_5');
  if ((user.streak || 0) >= 7) earnedCodes.push('STREAK_7');
  if ((user.level || 0) >= 10) earnedCodes.push('LEVEL_10');
  const languagesAboveHalf = mastery.filter(m => m.total > 0 && m.passed >= Math.ceil(m.total / 2)).length;
  if (languagesAboveHalf >= 3) earnedCodes.push('POLYGLOT');
  const fullLanguage = mastery.find(m => m.total > 0 && m.passed >= m.total);
  if (fullLanguage) earnedCodes.push('LANGUAGE_MASTER');

  const newlyAwarded = [];
  for (const code of earnedCodes) {
    const existing = await first(env, 'SELECT 1 AS x FROM user_achievements WHERE user_id = ? AND achievement_code = ?', [userId, code]);
    if (existing) continue;
    const achievement = await first(env, 'SELECT * FROM achievements WHERE code = ?', [code]);
    if (!achievement) continue;
    const earned = await first(env, 'INSERT OR IGNORE INTO user_achievements (user_id, achievement_code) VALUES (?, ?) RETURNING achievement_code', [userId, code]);
    if (!earned) continue;
    await run(
      env,
      "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'achievement', ?, ?, ?)",
      [userId, `Achievement unlocked: ${achievement.name}`, achievement.description, '/profile']
    );
    await awardXp(env, userId, achievement.xp_bonus);
    newlyAwarded.push(achievement.name);
  }
  return newlyAwarded;
}

export async function invalidateLeaderboard(env) {
  await Promise.all([
    cacheDelete(env, 'leaderboard:global:xp'),
    cacheDelete(env, 'leaderboard:global:streak')
  ]);
}
