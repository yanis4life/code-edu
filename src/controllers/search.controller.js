import { ok } from '../utils/http.js';
import { query } from '../services/db.js';

export async function search(c) {
  const q = String(c.query.q || '').trim().slice(0, 100);
  const type = c.query.type || 'all';
  if (q.length < 2) return ok({ lessons: [], users: [], snippets: [], challenges: [] });

  const ftsQuery = q.split(/\s+/).map(t => `"${t.replace(/"/g, '')}"*`).join(' ');
  const result = {};

  if (type === 'all' || type === 'lessons') {
    const rows = await query(
      c.env,
      `SELECT l.id, l.title, l.language, l.level_num FROM lessons_fts f JOIN lessons l ON l.rowid = f.rowid
       WHERE lessons_fts MATCH ? LIMIT 10`,
      [ftsQuery]
    );
    result.lessons = rows.results || [];
  }
  if (type === 'all' || type === 'users') {
    const rows = await query(
      c.env,
      `SELECT username, role, avatar_key, xp FROM users_fts f JOIN users u ON u.rowid = f.rowid
       WHERE users_fts MATCH ? AND banned = 0 LIMIT 10`,
      [ftsQuery]
    );
    result.users = (rows.results || []).map(u => ({
      username: u.username,
      role: u.role,
      avatar_url: u.avatar_key ? `/files/${u.avatar_key}` : null,
      xp: u.xp
    }));
  }
  if (type === 'all' || type === 'snippets') {
    const rows = await query(
      c.env,
      `SELECT s.id, s.title, s.language FROM snippets s
       WHERE s.is_public = 1 AND (s.title LIKE ? OR s.content LIKE ?) LIMIT 10`,
      [`%${q}%`, `%${q}%`]
    );
    result.snippets = rows.results || [];
  }
  if (type === 'all' || type === 'challenges') {
    const rows = await query(
      c.env,
      `SELECT ch.id, ch.prompt, ch.type, l.language FROM challenges ch JOIN lessons l ON l.id = ch.lesson_id
       WHERE ch.prompt LIKE ? LIMIT 10`,
      [`%${q}%`]
    );
    result.challenges = rows.results || [];
  }
  return ok(result);
}
