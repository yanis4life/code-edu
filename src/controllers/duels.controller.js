import { first, run, query } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { grade } from '../services/grader.js';
import { awardXp, evaluateAchievements } from '../services/gamification.js';
import { enqueue } from '../services/jobs.js';
import { uuid } from '../utils/crypto.js';

const DUEL_ROUNDS = 5;
const DUEL_TIME_LIMIT_MS = 300000;

function pickRounds(rows) {
  const chosen = [];
  const pool = [...(rows.results || [])];
  while (chosen.length < DUEL_ROUNDS && pool.length > 0) {
    const idx = crypto.getRandomValues(new Uint32Array(1))[0] % pool.length;
    chosen.push(pool.splice(idx, 1)[0]);
  }
  return chosen.map(row => {
    let payload = {};
    try {
      payload = JSON.parse(row.payload_json || '{}');
    } catch {}
    const solution = JSON.parse(row.solution_json || '{}');
    return {
      challenge_id: row.id,
      type: row.type,
      prompt: row.prompt,
      options: row.type === 'mcq' ? payload.options : undefined,
      code: row.type === 'output' ? payload.code : undefined,
      answer: String(solution.answer !== undefined ? solution.answer : ''),
      bot_delay_ms: 8000 + (crypto.getRandomValues(new Uint32Array(1))[0] % 14000),
      bot_correct: (crypto.getRandomValues(new Uint32Array(1))[0] % 100) < 65,
      user_answer: null,
      correct: null
    };
  });
}

export async function createDuel(c) {
  const body = await readJson(c);
  const input = validate({
    language: v.string({ min: 2, max: 20 }),
    opponent: v.string({ min: 3, max: 30, optional: true })
  }, body);

  let rows = await query(
    c.env,
    `SELECT ch.* FROM challenges ch JOIN lessons l ON l.id = ch.lesson_id
     WHERE l.language = ? AND ch.type IN ('mcq','output')`,
    [input.language]
  );
  if (!rows.results || rows.results.length === 0) {
    rows = await query(c.env, "SELECT * FROM challenges WHERE type IN ('mcq','output')");
  }
  if (!rows.results || rows.results.length === 0) throw errors.unavailable('No challenge pool');

  const rounds = pickRounds(rows);
  const id = uuid();
  await run(
    c.env,
    'INSERT INTO duels (id, user_id, opponent_name, language, rounds_json, state_json) VALUES (?, ?, ?, ?, ?, ?)',
    [id, c.user.id, input.opponent || 'BotBottington', input.language, JSON.stringify(rounds), '{}']
  );
  return ok({ duel_id: id });
}

function duelView(duel, includeAnswers = false) {
  const elapsed = Date.now() - Date.parse(duel.started_at + 'Z');
  const expired = duel.status === 'active' && elapsed > DUEL_TIME_LIMIT_MS;
  const answeredCount = (duel.rounds || []).filter(r => r.user_answer !== null).length;
  const current = duel.status === 'active' && !expired ? duel.rounds[answeredCount] : null;
  return {
    id: duel.id,
    opponent: duel.opponent_name,
    language: duel.language,
    status: expired ? 'finished' : duel.status,
    winner: duel.winner,
    user_score: duel.user_score,
    bot_score: duel.bot_score,
    xp_awarded: duel.xp_awarded,
    total_rounds: duel.rounds?.length || 0,
    answered_rounds: answeredCount,
    time_limit_ms: DUEL_TIME_LIMIT_MS,
    remaining_ms: Math.max(0, DUEL_TIME_LIMIT_MS - elapsed),
    current_round: current
      ? {
          index: answeredCount,
          type: current.type,
          prompt: current.prompt,
          options: current.options,
          code: current.code
        }
      : null,
    history: duel.rounds.map(r => ({
      prompt: r.prompt,
      your_answer: r.user_answer,
      correct: r.correct,
      answer: includeAnswers || r.user_answer !== null ? r.answer : undefined
    }))
  };
}

async function loadDuel(c, id) {
  const row = await first(c.env, 'SELECT * FROM duels WHERE id = ?', [id]);
  if (!row || row.user_id !== c.user.id) throw errors.notFound('Duel not found');
  let duel;
  try {
    duel = { ...row, rounds: JSON.parse(row.rounds_json || '[]') };
  } catch {
    throw errors.server('Corrupt duel state');
  }
  return duel;
}

export async function getDuel(c) {
  const duel = await loadDuel(c, c.params.id);
  if (duel.status === 'active' && Date.now() - Date.parse(duel.started_at + 'Z') > DUEL_TIME_LIMIT_MS) await finalize(c, duel);
  return ok(duelView(duel));
}

export async function answerRound(c) {
  const body = await readJson(c);
  const input = validate({ answer: v.string({ min: 0, max: 200 }) }, body);
  const duel = await loadDuel(c, c.params.id);
  if (duel.status !== 'active') throw errors.conflict('This duel is already finished');
  const elapsed = Date.now() - Date.parse(duel.started_at + 'Z');
  if (elapsed > DUEL_TIME_LIMIT_MS) {
    await finalize(c, duel);
    throw errors.conflict('Time is up. Duel finished.');
  }

  const answered = duel.rounds.filter(r => r.user_answer !== null).length;
  if (answered >= duel.rounds.length) throw errors.conflict('All rounds already played');
  const roundIndex = answered;
  const round = duel.rounds[roundIndex];

  const verdict = round.type === 'mcq'
    ? /^\d+$/.test(input.answer.trim()) && Number(input.answer) === Number(round.answer)
    : String(input.answer).trim().toLowerCase() === round.answer.trim().toLowerCase();
  round.user_answer = input.answer;
  round.correct = Boolean(verdict);

  const secondsTaken = Math.floor(elapsed / 1000);
  const speedBonus = verdict ? Math.max(0, 50 - Math.min(50, Math.max(0, secondsTaken - 5))) : 0;
  duel.user_score += verdict ? 100 + speedBonus : 0;

  const botAnswered = elapsed >= round.bot_delay_ms && !round.botResolved;
  if (botAnswered) {
    round.botResolved = true;
    duel.bot_score += round.bot_correct ? 120 + (crypto.getRandomValues(new Uint8Array(1))[0] % 20) : 25;
  }

  const allAnswered = duel.rounds.every(r => r.user_answer !== null);
  if (allAnswered) {
    for (const r of duel.rounds) {
      if (!r.botResolved) {
        duel.bot_score += r.bot_correct ? 120 : 25;
        r.botResolved = true;
      }
    }
  }
  const saved = await first(c.env, "UPDATE duels SET rounds_json = ?, user_score = ?, bot_score = ? WHERE id = ? AND status = 'active' AND rounds_json = ? RETURNING id", [
    JSON.stringify(duel.rounds), duel.user_score, duel.bot_score, duel.id, duel.rounds_json
  ]);
  if (!saved) throw errors.conflict('Duel changed. Reload before answering.');
  if (allAnswered) await finalize(c, duel);
  return ok(duelView({ ...duel, status: allAnswered ? 'finished' : 'active', winner: duel.winner }));
}

async function finalize(c, duel) {
  const winner = duel.user_score > duel.bot_score ? 'user' : duel.bot_score > duel.user_score ? 'bot' : 'tie';
  let xpAwarded = 0;
  const completed = duel.rounds.every(round => round.user_answer !== null);
  if (completed && winner === 'user') xpAwarded = 40;
  else if (completed && winner === 'tie') xpAwarded = 15;
  const claimed = await first(
    c.env,
    "UPDATE duels SET rounds_json = ?, user_score = ?, bot_score = ?, status = 'finished', winner = ?, xp_awarded = ?, ended_at = datetime('now') WHERE id = ? AND status = 'active' RETURNING id",
    [JSON.stringify(duel.rounds), duel.user_score, duel.bot_score, winner, xpAwarded, duel.id]
  );
  if (!claimed) throw errors.conflict('Duel already finalized');
  if (xpAwarded > 0) await awardXp(c.env, c.user.id, xpAwarded);
  const awarded = await evaluateAchievements(c.env, c.user.id);
  if (awarded.length > 0) {
    await enqueue(c.env, 'achievement_detected', { userId: c.user.id, achievements: awarded });
  }
  duel.winner = winner;
  duel.status = 'finished';
  duel.xp_awarded = xpAwarded;
}

export async function duelHistory(c) {
  const rows = await query(
    c.env,
    `SELECT id, opponent_name, language, status, winner, user_score, bot_score, xp_awarded, started_at, ended_at
     FROM duels WHERE user_id = ? ORDER BY started_at DESC LIMIT 25`,
    [c.user.id]
  );
  return ok({ duels: rows.results || [] });
}
