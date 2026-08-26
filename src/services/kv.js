export async function cacheGet(env, key) {
  if (!env.CACHE) return null;
  try {
    const raw = await env.CACHE.get(key);
    return raw ? JSON.parse(raw) : null;
  } catch {
    return null;
  }
}

export async function cachePut(env, key, value, ttlSeconds = 60) {
  if (!env.CACHE) return;
  try {
    await env.CACHE.put(key, JSON.stringify(value), { expirationTtl: ttlSeconds });
  } catch {}
}

export async function cacheDelete(env, key) {
  if (!env.CACHE) return;
  try {
    await env.CACHE.delete(key);
  } catch {}
}

export async function cached(env, key, ttlSeconds, producer) {
  const hit = await cacheGet(env, key);
  if (hit !== null) return hit;
  const fresh = await producer();
  await cachePut(env, key, fresh, ttlSeconds);
  return fresh;
}
