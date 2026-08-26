import { run, first } from './db.js';
import { uuid } from '../utils/crypto.js';

export async function enqueue(env, type, payload) {
  const id = uuid();
  await run(
    env,
    "INSERT INTO jobs (id, type, payload_json) VALUES (?, ?, ?)",
    [id, type, JSON.stringify(payload ?? {})]
  );
  if (env.JOBS) {
    try {
      await env.JOBS.send({ jobId: id, type, payload: payload ?? {} });
    } catch (err) {
      await run(env, "UPDATE jobs SET status = 'error', result = ?, updated_at = datetime('now') WHERE id = ?", [
        String(err.message || 'queue send failed').slice(0, 500), id
      ]);
      return { id, queued: false };
    }
  }
  return { id, queued: true };
}

export async function markDone(env, jobId, result = '') {
  await run(env, "UPDATE jobs SET status = 'done', result = ?, updated_at = datetime('now') WHERE id = ?", [
    String(result).slice(0, 2000), jobId
  ]);
}

export async function markError(env, jobId, message) {
  await run(env, "UPDATE jobs SET status = 'error', result = ?, updated_at = datetime('now') WHERE id = ?", [
    String(message).slice(0, 2000), jobId
  ]);
}

export async function jobStatus(env, jobId) {
  return first(env, 'SELECT id, type, status, result, created_at, updated_at FROM jobs WHERE id = ?', [jobId]);
}
