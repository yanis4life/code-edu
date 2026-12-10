import { first, query, run } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';
import { FLASHCARDS } from '../data/shop-resources.js';
import { TOOLS } from '../data/shop-tools.js';

async function requireTool(c, id) {
  if (!(await first(c.env, 'SELECT 1 AS owned FROM purchases WHERE user_id = ? AND item_id = ?', [c.user.id, 'tool-' + id]))) throw errors.forbidden('Unlock this tool in the shop first');
}

export async function list(c) {
  const rows = await query(c.env, "SELECT item_id FROM purchases WHERE user_id = ? AND item_id LIKE 'tool-%'", [c.user.id]);
  return ok({ tools: Object.values(TOOLS).map(tool => ({ ...tool, owned: rows.results.some(p => p.item_id === tool.id) })) });
}

export async function flashcards(c) {
  await requireTool(c, 'flashcards');
  return ok({ cards: FLASHCARDS });
}

export async function notes(c) {
  await requireTool(c, 'notebook');
  const result = await query(c.env, 'SELECT id, title, language, content, updated_at FROM study_notes WHERE user_id = ? ORDER BY updated_at DESC, rowid DESC LIMIT 50', [c.user.id]);
  return ok({ notes: result.results });
}

export async function saveNote(c) {
  await requireTool(c, 'notebook');
  const body = await readJson(c, 60000);
  if (typeof body.id !== 'string' || !/^[a-zA-Z0-9-]{16,64}$/.test(body.id)) throw errors.badRequest('A valid note ID is required');
  if (typeof body.title !== 'string' || !body.title.trim() || body.title.length > 120) throw errors.badRequest('Give the note a title of 1 to 120 characters');
  if (typeof body.content !== 'string' || body.content.length > 12000) throw errors.badRequest('Notes can contain up to 12000 characters');
  const language = typeof body.language === 'string' && ['javascript', 'python', 'html', 'css', 'sql', 'php', 'java', 'kotlin', 'xml', 'text'].includes(body.language) ? body.language : 'text';
  const result = await first(c.env, `INSERT INTO study_notes (user_id, id, title, language, content)
    SELECT ?1, ?2, ?3, ?4, ?5 WHERE (SELECT COUNT(*) FROM study_notes WHERE user_id = ?1) < 50 OR EXISTS(SELECT 1 FROM study_notes WHERE user_id = ?1 AND id = ?2)
    ON CONFLICT(user_id, id) DO UPDATE SET title = excluded.title, language = excluded.language, content = excluded.content, updated_at = datetime('now') RETURNING id`, [c.user.id, body.id, body.title.trim(), language, body.content]);
  if (!result) throw errors.conflict('Notebook is full. Export or remove a note before adding another.');
  return ok({ saved: true, id: result.id });
}

export async function deleteNote(c) {
  await requireTool(c, 'notebook');
  await run(c.env, 'DELETE FROM study_notes WHERE user_id = ? AND id = ?', [c.user.id, c.params.id]);
  return ok({ deleted: true });
}
