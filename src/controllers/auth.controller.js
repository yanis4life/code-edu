import { first, run } from '../services/db.js';
import { ok, created, errors, readJson, parseCookies, serializeCookie } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { hashPassword, verifyPassword, signJwt, verifyJwt, randomToken, sha256Hex, uuid } from '../utils/crypto.js';
import { config } from '../config.js';
import { levelProgress, masteryForUser } from '../services/gamification.js';

const REFRESH_COOKIE = 'refresh_token';

async function issueSession(c, userId) {
  const cfg = config(c.env);
  const accessToken = await signJwt({ sub: userId, typ: 'access' }, cfg.jwtSecret, cfg.accessTtl, cfg.issuer);
  const refreshToken = randomToken(48);
  const expiresAt = new Date(Date.now() + cfg.refreshTtlDays * 86400000).toISOString();
  await run(c.env, 'INSERT INTO refresh_tokens (token_hash, user_id, expires_at) VALUES (?, ?, ?)', [
    await sha256Hex(refreshToken), userId, expiresAt
  ]);
  c.setCookies = c.setCookies || [];
  c.setCookies.push(
    serializeCookie(REFRESH_COOKIE, refreshToken, {
      path: '/api/v1/auth', httpOnly: true, secure: true, sameSite: 'Strict', maxAge: cfg.refreshTtlDays * 86400
    })
  );
  return accessToken;
}

async function rotateRefresh(c) {
  const cfg = config(c.env);
  const cookies = parseCookies(c.req);
  const presented = cookies[REFRESH_COOKIE];
  if (!presented) throw errors.unauthorized('No session');
  const hash = await sha256Hex(presented);
  const row = await first(c.env, 'SELECT * FROM refresh_tokens WHERE token_hash = ?', [hash]);
  const expires = row ? Date.parse(/(?:Z|[+-]\d\d:\d\d)$/.test(row.expires_at) ? row.expires_at : row.expires_at + 'Z') : NaN;
  if (!row || row.revoked || !Number.isFinite(expires) || expires <= Date.now()) {
    throw errors.unauthorized('Session expired');
  }
  const user = await first(c.env, 'SELECT id, banned FROM users WHERE id = ?', [row.user_id]);
  if (!user || user.banned) throw errors.unauthorized('Session expired');
  const replacement = randomToken(48);
  const expiresAt = new Date(Date.now() + cfg.refreshTtlDays * 86400000).toISOString();
  const consumed = await first(c.env, 'UPDATE refresh_tokens SET revoked = 1 WHERE token_hash = ? AND revoked = 0 RETURNING user_id', [hash]);
  if (!consumed) throw errors.unauthorized('Session expired');
  await run(c.env, 'INSERT INTO refresh_tokens (token_hash, user_id, expires_at) VALUES (?, ?, ?)', [
    await sha256Hex(replacement), row.user_id, expiresAt
  ]);
  const accessToken = await signJwt({ sub: row.user_id, typ: 'access' }, cfg.jwtSecret, cfg.accessTtl, cfg.issuer);
  c.setCookies = c.setCookies || [];
  c.setCookies.push(
    serializeCookie(REFRESH_COOKIE, replacement, {
      path: '/api/v1/auth', httpOnly: true, secure: true, sameSite: 'Strict', maxAge: cfg.refreshTtlDays * 86400
    })
  );
  return { access_token: accessToken, user_id: row.user_id };
}

function profileView(user) {
  return {
    id: user.id,
    username: user.username,
    email: user.email,
    bio: user.bio || '',
    avatar_url: user.avatar_key ? `/files/${user.avatar_key}` : null,
    ...levelProgress(user.xp),
    streak: user.streak,
    longest_streak: user.longest_streak,
    role: user.role,
    coins: user.coins || 0,
    accent: user.accent || 'lime',
    created_at: user.created_at
  };
}

export async function register(c) {
  const body = await readJson(c);
  const input = validate({
    username: v.username(),
    email: v.email(),
    password: v.string({ min: 8, max: 128 })
  }, body);
  const cfg = config(c.env);

  if (input.username.toLowerCase() === 'yanis4life') throw errors.conflict('This username is reserved');
  const existing = await first(c.env, 'SELECT id FROM users WHERE username = ? OR email = ?', [input.username, input.email]);
  if (existing) throw errors.conflict('Username or email already taken');

  const id = uuid();
  const passwordHash = await hashPassword(input.password, cfg.jwtSecret, cfg.pbkdf2Iterations);
  const role = 'user';
  await run(
    c.env,
    'INSERT INTO users (id, username, email, password_hash, role) VALUES (?, ?, ?, ?, ?)',
    [id, input.username, input.email, passwordHash, role]
  );
  const accessToken = await issueSession(c, id);
  const user = await first(c.env, 'SELECT * FROM users WHERE id = ?', [id]);
  const coins = (await first(c.env, 'SELECT coins, accent FROM wallets WHERE user_id = ?', [id])) || { coins: 0, accent: 'lime' };
  return created({ access_token: accessToken, user: profileView({ ...user, ...coins }) });
}

export async function login(c) {
  const body = await readJson(c);
  const input = validate({ login: v.string({ min: 3, max: 254 }), password: v.string({ min: 1, max: 128 }) }, body);
  const cfg = config(c.env);
  const user = await first(
    c.env,
    'SELECT * FROM users WHERE username = ? OR email = ?',
    [input.login.toLowerCase(), input.login.toLowerCase()]
  );
  if (!user || !(await verifyPassword(input.password, user.password_hash, cfg.pbkdf2Iterations))) {
    throw errors.unauthorized('Invalid credentials');
  }
  if (user.banned) throw errors.forbidden('This account has been suspended');
  const accessToken = await issueSession(c, user.id);
  const coins = (await first(c.env, 'SELECT coins, accent FROM wallets WHERE user_id = ?', [user.id])) || { coins: 0, accent: 'lime' };
  return ok({ access_token: accessToken, user: profileView({ ...user, ...coins }) });
}

export async function refresh(c) {
  const result = await rotateRefresh(c);
  return ok(result);
}

export async function logout(c) {
  const cookies = parseCookies(c.req);
  const presented = cookies[REFRESH_COOKIE];
  if (presented) {
    await run(c.env, 'UPDATE refresh_tokens SET revoked = 1 WHERE token_hash = ?', [await sha256Hex(presented)]);
  }
  c.setCookies = c.setCookies || [];
  c.setCookies.push(serializeCookie(REFRESH_COOKIE, '', { path: '/api/v1/auth', maxAge: 0 }));
  return ok({ logged_out: true });
}

export async function me(c) {
  if (!c.user) throw errors.unauthorized();
  const unread = await first(c.env, 'SELECT COUNT(*) AS n FROM notifications WHERE user_id = ? AND read_at IS NULL', [c.user.id]);
  const mastery = await masteryForUser(c.env, c.user.id);
  return ok({
    user: { ...profileView(c.user), settings: JSON.parse(c.user.settings_json || '{}') },
    unread_notifications: unread?.n || 0,
    mastery
  });
}
