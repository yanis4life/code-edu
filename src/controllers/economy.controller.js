import { RESOURCES } from '../data/shop-resources.js';
import { TOOLS } from '../data/shop-tools.js';
import { first, run, query } from '../services/db.js';
import { ok, errors, readJson } from '../utils/http.js';

export async function wallet(env, userId) {
  return await first(env, 'SELECT coins, accent FROM wallets WHERE user_id = ?', [userId]) || { coins: 0, accent: 'lime' };
}

export async function shop(c) {
  const items = await query(c.env, `SELECT s.*, EXISTS(SELECT 1 FROM purchases p WHERE p.user_id = ? AND p.item_id = s.id) AS owned FROM shop_items s ORDER BY price`, [c.user.id]);
  return ok({ ...await wallet(c.env, c.user.id), items: items.results.map(item => { const details = RESOURCES[item.id] || TOOLS[item.id] || { category: 'workspace' }; return { ...item, category: details.category, language: details.language, tool: details.tool }; }) });
}

export async function buy(c) {
  const body = await readJson(c, 2048);
  if (typeof body.item_id !== 'string') throw errors.badRequest('Choose a shop item');
  const item = await first(c.env, 'SELECT id FROM shop_items WHERE id = ?', [body.item_id]);
  if (!item) throw errors.notFound('Item not found');
  try {
    await run(c.env, 'INSERT INTO purchases (user_id, item_id) VALUES (?, ?) ON CONFLICT DO NOTHING', [c.user.id, item.id]);
  } catch (error) {
    if (error.message.includes('insufficient_coins')) throw errors.conflict('Not enough coins. Complete more levels first.');
    throw error;
  }
  return ok({ purchased: true, ...await wallet(c.env, c.user.id) });
}

export async function equip(c) {
  const body = await readJson(c, 2048);
  const item = body.item_id === 'default' ? { accent: 'lime' } : await first(c.env, `SELECT s.accent FROM purchases p JOIN shop_items s ON s.id = p.item_id WHERE p.user_id = ? AND p.item_id = ? AND s.id LIKE 'accent-%'`, [c.user.id, typeof body.item_id === 'string' ? body.item_id : '']);
  if (!item) throw errors.forbidden('Purchase this item first');
  await run(c.env, `INSERT INTO wallets (user_id, accent) VALUES (?, ?) ON CONFLICT(user_id) DO UPDATE SET accent = excluded.accent`, [c.user.id, item.accent]);
  return ok(await wallet(c.env, c.user.id));
}

export async function resource(c) {
  const item = RESOURCES[c.params.id];
  if (!item) throw errors.notFound('Resource not found');
  const owned = await first(c.env, 'SELECT 1 AS owned FROM purchases WHERE user_id = ? AND item_id = ?', [c.user.id, item.id]);
  if (!owned) throw errors.forbidden('Purchase this resource first');
  return new Response(item.body, { headers: { 'Content-Type': 'text/markdown; charset=utf-8', 'Content-Disposition': 'attachment; filename="' + item.id + '.md"', 'Cache-Control': 'private, no-store' } });
}
