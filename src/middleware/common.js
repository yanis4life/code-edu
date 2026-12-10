import { logger } from '../utils/logger.js';

export function securityHeaders(res) {
  res.headers.set('X-Content-Type-Options', 'nosniff');
  res.headers.set('Referrer-Policy', 'strict-origin-when-cross-origin');
  res.headers.set('Permissions-Policy', 'camera=(), microphone=(), geolocation=()');
  res.headers.set('X-Frame-Options', 'SAMEORIGIN');
  if (!res.headers.has('Cache-Control')) res.headers.set('Cache-Control', 'private, no-store');
  return res;
}

export function corsHeaders(env, req, res) {
  const origin = req.headers.get('Origin');
  if (origin) {
    let allowed = false;
    try {
      allowed = new URL(origin).origin === new URL(req.url).origin;
      if (!allowed && env.PUBLIC_ORIGIN && origin === env.PUBLIC_ORIGIN) allowed = true;
    } catch {}
    if (allowed) {
      res.headers.set('Access-Control-Allow-Origin', origin);
      res.headers.set('Vary', 'Origin');
      res.headers.set('Access-Control-Allow-Credentials', 'true');
      res.headers.set('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-CSRF-Token');
      res.headers.set('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
      res.headers.set('Access-Control-Max-Age', '86400');
    }
  }
  return res;
}

export async function requestLogger(c) {
  const start = Date.now();
  const requestId = crypto.randomUUID();
  c.requestId = requestId;
  return () => {
    logger.info('request', {
      requestId,
      method: c.req.method,
      path: c.url.pathname,
      status: c.responseStatus,
      ms: Date.now() - start
    });
  };
}
