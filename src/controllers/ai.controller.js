import { first, query, run } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';
import { wallet } from './economy.controller.js';
import { tutorReply } from '../services/ai.js';

async function expire(env, userId) {
  await run(env, "UPDATE ai_messages SET status = 'failed' WHERE user_id = ? AND status = 'pending' AND created_at < datetime('now', '-5 minutes')", [userId]);
}

export async function history(c) {
  await expire(c.env, c.user.id);
  const rows = await query(c.env, "SELECT id, prompt, response, status, created_at FROM ai_messages WHERE user_id = ? ORDER BY created_at DESC, rowid DESC LIMIT 30", [c.user.id]);
  return ok({ messages: rows.results.reverse(), cost: 10, currency: 'coins', ...await wallet(c.env, c.user.id) });
}

export async function message(c) {
  const body = await readJson(c, 20000);
  if (typeof body.message !== 'string' || !body.message.trim() || body.message.length > 6000) throw errors.badRequest('Enter a message of 1 to 6000 characters');
  if (typeof body.id !== 'string' || !/^[a-zA-Z0-9-]{16,64}$/.test(body.id)) throw errors.badRequest('A valid message ID is required');
  await expire(c.env, c.user.id);
  const previous = await first(c.env, 'SELECT * FROM ai_messages WHERE user_id = ? AND id = ?', [c.user.id, body.id]);
  if (previous) {
    if (previous.prompt !== body.message.trim()) throw errors.conflict('Message ID already used');
    if (previous.status !== 'complete') throw errors.conflict(previous.status === 'pending' ? 'This message is still processing' : 'This message failed and was refunded. Send again with a new ID.');
    return ok({ id: previous.id, response: previous.response, ...await wallet(c.env, c.user.id) });
  }
  const recent = await first(c.env, "SELECT COUNT(*) AS n FROM ai_messages WHERE user_id = ? AND created_at > datetime('now', '-1 minute')", [c.user.id]);
  if (recent.n >= 6) throw errors.tooMany('Wait a minute before sending more messages');
  try {
    await run(c.env, 'INSERT INTO ai_messages (user_id, id, prompt) VALUES (?, ?, ?)', [c.user.id, body.id, body.message.trim()]);
  } catch (error) {
    if (error.message.includes('insufficient_coins')) throw errors.conflict('You need 10 coins. Complete a level to earn more.');
    if (error.message.includes('UNIQUE')) throw errors.conflict('A message is already processing. Please wait.');
    throw error;
  }
  try {
    const rows = await query(c.env, "SELECT prompt, response FROM ai_messages WHERE user_id = ? AND status = 'complete' ORDER BY created_at DESC, rowid DESC LIMIT 5", [c.user.id]);
    const context = rows.results.reverse().flatMap(m => [{ role: 'user', content: m.prompt }, { role: 'assistant', content: m.response.slice(0, 4000) }]);
    const response = await tutorReply(c.env, body.message.trim(), context);
    const saved = await first(c.env, "UPDATE ai_messages SET response = ?, status = 'complete' WHERE user_id = ? AND id = ? AND status = 'pending' RETURNING id", [response, c.user.id, body.id]);
    if (!saved) throw new Error('ai_expired');
    return ok({ id: body.id, response, ...await wallet(c.env, c.user.id) });
  } catch {
    await run(c.env, "UPDATE ai_messages SET status = 'failed' WHERE user_id = ? AND id = ? AND status = 'pending'", [c.user.id, body.id]);
    return Response.json({ ok: false, error: { code: 'ai_unavailable', message: 'AI could not reply. Your 10 coins have been refunded.' } }, { status: 503 });
  }
}
