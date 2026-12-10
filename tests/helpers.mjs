import { DatabaseSync } from 'node:sqlite';
import { readFileSync } from 'node:fs';
import { signJwt, hashPassword } from '../src/utils/crypto.js';
import worker from '../src/index.js';

export function database() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../schema/schema.sql', import.meta.url), 'utf8'));
  db.exec(readFileSync(new URL('../schema/economy.sql', import.meta.url), 'utf8'));
  db.exec(readFileSync(new URL('../schema/shop.sql', import.meta.url), 'utf8'));
  const prepare = sql => {
    let params = [];
    const statement = db.prepare(sql);
    return {
      bind(...values) { params = values; return this; },
      async first() { return statement.get(...params) || null; },
      async all() { return { results: statement.all(...params) }; },
      async run() {
        const result = statement.run(...params);
        return { meta: { changes: Number(result.changes), last_row_id: Number(result.lastInsertRowid) } };
      }
    };
  };
  return { prepare, raw: db, async batch(statements) { return Promise.all(statements.map(s => s.run())); } };
}

export async function environment() {
  const env = { DB: database(), JWT_SECRET: 'test-only-signing-key-with-at-least-32-characters', APP_ENV: 'test' };
  const objects = new Map();
  env.STORAGE = {
    async put(key, body, options) { objects.set(key, { body, size: body.byteLength, httpMetadata: options?.httpMetadata }); },
    async get(key) { return objects.get(key) || null; },
    async delete(key) { objects.delete(key); }
  };
  const hash = await hashPassword('Test-password-123', '', 1000);
  for (const username of ['yanis4life', 'other', 'admin']) {
    env.DB.raw.prepare('INSERT INTO users (id, username, email, password_hash, role) VALUES (?, ?, ?, ?, ?)').run(username, username, `${username}@example.test`, hash, username === 'admin' ? 'admin' : username === 'yanis4life' ? 'owner' : 'user');
  }
  return env;
}

export async function call(env, path, { method = 'GET', user, body, headers = {}, raw } = {}) {
  const requestHeaders = new Headers(headers);
  if (user) requestHeaders.set('Authorization', `Bearer ${await signJwt({ sub: user, typ: 'access' }, env.JWT_SECRET, 900, 'code-edu')}`);
  if (body !== undefined) requestHeaders.set('Content-Type', 'application/json');
  if (!['GET', 'HEAD', 'OPTIONS'].includes(method)) {
    if (!requestHeaders.has('Cookie')) requestHeaders.set('Cookie', 'csrf=test-csrf');
    if (!requestHeaders.has('X-CSRF-Token')) requestHeaders.set('X-CSRF-Token', 'test-csrf');
  }
  return worker.fetch(new Request('https://app.example.test' + path, { method, headers: requestHeaders, body: raw ?? (body === undefined ? undefined : JSON.stringify(body)) }), env, { waitUntil() {} });
}

export function lesson(env, level = 1) {
  const result = env.DB.raw.prepare("INSERT INTO lessons (language, level_num, title, theory) VALUES ('javascript', ?, ?, 'A complete lesson')").run(level, `Lesson ${level}`);
  const id = Number(result.lastInsertRowid);
  env.DB.raw.prepare("INSERT INTO challenges (id, lesson_id, type, prompt, solution_json, payload_json, hint) VALUES (?, ?, 'mcq', 'Choose zero', '{\"answer\":0}', '{\"options\":[\"zero\",\"one\"]}', 'Choose the first item')").run(id, id);
  return id;
}
