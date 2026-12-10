import { first, run, query } from '../services/db.js';
import { ok, created, errors, readJson, sanitizeText } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';

export async function sendFriendRequest(c) {
  const body = await readJson(c);
  const input = validate({ username: v.username() }, body);
  const target = await first(c.env, 'SELECT id FROM users WHERE username = ? AND banned = 0', [input.username]);
  if (!target) throw errors.notFound('User not found');
  if (target.id === c.user.id) throw errors.badRequest('You cannot befriend yourself');

  const existing = await first(
    c.env,
    `SELECT * FROM friendships
     WHERE (requester_id = ? AND addressee_id = ?) OR (requester_id = ? AND addressee_id = ?)`,
    [c.user.id, target.id, target.id, c.user.id]
  );
  if (existing) {
    if (existing.status === 'accepted') throw errors.conflict('Already friends');
    if (existing.requester_id === c.user.id) throw errors.conflict('Request already pending');
    await run(c.env, "UPDATE friendships SET status = 'accepted' WHERE id = ?", [existing.id]);
    await notifyBoth(c, existing.requester_id, existing.addressee_id);
    return ok({ status: 'accepted' });
  }

  await run(c.env, "INSERT INTO friendships (requester_id, addressee_id, status) VALUES (?, ?, 'pending')", [c.user.id, target.id]);
  await run(
    c.env,
    "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'friend_request', ?, ?, '/friends')",
    [target.id, `${c.user.username} sent you a friend request`, 'Open the friends page to respond.']
  );
  return created({ status: 'pending' });
}

async function notifyBoth(c, a, b) {
  for (const uid of [a, b]) {
    await run(
      c.env,
      "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'friend_accepted', ?, ?, '/friends')",
      [uid, 'You have a new friend connection', 'Say hi and compare progress.']
    );
  }
}

export async function listFriendRequests(c) {
  const incoming = await query(
    c.env,
    `SELECT f.id, u.username, u.avatar_key, u.xp, f.created_at FROM friendships f
     JOIN users u ON u.id = f.requester_id
     WHERE f.addressee_id = ? AND f.status = 'pending'
     ORDER BY f.created_at DESC`,
    [c.user.id]
  );
  const outgoing = await query(
    c.env,
    `SELECT f.id, u.username, u.avatar_key, u.xp, f.created_at FROM friendships f
     JOIN users u ON u.id = f.addressee_id
     WHERE f.requester_id = ? AND f.status = 'pending'
     ORDER BY f.created_at DESC`,
    [c.user.id]
  );
  const map = rows => (rows.results || []).map(r => ({ ...r, avatar_url: r.avatar_key ? `/files/${r.avatar_key}` : null }));
  return ok({ incoming: map(incoming), outgoing: map(outgoing) });
}

export async function respondToRequest(c) {
  const action = c.params.action;
  if (!['accept', 'decline'].includes(action)) throw errors.badRequest('Unknown action');
  const request = await first(
    c.env,
    "SELECT * FROM friendships WHERE id = ? AND addressee_id = ? AND status = 'pending'",
    [Number(c.params.id), c.user.id]
  );
  if (!request) throw errors.notFound('Request not found');
  if (action === 'accept') {
    await run(c.env, "UPDATE friendships SET status = 'accepted' WHERE id = ?", [request.id]);
    await notifyBoth(c, request.requester_id, request.addressee_id);
    return ok({ status: 'accepted' });
  }
  await run(c.env, 'DELETE FROM friendships WHERE id = ?', [request.id]);
  return ok({ status: 'declined' });
}

export async function listFriends(c) {
  const rows = await query(
    c.env,
    `SELECT CASE WHEN f.requester_id = ? THEN f.addressee_id ELSE f.requester_id END AS friend_id,
            u.username, u.avatar_key, u.level, u.streak, u.last_active_date
     FROM friendships f JOIN users u ON u.id = (CASE WHEN f.requester_id = ? THEN f.addressee_id ELSE f.requester_id END)
     WHERE f.status = 'accepted' AND (f.requester_id = ? OR f.addressee_id = ?)
     ORDER BY u.username`,
    [c.user.id, c.user.id, c.user.id, c.user.id]
  );
  const today = new Date().toISOString().slice(0, 10);
  return ok({
    friends: (rows.results || []).map(r => ({
      username: r.username,
      avatar_url: r.avatar_key ? `/files/${r.avatar_key}` : null,
      level: r.level,
      streak: r.streak,
      active_today: r.last_active_date === today
    }))
  });
}

export async function removeFriend(c) {
  const other = await first(c.env, 'SELECT id FROM users WHERE username = ?', [c.params.username]);
  if (!other) throw errors.notFound('User not found');
  await run(
    c.env,
    `DELETE FROM friendships
     WHERE status IN ('accepted','pending') AND ((requester_id = ? AND addressee_id = ?) OR (requester_id = ? AND addressee_id = ?))`,
    [c.user.id, other.id, other.id, c.user.id]
  );
  return ok({ removed: true });
}

export async function listSnippetComments(c) {
  const snippetId = Number(c.params.id);
  const snippet = await first(c.env, 'SELECT id, user_id, is_public FROM snippets WHERE id = ?', [snippetId]);
  if (!snippet) throw errors.notFound('Snippet not found');
  if (!snippet.is_public && snippet.user_id !== c.user?.id && c.user?.role !== 'admin') throw errors.forbidden('This snippet is private');
  const rows = await query(
    c.env,
    `SELECT sc.id, sc.body, sc.created_at, u.username, u.avatar_key
     FROM snippet_comments sc JOIN users u ON u.id = sc.user_id
     WHERE sc.snippet_id = ? ORDER BY sc.created_at ASC LIMIT 100`,
    [snippetId]
  );
  return ok({
    comments: (rows.results || []).map(r => ({
      id: r.id,
      body: r.body,
      created_at: r.created_at,
      username: r.username,
      avatar_url: r.avatar_key ? `/files/${r.avatar_key}` : null
    }))
  });
}

export async function commentOnSnippet(c) {
  const body = await readJson(c);
  const input = validate({ body: v.string({ min: 1, max: 2000 }) }, body);
  const snippetId = Number(c.params.id);
  const snippet = await first(c.env, 'SELECT id, user_id, title, is_public FROM snippets WHERE id = ?', [snippetId]);
  if (!snippet) throw errors.notFound('Snippet not found');
  if (!snippet.is_public && snippet.user_id !== c.user.id && c.user.role !== 'admin') throw errors.forbidden('This snippet is private');
  await run(c.env, 'INSERT INTO snippet_comments (snippet_id, user_id, body) VALUES (?, ?, ?)', [
    snippetId, c.user.id, sanitizeText(input.body, 2000)
  ]);
  if (snippet.user_id !== c.user.id) {
    await run(
      c.env,
      "INSERT INTO notifications (user_id, type, title, body, link) VALUES (?, 'comment', ?, ?, '/snippets')",
      [snippet.user_id, `${c.user.username} commented on ${snippet.title}`, input.body.slice(0, 140)]
    );
    await enqueueCommentNotification(c, snippet.user_id, c.user.username);
  }
  return created({ commented: true });
}

async function enqueueCommentNotification(c, recipientId, actorName) {
  const { enqueue } = await import('../services/jobs.js');
  await enqueue(c.env, 'comment_notification', { recipientId, actorName });
}

export async function rateSnippet(c) {
  const body = await readJson(c);
  const input = validate({ rating: v.number({ min: 1, max: 5, int: true }) }, body);
  const snippetId = Number(c.params.id);
  const snippet = await first(c.env, 'SELECT id, user_id, is_public, rating_sum, rating_count FROM snippets WHERE id = ?', [snippetId]);
  if (!snippet) throw errors.notFound('Snippet not found');
  if (!snippet.is_public) throw errors.forbidden('Cannot rate private snippets');
  const prior = await first(c.env, 'SELECT rating FROM snippet_ratings WHERE snippet_id = ? AND user_id = ?', [snippetId, c.user.id]);

  let sumDelta = input.rating;
  let countDelta = 1;
  if (prior) {
    sumDelta = input.rating - prior.rating;
    countDelta = 0;
    await run(c.env, 'UPDATE snippet_ratings SET rating = ? WHERE snippet_id = ? AND user_id = ?', [input.rating, snippetId, c.user.id]);
  } else {
    await run(c.env, 'INSERT INTO snippet_ratings (snippet_id, user_id, rating) VALUES (?, ?, ?)', [snippetId, c.user.id, input.rating]);
  }
  await run(c.env, 'UPDATE snippets SET rating_sum = rating_sum + ?, rating_count = rating_count + ? WHERE id = ?', [
    sumDelta, countDelta, snippetId
  ]);
  const updated = await first(c.env, 'SELECT rating_sum, rating_count FROM snippets WHERE id = ?', [snippetId]);
  return ok({
    average: updated.rating_count ? Number((updated.rating_sum / updated.rating_count).toFixed(2)) : 0,
    count: updated.rating_count
  });
}
