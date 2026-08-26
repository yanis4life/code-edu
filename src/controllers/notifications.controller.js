import { ok, errors } from '../utils/http.js';
import { query, run } from '../services/db.js';

export async function listNotifications(c) {
  const sinceId = Number(c.query.since_id) || 0;
  const rows = await query(
    c.env,
    `SELECT id, type, title, body, link, read_at, created_at FROM notifications
     WHERE user_id = ? AND id > ? ORDER BY id DESC LIMIT 50`,
    [c.user.id, sinceId]
  );
  const unread = await firstCount(c.env, c.user.id);
  return ok({ notifications: rows.results || [], unread });
}

async function firstCount(env, userId) {
  const res = await query(
    env,
    'SELECT COUNT(*) AS n FROM notifications WHERE user_id = ? AND read_at IS NULL',
    [userId]
  );
  return res.results?.[0]?.n || 0;
}

export async function markRead(c) {
  await run(
    c.env,
    'UPDATE notifications SET read_at = datetime(\'now\') WHERE user_id = ? AND read_at IS NULL',
    [c.user.id]
  );
  return ok({ read: true });
}

const SSE_HEADERS = {
  'Content-Type': 'text/event-stream',
  'Cache-Control': 'no-cache',
  Connection: 'keep-alive'
};

export async function eventStream(c) {
  const userId = c.user.id;
  let lastId = Number(c.query.since_id) || 0;
  const encoder = new TextEncoder();

  const stream = new ReadableStream({
    async start(controller) {
      controller.enqueue(encoder.encode(': connected\n\n'));
      try {
        for (let tick = 0; tick < 15; tick++) {
          const rows = await query(
            c.env,
            'SELECT id, type, title, body, link, created_at FROM notifications WHERE user_id = ? AND id > ? ORDER BY id ASC LIMIT 20',
            [userId, lastId]
          );
          for (const row of rows.results || []) {
            lastId = Math.max(lastId, row.id);
            controller.enqueue(encoder.encode(`event: notification\ndata: ${JSON.stringify(row)}\n\n`));
          }
          if ((rows.results || []).length === 0 && tick % 3 === 2) {
            controller.enqueue(encoder.encode(`: ping\n\n`));
          }
          await new Promise(resolve => setTimeout(resolve, 3000));
        }
      } catch {}
      controller.enqueue(encoder.encode('event: bye\ndata: {}\n\n'));
      controller.close();
    }
  });

  return new Response(stream, { headers: SSE_HEADERS });
}
