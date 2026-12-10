import { first, run, query } from '../services/db.js';
import { ok, created, errors, readJson, readBody, sanitizeText } from '../utils/http.js';
import { v, validate } from '../utils/validate.js';
import { putObject, deleteObject } from '../services/r2.js';
import { config } from '../config.js';
import { uuid } from '../utils/crypto.js';

function repositoryUrl(value) {
  if (!value) return value;
  try {
    const url = new URL(value);
    if (url.protocol === 'https:' && !url.username && !url.password) return url.href;
  } catch {}
  throw errors.badRequest('Repository URL must use HTTPS');
}

export async function listProjects(c) {
  const mine = c.query.mine === '1' && c.user;
  const page = Math.max(1, Number(c.query.page) || 1);
  const pageSize = 20;
  const where = [];
  const params = [];
  if (mine && c.user) {
    where.push('p.user_id = ?');
    params.push(c.user.id);
  } else {
    where.push("p.visibility = 'public'");
  }
  if (c.query.lang) {
    where.push('p.language = ?');
    params.push(c.query.lang);
  }
  const rows = await query(
    c.env,
    `SELECT p.id, p.title, p.description, p.language, p.visibility, p.file_size, p.file_name, p.stars, p.created_at, p.updated_at, u.username, u.role, u.avatar_key
     FROM projects p JOIN users u ON u.id = p.user_id
     WHERE ${where.join(' AND ')}
     ORDER BY p.created_at DESC LIMIT ? OFFSET ?`,
    [...params, pageSize, (page - 1) * pageSize]
  );
  return ok({
    page,
    projects: (rows.results || []).map(r => ({
      id: r.id,
      title: r.title,
      description: r.description,
      language: r.language,
      visibility: r.visibility,
      file_size: r.file_size,
      file_name: r.file_name,
      stars: r.stars,
      author: r.username,
      role: r.role,
      author_avatar: r.avatar_key ? `/files/${r.avatar_key}` : null,
      created_at: r.created_at,
      updated_at: r.updated_at
    }))
  });
}

export async function getProject(c) {
  const project = await first(c.env, 'SELECT * FROM projects WHERE id = ?', [Number(c.params.id)]);
  if (!project) throw errors.notFound('Project not found');
  if (project.visibility === 'private' && (!c.user || project.user_id !== c.user.id)) {
    throw errors.forbidden('This project is private');
  }
  const author = await first(c.env, 'SELECT username, role, avatar_key FROM users WHERE id = ?', [project.user_id]);
  return ok({
    project: {
      id: project.id,
      title: project.title,
      description: project.description,
      language: project.language,
      visibility: project.visibility,
      file_key: c.user && project.user_id === c.user.id ? project.file_key : null,
      file_size: project.file_size,
      file_name: project.file_name,
      repo_url: project.repo_url,
      stars: project.stars,
      created_at: project.created_at,
      updated_at: project.updated_at
    },
    author: { username: author?.username, role: author?.role, avatar_url: author?.avatar_key ? `/files/${author.avatar_key}` : null },
    can_edit: Boolean(c.user && project.user_id === c.user.id)
  });
}

export async function createProject(c) {
  const body = await readJson(c);
  const input = validate({
    title: v.string({ min: 3, max: 120 }),
    description: v.string({ min: 0, max: 2000, optional: true }),
    language: v.string({ min: 0, max: 30, optional: true }),
    visibility: v.enum(['public', 'private'], { default: 'public' }),
    repo_url: v.string({ min: 0, max: 500, optional: true })
  }, body);
  const result = await run(
    c.env,
    'INSERT INTO projects (user_id, title, description, language, visibility, repo_url) VALUES (?, ?, ?, ?, ?, ?)',
    [c.user.id, sanitizeText(input.title, 120), sanitizeText(input.description || '', 2000), input.language || '', input.visibility, repositoryUrl(input.repo_url) || '']
  );
  return created({ project_id: result.meta?.last_row_id });
}

export async function updateProject(c) {
  const project = await first(c.env, 'SELECT * FROM projects WHERE id = ?', [Number(c.params.id)]);
  if (!project) throw errors.notFound('Project not found');
  if (project.user_id !== c.user.id && !['admin', 'owner'].includes(c.user.role)) throw errors.forbidden();
  const body = await readJson(c);
  const input = validate({
    title: v.string({ min: 3, max: 120, optional: true }),
    description: v.string({ min: 0, max: 2000, optional: true }),
    language: v.string({ min: 0, max: 30, optional: true }),
    visibility: v.enum(['public', 'private'], { optional: true }),
    repo_url: v.string({ min: 0, max: 500, optional: true })
  }, body);
  await run(
    c.env,
    `UPDATE projects SET
      title = COALESCE(?, title), description = COALESCE(?, description),
      language = COALESCE(?, language), visibility = COALESCE(?, visibility),
      repo_url = COALESCE(?, repo_url), updated_at = datetime('now')
     WHERE id = ?`,
    [
      input.title !== undefined ? sanitizeText(input.title, 120) : null,
      input.description !== undefined ? sanitizeText(input.description, 2000) : null,
      input.language ?? null,
      input.visibility ?? null,
      repositoryUrl(input.repo_url) ?? null,
      project.id
    ]
  );
  if (input.visibility !== undefined && project.file_key) {
    await run(c.env, 'UPDATE files SET public = ? WHERE key = ?', [input.visibility === 'public' ? 1 : 0, project.file_key]);
  }
  return ok({ updated: true });
}

export async function deleteProject(c) {
  const project = await first(c.env, 'SELECT * FROM projects WHERE id = ?', [Number(c.params.id)]);
  if (!project) throw errors.notFound('Project not found');
  if (project.user_id !== c.user.id && !['admin', 'owner'].includes(c.user.role)) throw errors.forbidden();
  if (project.file_key) await deleteObject(c.env, project.file_key).catch(() => {});
  await run(c.env, 'DELETE FROM projects WHERE id = ?', [project.id]);
  return ok({ deleted: true });
}

export async function uploadProjectFile(c) {
  const project = await first(c.env, 'SELECT * FROM projects WHERE id = ?', [Number(c.params.id)]);
  if (!project) throw errors.notFound('Project not found');
  if (project.user_id !== c.user.id) throw errors.forbidden();

  const contentType = c.req.headers.get('Content-Type') || 'application/zip';
  const allowedMimes = ['application/zip', 'application/gzip', 'application/x-tar', 'application/x-gzip', 'application/x-bzip2'];
  if (!allowedMimes.includes(contentType)) {
    throw errors.badRequest('Please upload a compressed archive (zip, tar, gz)');
  }
  const size = Number(c.req.headers.get('Content-Length') || 0);
  if (size <= 0) throw errors.badRequest('Empty file');
  const maxBytes = 50 * 1024 * 1024;
  if (size > maxBytes) throw errors.tooLarge('File exceeds 50MB limit');

  const buf = await readBody(c, maxBytes);
  if (!buf.byteLength) throw errors.badRequest('Empty file');
  const ext = contentType === 'application/zip' ? 'zip' : contentType === 'application/gzip' ? 'tar.gz' : 'tar';
  const key = `projects/${crypto.randomUUID()}.${ext}`;
  const originalName = c.req.headers.get('X-Filename') || `project-${project.id}.${ext}`;

  if (project.file_key) {
    await deleteObject(c.env, project.file_key).catch(() => {});
  }
  await putObject(c.env, {
    key, body: buf, mime: contentType, userId: c.user.id, kind: 'project',
    originalName, size: buf.byteLength, isPublic: project.visibility === 'public'
  });
  await run(
    c.env,
    "UPDATE projects SET file_key = ?, file_size = ?, file_name = ?, updated_at = datetime('now') WHERE id = ?",
    [key, buf.byteLength, originalName, project.id]
  );
  return ok({ file_key: key, file_size: buf.byteLength, file_name: originalName });
}

export async function serveProjectFile(c) {
  const project = await first(c.env, 'SELECT * FROM projects WHERE id = ?', [Number(c.params.id)]);
  if (!project) throw errors.notFound('Project not found');
  if (!project.file_key) throw errors.notFound('No file uploaded');
  if (project.visibility === 'private' && (!c.user || project.user_id !== c.user.id)) {
    throw errors.forbidden('This project is private');
  }
  const object = await c.env.STORAGE.get(project.file_key);
  if (!object) throw errors.notFound('File not found');
  const headers = new Headers();
  headers.set('Content-Type', object.httpMetadata?.contentType || 'application/octet-stream');
  headers.set('Content-Disposition', `attachment; filename="${encodeURIComponent(project.file_name || 'project.zip')}"`);
  headers.set('Cache-Control', 'private, no-store');
  return new Response(object.body, { headers });
}

export async function starProject(c) {
  const project = await first(c.env, 'SELECT * FROM projects WHERE id = ?', [Number(c.params.id)]);
  if (!project) throw errors.notFound('Project not found');
  if (project.visibility === 'private') throw errors.forbidden('Cannot star private projects');
  const existing = await first(c.env, 'SELECT 1 AS x FROM project_stars WHERE project_id = ? AND user_id = ?', [project.id, c.user.id]);
  if (existing) {
    await run(c.env, 'DELETE FROM project_stars WHERE project_id = ? AND user_id = ?', [project.id, c.user.id]);
    await run(c.env, 'UPDATE projects SET stars = MAX(0, stars - 1) WHERE id = ?', [project.id]);
    return ok({ starred: false, stars: Math.max(0, project.stars - 1) });
  }
  await run(c.env, 'INSERT INTO project_stars (project_id, user_id) VALUES (?, ?)', [project.id, c.user.id]);
  await run(c.env, 'UPDATE projects SET stars = stars + 1 WHERE id = ?', [project.id]);
  return ok({ starred: true, stars: project.stars + 1 });
}
