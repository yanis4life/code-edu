import { first } from '../services/db.js';
import { verifyJwt } from '../utils/crypto.js';
import { errors } from '../utils/http.js';
import { wallet } from '../controllers/economy.controller.js';
import { config } from '../config.js';

export async function optionalAuth(c) {
  const token = bearerToken(c.req);
  if (!token) return null;
  const cfg = config(c.env);
  const claims = await verifyJwt(token, cfg.jwtSecret, cfg.issuer);
  if (!claims || claims.typ !== 'access') return null;
  const user = await first(
    c.env,
    'SELECT id, username, email, bio, avatar_key, xp, level, role, banned, streak, longest_streak, last_active_date, settings_json, created_at FROM users WHERE id = ?',
    [claims.sub]
  );
  if (!user || user.banned) return null;
  delete user.banned;
  Object.assign(user, await wallet(c.env, user.id));
  return user;
}

export function requireAuth() {
  return async (c) => {
    const user = c.user ?? (await optionalAuth(c));
    if (!user) throw errors.unauthorized();
    c.user = user;
  };
}

export function requireAdmin() {
  return async (c) => {
    const user = c.user ?? (await optionalAuth(c));
    if (!user) throw errors.unauthorized();
    if (!['admin', 'owner'].includes(user.role)) throw errors.forbidden('Admin access required');
    c.user = user;
  };
}

export function bearerToken(req) {
  const header = req.headers.get('Authorization') || '';
  if (header.startsWith('Bearer ')) return header.slice(7).trim();
  return null;
}
