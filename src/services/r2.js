import { first, run } from './db.js';
import { verifyJwt, signJwt, sigv4Presign } from '../utils/crypto.js';

export async function putObject(env, { key, body, mime, userId = null, kind = 'misc', originalName = '', size = 0, isPublic = false }) {
  await env.STORAGE.put(key, body, {
    httpMetadata: { contentType: mime || 'application/octet-stream' }
  });
  await run(
    env,
    'INSERT OR REPLACE INTO files (key, user_id, kind, original_name, mime_type, size, public) VALUES (?, ?, ?, ?, ?, ?, ?)',
    [key, userId, kind, originalName, mime || '', size, isPublic ? 1 : 0]
  );
  return key;
}

export async function getObject(env, key) {
  return env.STORAGE.get(key);
}

export async function deleteObject(env, key) {
  await env.STORAGE.delete(key);
  await run(env, 'UPDATE files SET deleted = 1 WHERE key = ?', [key]);
}

export function publicUrl(key) {
  return `/files/${key}`;
}

export async function signedUrl(env, key, expiresSeconds = 300) {
  const accountId = env.R2_S3_ACCOUNT_ID;
  const accessKeyId = env.R2_ACCESS_KEY_ID;
  const secretAccessKey = env.R2_SECRET_ACCESS_KEY;
  if (accountId && accessKeyId && secretAccessKey) {
    return sigv4Presign({
      accessKeyId,
      secretAccessKey,
      host: `${accountId}.r2.cloudflarestorage.com`,
      region: 'auto',
      service: 's3',
      method: 'GET',
      path: `/code-edu-files/${key}`,
      query: {},
      expires: Math.min(expiresSeconds, 604800)
    });
  }
  return `/files/${key}?token=${await signJwt({ key }, env.JWT_SECRET, expiresSeconds, 'code-edu-file')}`;
}

export async function verifyFileToken(env, key, token) {
  const claims = await verifyJwt(token, env.JWT_SECRET, 'code-edu-file');
  return claims && claims.key === key;
}

export async function fileMeta(env, key) {
  return first(env, 'SELECT * FROM files WHERE key = ? AND deleted = 0', [key]);
}