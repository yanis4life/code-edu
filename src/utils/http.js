export class HttpError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export const errors = {
  badRequest: (msg = 'Invalid request') => new HttpError(400, 'bad_request', msg),
  unauthorized: (msg = 'Authentication required') => new HttpError(401, 'unauthorized', msg),
  forbidden: (msg = 'Not allowed') => new HttpError(403, 'forbidden', msg),
  notFound: (msg = 'Not found') => new HttpError(404, 'not_found', msg),
  conflict: (msg = 'Already exists') => new HttpError(409, 'conflict', msg),
  tooLarge: (msg = 'File too large') => new HttpError(413, 'too_large', msg),
  tooMany: (msg = 'Too many requests, slow down') => new HttpError(429, 'rate_limited', msg),
  server: (msg = 'Something went wrong on our side') => new HttpError(500, 'server_error', msg),
  unavailable: (msg = 'Service temporarily unavailable') => new HttpError(503, 'unavailable', msg)
};

export function ok(data, init = {}) {
  return Response.json({ ok: true, data }, init);
}

export function created(data) {
  return Response.json({ ok: true, data }, { status: 201 });
}

export function fail(err) {
  const status = err.status || 500;
  const code = err.code || 'server_error';
  const message = status >= 500 ? 'Something went wrong. Please try again.' : err.message;
  return Response.json({ ok: false, error: { code, message } }, { status });
}

export function parseCookies(req) {
  const header = req.headers.get('Cookie') || '';
  const jar = {};
  for (const part of header.split(';')) {
    const idx = part.indexOf('=');
    if (idx > -1) {
      try { jar[part.slice(0, idx).trim()] = decodeURIComponent(part.slice(idx + 1).trim()); } catch {}
    }
  }
  return jar;
}

export function serializeCookie(name, value, opts = {}) {
  const parts = [`${name}=${encodeURIComponent(value)}`, 'Path=' + (opts.path || '/')];
  if (opts.maxAge !== undefined) parts.push(`Max-Age=${opts.maxAge}`);
  if (opts.httpOnly) parts.push('HttpOnly');
  if (opts.secure) parts.push('Secure');
  if (opts.sameSite) parts.push(`SameSite=${opts.sameSite}`);
  return parts.join('; ');
}

export async function readBody(c, limit) {
  const len = Number(c.req.headers.get('Content-Length') || 0);
  if (len > limit) throw errors.tooLarge('Request body too large');
  if (!c.req.body) return new Uint8Array();
  const reader = c.req.body.getReader();
  const chunks = [];
  let size = 0;
  try {
    while (true) {
      const { done, value } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > limit) {
        await reader.cancel();
        throw errors.tooLarge('Request body too large');
      }
      chunks.push(value);
    }
  } finally {
    reader.releaseLock();
  }
  const body = new Uint8Array(size);
  let offset = 0;
  for (const chunk of chunks) { body.set(chunk, offset); offset += chunk.byteLength; }
  return body;
}

export async function readJson(c, limit = 262144) {
  const text = new TextDecoder().decode(await readBody(c, limit));
  if (!text) return {};
  try {
    const parsed = JSON.parse(text);
    if (typeof parsed !== 'object' || parsed === null || Array.isArray(parsed)) throw new Error();
    return parsed;
  } catch {
    throw errors.badRequest('Body must be valid JSON');
  }
}

export function clientIp(req) {
  return (
    req.headers.get('CF-Connecting-IP') ||
    req.headers.get('X-Forwarded-For')?.split(',')[0]?.trim() ||
    'unknown'
  );
}

export function escapeHtml(str) {
  return String(str ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

export function sanitizeText(str, maxLen = 5000) {
  return escapeHtml(String(str ?? '')).slice(0, maxLen);
}
