import { parseCookies, serializeCookie, errors } from '../utils/http.js';

const SAFE_METHODS = new Set(['GET', 'HEAD', 'OPTIONS']);
const EXEMPT_PATHS = ['/api/v1/auth/login', '/api/v1/auth/register', '/api/v1/auth/refresh'];

export async function enforceOrigin(req) {
  if (SAFE_METHODS.has(req.method)) return;
  const origin = req.headers.get('Origin');
  if (!origin) return;
  try {
    if (new URL(origin).origin !== new URL(req.url).origin) throw errors.forbidden('Cross-origin request rejected');
  } catch (err) {
    if (err.status) throw err;
    throw errors.forbidden('Invalid request origin');
  }
}

export async function csrfProtection(c) {
  const { req } = c;
  if (SAFE_METHODS.has(req.method)) return;
  if (EXEMPT_PATHS.includes(c.url.pathname)) return;
  const cookies = parseCookies(req);
  const cookieToken = cookies['csrf'];
  const headerToken = req.headers.get('X-CSRF-Token');
  if (!cookieToken || !headerToken || cookieToken !== headerToken) {
    throw errors.forbidden('Missing or invalid CSRF token. Refresh the page and try again.');
  }
}

export function issueCsrfCookie(c) {
  const cookies = parseCookies(c.req);
  if (cookies['csrf']) return null;
  const token = crypto.randomUUID().replace(/-/g, '');
  return serializeCookie('csrf', token, { path: '/', sameSite: 'Strict', secure: true });
}
