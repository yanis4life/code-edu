import { first, run, query } from '../services/db.js';
import { ok, created, errors, readJson, sanitizeText } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { putObject, deleteObject } from '../services/r2.js';
import { config } from '../config.js';
import { evaluateAchievements } from '../services/gamification.js';
import { enqueue } from '../services/jobs.js';

export async function listSnippets(c) {
  const language = c.query.language;
  const sort = c.query.sort === 'top' ? 'top' : 'recent';
  const mine = c.query.mine === '1' && c.user;
  const page = Math.max(1, Number(c.query.page) || 1);
  const pageSize = 20;

  const where = [];
  const params = [];
  if (!mine) where.push('s.is_public = 1');
  else where.push('s.user_id = ?'), params.push(c.user.id);
  if (language) {
    where.push('s.language = ?');
    params.push(language);
  }

  const rows = await query(
    c.env,
    `SELECT s.id, s.title, s.language, LENGTH(s.content) AS size, s.created_at, u.username, u.role, u.avatar_key,
            CASE WHEN s.rating_count > 0 THEN ROUND(s.rating_sum * 1.0 / s.rating_count, 2) ELSE NULL END AS avg_rating,
            s.rating_count
     FROM snippets s JOIN users u ON u.id = s.user_id
     WHERE ${where.join(' AND ')}
     ORDER BY ${sort === 'top' ? 'avg_rating DESC, s.rating_count DESC' : 's.created_at DESC'}
     LIMIT ? OFFSET ?`,
    [...params, pageSize, (page - 1) * pageSize]
  );

  return ok({
    page,
    snippets: (rows.results || []).map(r => ({
      id: r.id,
      title: r.title,
      language: r.language,
      size: r.size,
      author: r.username,
      role: r.role,
      author_avatar: r.avatar_key ? `/files/${r.avatar_key}` : null,
      avg_rating: r.avg_rating,
      rating_count: r.rating_count,
      created_at: r.created_at
    }))
  });
}

export async function createSnippet(c) {
  const cfg = config(c.env);
  const body = await readJson(c, cfg.maxSnippetBytes);
  const input = validate({
    title: v.string({ min: 3, max: 120 }),
    language: v.string({ min: 2, max: 20 }),
    content: v.string({ min: 1, max: 262144 }),
    is_public: v.boolean({ default: true })
  }, body);

  const id = await run(c.env, 'INSERT INTO snippets (user_id, title, language, content, is_public) VALUES (?, ?, ?, ?, ?)', [
    c.user.id, sanitizeText(input.title, 120), input.language, input.content, input.is_public ? 1 : 0
  ]).then(r => r.meta?.last_row_id);

  const mirrorKey = `snippets/${crypto.randomUUID()}.txt`;
  await putObject(c.env, {
    key: mirrorKey,
    body: new TextEncoder().encode(input.content),
    mime: 'text/plain',
    userId: c.user.id,
    kind: 'snippet',
    originalName: `${input.title}.txt`,
    size: input.content.length,
    isPublic: false
  });
  await run(c.env, 'UPDATE snippets SET file_key = ? WHERE id = ?', [mirrorKey, id]);

  try {
    if (typeof c.env.CODE_ANALYSIS_SERVICE !== 'undefined' && c.env.CODE_ANALYSIS_SERVICE) {
      await c.env.CODE_ANALYSIS_SERVICE.fetch('https://analysis/scan', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ language: input.language, content: input.content.slice(0, 100000) })
      });
    }
  } catch {}

  await evaluateAchievements(c.env, c.user.id).then(awarded => {
    if (awarded.length > 0) return enqueue(c.env, 'achievement_detected', { userId: c.user.id, achievements: awarded });
  });

  return created({ id, mirrored_to_r2: true });
}

async function loadOwnedSnippet(c, id) {
  const snippet = await first(c.env, 'SELECT * FROM snippets WHERE id = ?', [Number(id)]);
  if (!snippet) throw errors.notFound('Snippet not found');
  const owned = Boolean(c.user && (snippet.user_id === c.user.id || ['admin', 'owner'].includes(c.user.role)));
  return { snippet, owned };
}

export async function getSnippet(c) {
  const { snippet, owned } = await loadOwnedSnippet(c, c.params.id);
  if (!snippet.is_public && !owned) throw errors.forbidden('This snippet is private');
  const author = await first(c.env, 'SELECT username, role, avatar_key FROM users WHERE id = ?', [snippet.user_id]);
  const myRating = c.user
    ? await first(c.env, 'SELECT rating FROM snippet_ratings WHERE snippet_id = ? AND user_id = ?', [snippet.id, c.user.id])
    : null;
  return ok({
    snippet: {
      id: snippet.id,
      title: snippet.title,
      language: snippet.language,
      content: snippet.content,
      is_public: Boolean(snippet.is_public),
      avg_rating: snippet.rating_count ? Number((snippet.rating_sum / snippet.rating_count).toFixed(2)) : null,
      rating_count: snippet.rating_count,
      created_at: snippet.created_at
    },
    author: { username: author?.username, role: author?.role, avatar_url: author?.avatar_key ? `/files/${author.avatar_key}` : null },
    my_rating: myRating?.rating || null,
    can_edit: owned
  });
}

export async function updateSnippet(c) {
  const { snippet, owned } = await loadOwnedSnippet(c, c.params.id);
  if (!owned) throw errors.forbidden('Not your snippet');
  const body = await readJson(c);
  const input = validate({
    title: v.string({ min: 3, max: 120, optional: true }),
    content: v.string({ min: 1, max: 262144, optional: true }),
    is_public: v.boolean({ optional: true })
  }, body);
  await run(c.env, 'UPDATE snippets SET title = COALESCE(?, title), content = COALESCE(?, content), is_public = COALESCE(?, is_public) WHERE id = ?', [
    input.title !== undefined ? sanitizeText(input.title, 120) : null,
    input.content ?? null,
    input.is_public === undefined ? null : input.is_public ? 1 : 0,
    snippet.id
  ]);
  return ok({ updated: true });
}

export async function deleteSnippet(c) {
  const { snippet, owned } = await loadOwnedSnippet(c, c.params.id);
  if (!owned) throw errors.forbidden('Not your snippet');
  if (snippet.file_key) await deleteObject(c.env, snippet.file_key).catch(() => {});
  await run(c.env, 'DELETE FROM snippets WHERE id = ?', [snippet.id]);
  return ok({ deleted: true });
}
