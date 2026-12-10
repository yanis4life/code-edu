const encoder = new TextEncoder();

export function b64urlEncode(bytes) {
  let bin = '';
  for (const b of bytes) bin += String.fromCharCode(b);
  return btoa(bin).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

export function b64urlDecode(str) {
  const pad = str.length % 4 === 0 ? '' : '='.repeat(4 - (str.length % 4));
  const bin = atob(str.replace(/-/g, '+').replace(/_/g, '/') + pad);
  const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

export function utf8ToB64url(str) {
  return b64urlEncode(encoder.encode(str));
}

export function b64urlToUtf8(str) {
  return new TextDecoder().decode(b64urlDecode(str));
}

export function uuid() {
  return crypto.randomUUID();
}

export function randomToken(bytes = 32) {
  const buf = new Uint8Array(bytes);
  crypto.getRandomValues(buf);
  return b64urlEncode(buf);
}

function timingSafeEqual(a, b) {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a.charCodeAt(i) ^ b.charCodeAt(i);
  return diff === 0;
}

async function hmacKey(secret) {
  if (typeof secret !== 'string' || secret.length < 32) throw new Error('Signing key unavailable');
  return crypto.subtle.importKey('raw', encoder.encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign', 'verify']);
}

async function hmacSign(key, data) {
  const sig = await crypto.subtle.sign('HMAC', key, encoder.encode(data));
  return b64urlEncode(new Uint8Array(sig));
}

export async function signJwt(payload, secret, ttlSeconds, issuer) {
  const now = Math.floor(Date.now() / 1000);
  const header = { alg: 'HS256', typ: 'JWT' };
  const body = { ...payload, iss: issuer, iat: now, exp: now + ttlSeconds };
  const head = utf8ToB64url(JSON.stringify(header));
  const data = `${head}.${utf8ToB64url(JSON.stringify(body))}`;
  const key = await hmacKey(secret);
  const sig = await hmacSign(key, data);
  return `${data}.${sig}`;
}

export async function verifyJwt(token, secret, issuer) {
  try {
    const parts = token.split('.');
    if (parts.length !== 3) return null;
    const [head, body, sig] = parts;
    const header = JSON.parse(b64urlToUtf8(head));
    if (header.alg !== 'HS256' || header.typ !== 'JWT') return null;
    const key = await hmacKey(secret);
    const expected = await hmacSign(key, `${head}.${body}`);
    if (!timingSafeEqual(sig, expected)) return null;
    const claims = JSON.parse(b64urlToUtf8(body));
    const now = Math.floor(Date.now() / 1000);
    if (claims.iss !== issuer) return null;
    if (!Number.isFinite(claims.exp) || claims.exp <= now) return null;
    return claims;
  } catch {
    return null;
  }
}

export async function hashPassword(password, secret, iterations) {
  const saltBuf = new Uint8Array(16);
  crypto.getRandomValues(saltBuf);
  const salt = b64urlEncode(saltBuf);
  const derived = await pbkdf2(password, salt, iterations);
  return `pbkdf2$${iterations}$${salt}$${derived}`;
}

export async function verifyPassword(password, stored, fallbackIterations) {
  try {
    const [scheme, iterStr, salt, digest] = stored.split('$');
    if (scheme !== 'pbkdf2') return false;
    const iterations = Number(iterStr) || fallbackIterations;
    const derived = await pbkdf2(password, salt, iterations);
    return timingSafeEqual(derived, digest);
  } catch {
    return false;
  }
}

async function pbkdf2(password, salt, iterations) {
  const baseKey = await crypto.subtle.importKey('raw', encoder.encode(password), 'PBKDF2', false, ['deriveBits']);
  const bits = await crypto.subtle.deriveBits(
    { name: 'PBKDF2', salt: b64urlDecode(salt), iterations, hash: 'SHA-256' },
    baseKey,
    256
  );
  return b64urlEncode(new Uint8Array(bits));
}

export async function sha256Hex(data) {
  const digest = await crypto.subtle.digest('SHA-256', typeof data === 'string' ? encoder.encode(data) : data);
  return [...new Uint8Array(digest)].map(b => b.toString(16).padStart(2, '0')).join('');
}

export async function sigv4Presign({ accessKeyId, secretAccessKey, host, region, service, method, path, query, expires }) {
  const now = new Date();
  const amzDate = now.toISOString().replace(/[:-]|\.\d{3}/g, '');
  const dateStamp = amzDate.slice(0, 8);
  const scope = `${dateStamp}/${region}/${service}/aws4_request`;
  const canonicalQuery = Object.entries({ ...query, 'X-Amz-Algorithm': 'AWS4-HMAC-SHA256', 'X-Amz-Credential': `${accessKeyId}/${scope}`, 'X-Amz-Date': amzDate, 'X-Amz-Expires': String(expires), 'X-Amz-SignedHeaders': 'host' })
    .map(([k, v]) => [encodeURIComponent(k).replace(/[!'()*]/g, c => `%${c.charCodeAt(0).toString(16).toUpperCase()}`), encodeURIComponent(v).replace(/[!'()*]/g, c => `%${c.charCodeAt(0).toString(16).toUpperCase()}`)])
    .sort((a, b) => a[0] < b[0] ? -1 : 1)
    .map(([k, v]) => `${k}=${v}`)
    .join('&');
  const canonicalRequest = [method, path, canonicalQuery, `host:${host}\n`, 'host', 'UNSIGNED-PAYLOAD'].join('\n');
  const stringToSign = ['AWS4-HMAC-SHA256', amzDate, scope, await sha256Hex(canonicalRequest)].join('\n');
  const kDate = await rawHmac(encoder.encode(`AWS4${secretAccessKey}`), dateStamp);
  const kRegion = await rawHmac(kDate, region);
  const kService = await rawHmac(kRegion, service);
  const kSigning = await rawHmac(kService, 'aws4_request');
  const signature = await rawHmac(kSigning, stringToSign);
  const hexSig = [...signature].map(b => b.toString(16).padStart(2, '0')).join('');
  return `https://${host}${path}?${canonicalQuery}&X-Amz-Signature=${hexSig}`;
}

async function rawHmac(keyData, message) {
  const isKeyObj = keyData instanceof CryptoKey || (keyData && keyData.constructor && keyData.constructor.name === 'CryptoKey');
  const key = isKeyObj
    ? keyData
    : await crypto.subtle.importKey('raw', keyData instanceof Uint8Array ? keyData : encoder.encode(keyData), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  return new Uint8Array(await crypto.subtle.sign('HMAC', key, encoder.encode(message)));
}
