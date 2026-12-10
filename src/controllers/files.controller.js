import { first, query } from '../services/db.js';
import { ok, errors, readBody } from '../utils/http.js';
import { config } from '../config.js';
import { putObject } from '../services/r2.js';
import { enqueue, jobStatus } from '../services/jobs.js';

export async function createUpload(c) {
  const cfg = config(c.env);
  const kind = c.query.kind || 'attachment';
  if (!['avatar', 'attachment'].includes(kind)) throw errors.badRequest('Unknown upload kind');

  const contentType = (c.req.headers.get('Content-Type') || '').split(';')[0].trim();
  const declaredSize = Number(c.req.headers.get('Content-Length') || 0);

  if (kind === 'attachment') {
    const allowedMimes = [
      'application/pdf', 'text/plain', 'text/markdown', 'image/png', 'image/jpeg', 'image/webp',
      'application/zip', 'application/gzip'
    ];
    validateUpload(contentType, declaredSize, allowedMimes, cfg.maxAttachmentBytes);
    const buf = await readBody(c, cfg.maxAttachmentBytes);
    validateUpload(contentType, buf.byteLength, allowedMimes, cfg.maxAttachmentBytes);
    const ext = extensionFor(contentType);
    const key = `attachments/${crypto.randomUUID()}.${ext}`;
    await putObject(c.env, {
      key, body: buf, mime: contentType, userId: c.user.id, kind: 'attachment',
      originalName: c.req.headers.get('X-Filename') || key, size: buf.byteLength, isPublic: false
    });
    return ok({ key, url: `/files/${key}`, size: buf.byteLength });
  }

  throw errors.badRequest('Use the avatar endpoint for avatars');
}

function validateUpload(mime, size, allowed, maxBytes) {
  if (!mime || !allowed.includes(mime)) {
    throw errors.badRequest(`Unsupported file type. Allowed: ${allowed.join(', ')}`);
  }
  if (size <= 0) throw errors.badRequest('Empty file');
  if (size > maxBytes) throw errors.tooLarge(`File exceeds the ${Math.round(maxBytes / 1048576)}MB limit`);
}

function extensionFor(mime) {
  const map = {
    'application/pdf': 'pdf', 'text/plain': 'txt', 'text/markdown': 'md',
    'image/png': 'png', 'image/jpeg': 'jpg', 'image/webp': 'webp',
    'application/zip': 'zip', 'application/gzip': 'gz'
  };
  return map[mime] || 'bin';
}

export async function requestResumeExport(c) {
  const job = await enqueue(c.env, 'pdf_export', { userId: c.user.id });
  return ok({ job_id: job.id, queued: job.queued, message: 'Your resume is being generated.' });
}

export async function getExportStatus(c) {
  const job = await jobStatus(c.env, c.params.jobId);
  if (!job) throw errors.notFound('Export job not found');
  if (job.type !== 'pdf_export' && job.type !== 'data_export') throw errors.forbidden();
  const payloadJob = await first(c.env, 'SELECT payload_json FROM jobs WHERE id = ?', [c.params.jobId]);
  const ownerId = payloadJob ? JSON.parse(payloadJob.payload_json).userId : null;
  if (ownerId !== c.user.id && c.user.role !== 'admin') throw errors.forbidden();

  if (job.status !== 'done') {
    return ok({ status: job.status, download_url: null });
  }
  let fileKey = null;
  try {
    fileKey = JSON.parse(job.result).file_key;
  } catch {}
  if (!fileKey) return ok({ status: 'error', download_url: null });

  const { signedUrl } = await import('../services/r2.js');
  const url = await signedUrl(c.env, fileKey, 600);
  return ok({ status: 'done', download_url: url, expires_in: 600 });
}

export async function serveFile(c) {
  const key = c.params.wild;
  const token = c.query.token;

  const meta = await first(c.env, 'SELECT * FROM files WHERE key = ? AND deleted = 0', [key]);
  if (!meta) throw errors.notFound('File not found');

  let authorized = Boolean(meta.public);
  if (meta.kind === 'project') {
    const project = await first(c.env, 'SELECT visibility FROM projects WHERE file_key = ?', [key]);
    authorized = project?.visibility === 'public';
  }
  if (!authorized && token) {
    const { verifyJwt } = await import('../utils/crypto.js');
    const claims = await verifyJwt(token, c.env.JWT_SECRET, 'code-edu-file');
    authorized = claims && claims.key === key;
  }
  if (!authorized && c.user && (meta.user_id === c.user.id || c.user.role === 'admin')) {
    authorized = true;
  }
  if (!authorized && c.user && meta.kind === 'attachment') {
    authorized = Boolean(await first(c.env, 'SELECT id FROM messages WHERE attachment_key = ? AND recipient_id = ? LIMIT 1', [key, c.user.id]));
  }
  if (!authorized) throw errors.forbidden('No access to this file');

  const object = await c.env.STORAGE.get(key);
  if (!object) throw errors.notFound('File not found');
  const headers = new Headers();
  headers.set('Content-Type', meta.mime_type || object.httpMetadata?.contentType || 'application/octet-stream');
  headers.set('Content-Length', String(object.size));
  headers.set('Cache-Control', meta.kind === 'avatar' && meta.public ? 'public, max-age=86400' : 'private, no-store');
  headers.set('Content-Security-Policy', "sandbox; default-src 'none'");
  if (meta.kind !== 'avatar') {
    headers.set('Content-Disposition', `attachment; filename="${encodeURIComponent(meta.original_name)}"`);
  }
  return new Response(object.body, { headers });
}
