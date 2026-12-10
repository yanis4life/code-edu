import { first, run, query } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';

export async function listThreads(c) {
  const rows = await query(
    c.env,
    `SELECT partner,
           MAX(id) AS last_id
     FROM (
       SELECT CASE WHEN sender_id = ? THEN recipient_id ELSE sender_id END AS partner, id
       FROM messages WHERE sender_id = ? OR recipient_id = ?
     )
     GROUP BY partner`,
    [c.user.id, c.user.id, c.user.id]
  );
  const threads = [];
  for (const row of rows.results || []) {
    const last = await first(
      c.env,
      `SELECT body, created_at, sender_id, read_at FROM messages WHERE id = ?`,
      [row.last_id]
    );
    const user = await first(c.env, 'SELECT username, role, avatar_key FROM users WHERE id = ?', [row.partner]);
    if (!user) continue;
    const unread = await first(
      c.env,
      'SELECT COUNT(*) AS n FROM messages WHERE sender_id = ? AND recipient_id = ? AND read_at IS NULL',
      [row.partner, c.user.id]
    );
    threads.push({
      username: user.username,
      role: user.role,
      avatar_url: user.avatar_key ? `/files/${user.avatar_key}` : null,
      last_message: last.body || '(attachment)',
      last_at: last.created_at,
      from_me: last.sender_id === c.user.id,
      unread: unread?.n || 0
    });
  }
  threads.sort((a, b) => (a.last_at < b.last_at ? 1 : -1));
  return ok({ threads });
}

export async function getThread(c) {
  const other = await first(c.env, 'SELECT id, username, role, avatar_key FROM users WHERE username = ? AND banned = 0', [c.params.username]);
  if (!other) throw errors.notFound('User not found');
  await run(
    c.env,
    'UPDATE messages SET read_at = datetime(\'now\') WHERE sender_id = ? AND recipient_id = ? AND read_at IS NULL',
    [other.id, c.user.id]
  );
  const rows = await query(
    c.env,
    `SELECT id, sender_id, body, attachment_key, attachment_name, created_at
     FROM messages
     WHERE (sender_id = ? AND recipient_id = ?) OR (sender_id = ? AND recipient_id = ?)
     ORDER BY created_at ASC LIMIT 200`,
    [c.user.id, other.id, other.id, c.user.id]
  );
  return ok({
    with: { username: other.username, role: other.role, avatar_url: other.avatar_key ? `/files/${other.avatar_key}` : null },
    messages: (rows.results || []).map(m => ({
      id: m.id,
      from_me: m.sender_id === c.user.id,
      body: m.body,
      attachment_url: m.attachment_key ? `/files/${m.attachment_key}` : null,
      attachment_name: m.attachment_name,
      created_at: m.created_at
    }))
  });
}

export async function sendMessage(c) {
  const body = await readJson(c);
  const input = validate({
    to: v.username(),
    body: v.string({ min: 1, max: 4000 }),
    attachment_key: v.string({ min: 8, max: 200, optional: true })
  }, body);

  const recipient = await first(c.env, 'SELECT id, banned FROM users WHERE username = ?', [input.to]);
  if (!recipient) throw errors.notFound('Recipient not found');
  if (recipient.banned) throw errors.forbidden('Recipient is suspended');
  if (recipient.id === c.user.id) throw errors.badRequest('You cannot message yourself');

  let attachmentName = null;
  if (input.attachment_key) {
    const file = await first(c.env, "SELECT key FROM files WHERE key = ? AND user_id = ? AND kind = 'attachment' AND deleted = 0", [
      input.attachment_key, c.user.id
    ]);
    if (!file) throw errors.badRequest('Attachment not found or not owned by you');
    attachmentName = input.attachment_key.split('/').pop();
  }

  await run(
    c.env,
    'INSERT INTO messages (sender_id, recipient_id, body, attachment_key, attachment_name) VALUES (?, ?, ?, ?, ?)',
    [c.user.id, recipient.id, input.body, input.attachment_key || null, attachmentName]
  );
  await run(
    c.env,
    "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'message', ?, ?, '/messages')",
    [recipient.id, `New message from ${c.user.username}`, input.body.slice(0, 140)]
  );
  return ok({ sent: true });
}
