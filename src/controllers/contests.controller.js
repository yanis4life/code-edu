import { first, run, query } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { grade } from '../services/grader.js';
import { awardXp } from '../services/gamification.js';

function currentWeekLabel() {
  const now = new Date();
  const target = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate()));
  const dayNum = (target.getUTCDay() + 6) % 7;
  target.setUTCDate(target.getUTCDate() - dayNum + 3);
  const firstThursday = new Date(Date.UTC(target.getUTCFullYear(), 0, 4));
  const week = 1 + Math.round(((target - firstThursday) / 86400000 - 3 + ((firstThursday.getUTCDay() + 6) % 7)) / 7);
  return `${target.getUTCFullYear()}-W${String(week).padStart(2, '0')}`;
}

export async function getCurrentContest(c) {
  const contest = await first(c.env, "SELECT * FROM contests WHERE status = 'open' ORDER BY starts_at DESC LIMIT 1");
  if (!contest) return ok({ contest: null, message: 'No open contest right now. New contests appear every Monday.' });

  let challengeIds = [];
  try {
    challengeIds = JSON.parse(contest.challenge_ids_json);
  } catch {}

  const challenges = [];
  for (const cid of challengeIds) {
    const row = await first(
      c.env,
      `SELECT ch.id, ch.type, ch.prompt, ch.payload_json, ch.xp_reward, l.language
       FROM challenges ch JOIN lessons l ON l.id = ch.lesson_id WHERE ch.id = ?`,
      [cid]
    );
    if (!row) continue;
    let payload = {};
    try {
      payload = JSON.parse(row.payload_json || '{}');
    } catch {}
    challenges.push({
      id: row.id,
      language: row.language,
      type: row.type,
      prompt: row.prompt,
      options: row.type === 'mcq' ? payload.options : undefined,
      code: row.type === 'output' ? payload.code : undefined,
      starter: payload.starter || payload.buggy || undefined,
      items: payload.items || undefined,
      xp_value: row.xp_reward * 5
    });
  }

  let participation = null;
  if (c.user) {
    participation = await first(
      c.env,
      'SELECT score, answers_json, finished_at FROM contest_participants WHERE contest_id = ? AND user_id = ?',
      [contest.id, c.user.id]
    );
  }

  return ok({
    contest: {
      id: contest.id,
      title: contest.title,
      week: contest.week_label,
      starts_at: contest.starts_at,
      ends_at: contest.ends_at,
      challenge_count: challenges.length
    },
    challenges,
    participation: participation
      ? {
          score: participation.score,
          answered: Object.keys(JSON.parse(participation.answers_json || '{}')),
          finished: Boolean(participation.finished_at)
        }
      : null,
    joined: Boolean(participation)
  });
}

export async function joinContest(c) {
  const contest = await first(c.env, "SELECT * FROM contests WHERE status = 'open' ORDER BY starts_at DESC LIMIT 1");
  if (!contest) throw errors.notFound('No open contest');
  if (new Date(contest.ends_at + 'Z') < new Date()) throw errors.conflict('This contest has ended');
  await run(
    c.env,
    'INSERT OR IGNORE INTO contest_participants (contest_id, user_id) VALUES (?, ?)',
    [contest.id, c.user.id]
  );
  return ok({ joined: true });
}

export async function submitContestAnswer(c) {
  const body = await readJson(c);
  const input = validate({
    challenge_id: v.number({ min: 1, int: true }),
    answer: v.string({ max: 4000 }),
    code: v.string({ max: 50000, optional: true })
  }, body);

  const contest = await first(c.env, "SELECT * FROM contests WHERE status = 'open' ORDER BY starts_at DESC LIMIT 1");
  if (!contest) throw errors.notFound('No open contest');
  if (new Date(contest.ends_at + 'Z') < new Date()) throw errors.conflict('This contest has ended');

  const participation = await first(
    c.env,
    'SELECT * FROM contest_participants WHERE contest_id = ? AND user_id = ?',
    [contest.id, c.user.id]
  );
  if (!participation) throw errors.badRequest('Join the contest before submitting');
  if (participation.finished_at) throw errors.conflict('You already finished this contest');

  let challengeIds = [];
  try {
    challengeIds = JSON.parse(contest.challenge_ids_json);
  } catch {}
  if (!challengeIds.includes(input.challenge_id)) throw errors.badRequest('Challenge not part of this contest');

  const answers = JSON.parse(participation.answers_json || '{}');
  if (answers[input.challenge_id] !== undefined && answers[input.challenge_id].correct) {
    throw errors.conflict('Already solved. One correct answer per challenge.');
  }

  const challenge = await first(c.env, 'SELECT * FROM challenges WHERE id = ?', [input.challenge_id]);
  if (!challenge) throw errors.notFound('Challenge not found');
  const order = challenge.type === 'order' && /^\d+(?:\s*,\s*\d+)*$/.test(input.answer.trim()) ? input.answer.split(',').map(Number) : undefined;
  const verdict = grade(challenge, { answer: input.answer, code: input.code, order });
  if (verdict.passed) answers[input.challenge_id] = { correct: true };

  const solvedCount = Object.values(answers).filter(a => a.correct).length;
  const allSolved = solvedCount >= challengeIds.length;
  const solvedIds = Object.keys(answers).filter(id => answers[id].correct).map(Number);
  const rewards = solvedIds.length ? await query(c.env, `SELECT xp_reward FROM challenges WHERE id IN (${solvedIds.map(() => '?').join(',')})`, solvedIds) : { results: [] };
  const newScore = rewards.results.reduce((sum, row) => sum + row.xp_reward * 5, 0);

  const saved = await first(
    c.env,
    `UPDATE contest_participants SET answers_json = ?, score = ?, finished_at = CASE WHEN ? THEN datetime('now') ELSE finished_at END
     WHERE contest_id = ? AND user_id = ? AND answers_json = ? AND finished_at IS NULL RETURNING score`,
    [JSON.stringify(answers), newScore, allSolved ? 1 : 0, contest.id, c.user.id, participation.answers_json]
  );

  if (!saved) throw errors.conflict('Contest changed. Reload before submitting.');
  return ok({
    passed: verdict.passed,
    results: verdict.results,
    score: newScore,
    solved: solvedCount,
    total: challengeIds.length,
    finished: allSolved
  });
}

export async function contestLeaderboard(c) {
  const contestId = Number(c.params.id);
  const contest = await first(c.env, 'SELECT * FROM contests WHERE id = ?', [contestId]);
  if (!contest) throw errors.notFound('Contest not found');
  const rows = await query(
    c.env,
    `SELECT cp.score, cp.finished_at, u.username, u.avatar_key, u.level
     FROM contest_participants cp JOIN users u ON u.id = cp.user_id
     WHERE cp.contest_id = ?
     ORDER BY cp.score DESC, cp.finished_at ASC LIMIT 100`,
    [contestId]
  );
  return ok({
    contest: { id: contest.id, title: contest.title, week: contest.week_label },
    standings: (rows.results || []).map((r, i) => ({
      rank: i + 1,
      username: r.username,
      avatar_url: r.avatar_key ? `/files/${r.avatar_key}` : null,
      level: r.level,
      score: r.score,
      finished_at: r.finished_at
    }))
  });
}

export async function listPastContests(c) {
  const rows = await query(
    c.env,
    "SELECT id, title, week_label, starts_at, ends_at, status FROM contests ORDER BY starts_at DESC LIMIT 20"
  );
  return ok({ contests: rows.results || [] });
}
