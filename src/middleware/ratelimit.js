import { clientIp, errors } from '../utils/http.js';
import { config } from '../config.js';

function classify(pathname, method) {
  if (pathname.startsWith('/api/v1/auth')) return ['auth', config => config.rateAuth];
  if (method === 'GET' || method === 'HEAD') return ['read', config => config.rateRead];
  return ['write', config => config.rateWrite];
}

async function kvIncr(env, key, ttlSeconds) {
  const current = Number((await env.CACHE.get(key)) || 0);
  const next = current + 1;
  await env.CACHE.put(key, String(next), { expirationTtl: ttlSeconds });
  return next;
}

export async function rateLimit(c) {
  if (!c.env.CACHE) return;
  const [klass, limitOf] = classify(c.url.pathname, c.req.method);
  const limit = limitOf(config(c.env));
  const minuteBucket = Math.floor(Date.now() / 60000);
  let key = `rl:${klass}:${clientIp(c.req)}:${minuteBucket}`;
  if (c.user?.id) key += `:u${c.user.id}`;
  const count = await kvIncr(c.env.CACHE, key, 65).catch(() => 0);
  if (count > limit) {
    throw errors.tooMany();
  }
}
