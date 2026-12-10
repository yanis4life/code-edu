import test from 'node:test';
import assert from 'node:assert/strict';
import { environment, call, lesson } from './helpers.mjs';
import { signJwt, verifyJwt } from '../src/utils/crypto.js';
import { readJson, parseCookies } from '../src/utils/http.js';
import { grade } from '../src/services/grader.js';

for (const origin of ['https://attacker.test', 'null', 'malformed', 'http://app.example.test']) {
  test(`write rejects origin ${origin} without relying on Host`, async () => {
    const env = await environment();
    const response = await call(env, '/api/v1/auth/login', { method: 'POST', body: {}, headers: { Origin: origin } });
    assert.equal(response.status, 403);
    assert.equal(response.headers.get('X-Content-Type-Options'), 'nosniff');
  });
}

test('JSON size is enforced without a Content-Length header', async () => {
  await assert.rejects(readJson({ req: new Request('https://test', { method: 'POST', body: JSON.stringify({ data: 'a'.repeat(300) }) }) }, 100), { status: 413 });
  await assert.rejects(readJson({ req: new Request('https://test', { method: 'POST', body: '[]' }) }), { status: 400 });
});

test('malformed cookies are ignored', () => {
  assert.equal(parseCookies(new Request('https://test', { headers: { Cookie: 'broken=%XX; csrf=valid' } })).csrf, 'valid');
});

test('signing fails closed without a configured key and expired JWTs are rejected', async () => {
  await assert.rejects(signJwt({ sub: 'yanis4life' }, undefined, 900, 'code-edu'));
  const env = await environment();
  const expired = await signJwt({ sub: 'yanis4life' }, env.JWT_SECRET, 0, 'code-edu');
  assert.equal(await verifyJwt(expired, env.JWT_SECRET, 'code-edu'), null);
  const token = await signJwt({ sub: 'yanis4life' }, env.JWT_SECRET, 900, 'code-edu');
  assert.equal(await verifyJwt(token + 'x', env.JWT_SECRET, 'code-edu'), null);
  assert.equal(await verifyJwt(token, env.JWT_SECRET, 'wrong'), null);
});

test('registration cannot claim an administrator email', async () => {
  const env = await environment();
  env.ADMIN_EMAILS = 'owner@example.test';
  const response = await call(env, '/api/v1/auth/register', { method: 'POST', body: { username: 'newuser', email: 'owner@example.test', password: 'New-password-123' } });
  assert.equal(response.status, 201);
  assert.equal((await response.json()).data.user.role, 'user');
  assert.match(response.headers.get('Set-Cookie'), /HttpOnly/);
});

test('login, refresh rotation and replay rejection work for yanis4life', async () => {
  const env = await environment();
  const response = await call(env, '/api/v1/auth/login', { method: 'POST', body: { login: 'yanis4life', password: 'Test-password-123' } });
  assert.equal(response.status, 200);
  const cookie = response.headers.get('Set-Cookie').split(';')[0];
  const refresh = () => call(env, '/api/v1/auth/refresh', { method: 'POST', headers: { Cookie: cookie } });
  const results = await Promise.all([refresh(), refresh()]);
  assert.deepEqual(results.map(r => r.status).sort(), [200, 401]);
  assert.equal((await refresh()).status, 401);
});

for (const state of ['expired', 'invalid', 'banned']) {
  test(`refresh rejects ${state} sessions`, async () => {
    const env = await environment();
    const login = await call(env, '/api/v1/auth/login', { method: 'POST', body: { login: 'yanis4life', password: 'Test-password-123' } });
    const cookie = login.headers.get('Set-Cookie').split(';')[0];
    if (state === 'banned') env.DB.raw.exec("UPDATE users SET banned = 1 WHERE id = 'yanis4life'");
    else env.DB.raw.prepare('UPDATE refresh_tokens SET expires_at = ?').run(state === 'expired' ? '2020-01-01T00:00:00Z' : 'invalid');
    assert.equal((await call(env, '/api/v1/auth/refresh', { method: 'POST', headers: { Cookie: cookie } })).status, 401);
  });
}

test('authentication and CSRF protect private routes', async () => {
  const env = await environment();
  assert.equal((await call(env, '/api/v1/dashboard')).status, 401);
  assert.equal((await call(env, '/api/v1/users/me', { user: 'yanis4life', method: 'PUT', body: { bio: 'test' }, headers: { 'X-CSRF-Token': 'wrong' } })).status, 403);
  assert.equal((await call(env, '/api/v1/not-found')).status, 404);
  assert.equal((await call(env, '/api/v1/users/%XX')).status, 400);
});

test('private snippet comments and ratings reject non-owners', async () => {
  const env = await environment();
  env.DB.raw.exec("INSERT INTO snippets (id, user_id, title, language, content, is_public) VALUES (1, 'yanis4life', 'Private', 'javascript', 'secret', 0)");
  for (const user of [undefined, 'other']) {
    assert.equal((await call(env, '/api/v1/snippets/1/comments', { user })).status, 403);
  }
  assert.equal((await call(env, '/api/v1/snippets/1/comments', { user: 'yanis4life' })).status, 200);
  assert.equal((await call(env, '/api/v1/snippets/1/comments', { user: 'other', method: 'POST', body: { body: 'intrusion' } })).status, 403);
  assert.equal((await call(env, '/api/v1/snippets/1/rate', { user: 'other', method: 'POST', body: { rating: 5 } })).status, 403);
  assert.equal((await call(env, '/api/v1/snippets/1', { user: 'other', method: 'PUT', body: { title: 'Taken over' } })).status, 403);
});

test('project privacy applies to direct R2 file routes after visibility changes', async () => {
  const env = await environment();
  env.DB.raw.exec("INSERT INTO projects (id,user_id,title,visibility,file_key) VALUES (1,'yanis4life','Archive','public','projects/test.zip')");
  env.DB.raw.exec("INSERT INTO files (key,user_id,kind,mime_type,size,public) VALUES ('projects/test.zip','yanis4life','project','application/zip',3,1)");
  await env.STORAGE.put('projects/test.zip', new Uint8Array([1, 2, 3]));
  assert.equal((await call(env, '/files/projects/test.zip')).status, 200);
  assert.equal((await call(env, '/api/v1/projects/1', { user: 'yanis4life', method: 'PUT', body: { visibility: 'private' } })).status, 200);
  assert.equal((await call(env, '/files/projects/test.zip')).status, 403);
  assert.equal((await call(env, '/files/projects/test.zip', { user: 'other' })).status, 403);
  const owned = await call(env, '/files/projects/test.zip', { user: 'yanis4life' });
  assert.equal(owned.status, 200);
  assert.equal(owned.headers.get('Cache-Control'), 'private, no-store');
  assert.match(owned.headers.get('Content-Disposition'), /attachment/);
});

test('project upload MIME and repository links are constrained', async () => {
  const env = await environment();
  const response = await call(env, '/api/v1/projects', { user: 'yanis4life', method: 'POST', body: { title: 'Project', repo_url: 'javascript:alert(1)' } });
  assert.equal(response.status, 400);
  env.DB.raw.exec("INSERT INTO projects (id,user_id,title) VALUES (1,'yanis4life','Project')");
  assert.equal((await call(env, '/api/v1/projects/1/upload', { user: 'yanis4life', method: 'POST', raw: '<script>alert(1)</script>', headers: { 'Content-Type': 'application/javascript', 'Content-Length': '25' } })).status, 400);
});

test('hints use POST, enforce CSRF and respect lesson locks', async () => {
  const env = await environment();
  lesson(env, 1); lesson(env, 2);
  assert.equal((await call(env, '/api/v1/challenges/1/hint', { user: 'yanis4life' })).status, 404);
  assert.equal((await call(env, '/api/v1/challenges/2/hint', { user: 'yanis4life', method: 'POST' })).status, 403);
});

test('concurrent successful submissions award XP exactly once', async () => {
  const env = await environment();
  lesson(env);
  const responses = await Promise.all(Array.from({ length: 6 }, () => call(env, '/api/v1/challenges/1/submit', { user: 'yanis4life', method: 'POST', body: { answer: '0' } })));
  for (const response of responses) assert.equal(response.status, 200);
  const bodies = await Promise.all(responses.map(r => r.json()));
  assert.equal(bodies.reduce((n, r) => n + r.data.xp_awarded, 0), 30);
  assert.equal(env.DB.raw.prepare("SELECT xp FROM users WHERE id = 'yanis4life'").get().xp, 30);
});

test('empty and coerced multiple-choice answers cannot pass', () => {
  const challenge = { type: 'mcq', solution_json: '{"answer":0}' };
  for (const answer of ['', ' ', null, false, [], '0x0']) assert.equal(grade(challenge, { answer }).passed, false);
  assert.equal(grade(challenge, { answer: '0' }).passed, true);
});

test('native rate limits reject excess requests and do not fail open', async () => {
  const env = await environment();
  env.AUTH_RATE_LIMITER = { async limit() { return { success: false }; } };
  assert.equal((await call(env, '/api/v1/auth/login', { method: 'POST', body: {} })).status, 429);
  env.AUTH_RATE_LIMITER = { async limit() { throw new Error('Unavailable'); } };
  assert.equal((await call(env, '/api/v1/auth/login', { method: 'POST', body: {} })).status, 500);
});

test('concurrent hints preserve learning XP', async () => {
  const env = await environment();
  lesson(env);
  env.DB.raw.exec("UPDATE users SET xp = 100 WHERE id = 'yanis4life'");
  const responses = await Promise.all(Array.from({ length: 5 }, () => call(env, '/api/v1/challenges/1/hint', { user: 'yanis4life', method: 'POST' })));
  const results = await Promise.all(responses.map(response => response.json()));
  assert.equal(results.reduce((total, response) => total + response.data.xp_spent, 0), 0);
  assert.equal(env.DB.raw.prepare("SELECT xp FROM users WHERE id = 'yanis4life'").get().xp, 100);
});

test('duels use stored solutions and reject duplicate round writes', async () => {
  const env = await environment();
  lesson(env);
  const created = await call(env, '/api/v1/duels', { user: 'yanis4life', method: 'POST', body: { language: 'javascript' } });
  const id = (await created.json()).data.duel_id;
  const rounds = JSON.parse(env.DB.raw.prepare('SELECT rounds_json FROM duels WHERE id = ?').get(id).rounds_json);
  assert.equal(rounds[0].answer, '0');
  const replies = await Promise.all([1, 2].map(() => call(env, `/api/v1/duels/${id}/answer`, { user: 'yanis4life', method: 'POST', body: { answer: '0' } })));
  assert.deepEqual(replies.map(response => response.status).sort(), [200, 409]);
  assert.equal((await call(env, `/api/v1/duels/${id}`, { user: 'other' })).status, 404);
});

test('contest scores sum actual challenge rewards', async () => {
  const env = await environment();
  lesson(env, 1); lesson(env, 2);
  env.DB.raw.exec("UPDATE challenges SET xp_reward = 50 WHERE id = 2");
  env.DB.raw.exec("INSERT INTO contests(id, title, week_label, starts_at, ends_at, challenge_ids_json, status) VALUES (1,'Test contest','test-week','2020-01-01','2099-01-01','[1,2]','open')");
  await call(env, '/api/v1/contests/current/join', { user: 'yanis4life', method: 'POST' });
  for (const challenge_id of [1, 2]) {
    const response = await call(env, '/api/v1/contests/current/submit', { user: 'yanis4life', method: 'POST', body: { challenge_id, answer: '0' } });
    assert.equal(response.status, 200);
  }
  assert.equal(env.DB.raw.prepare('SELECT score FROM contest_participants').get().score, 350);
});

test('attachments are readable by their recipient and remain private to others', async () => {
  const env = await environment();
  env.DB.raw.exec("INSERT INTO files(key,user_id,kind,mime_type,size) VALUES ('attachments/note.txt','yanis4life','attachment','text/plain',3)");
  env.DB.raw.exec("INSERT INTO messages(sender_id,recipient_id,body,attachment_key) VALUES ('yanis4life','other','Note','attachments/note.txt')");
  await env.STORAGE.put('attachments/note.txt', new Uint8Array([65, 66, 67]));
  assert.equal((await call(env, '/files/attachments/note.txt')).status, 403);
  const recipient = await call(env, '/files/attachments/note.txt', { user: 'other' });
  assert.equal(recipient.status, 200);
  assert.equal(recipient.headers.get('Cache-Control'), 'private, no-store');
});

test('duels reject empty numeric answers and finalize expired sessions', async () => {
  const env = await environment();
  lesson(env);
  const created = await call(env, '/api/v1/duels', { user: 'yanis4life', method: 'POST', body: { language: 'javascript' } });
  const id = (await created.json()).data.duel_id;
  const response = await call(env, `/api/v1/duels/${id}/answer`, { user: 'yanis4life', method: 'POST', body: { answer: '' } });
  assert.equal(response.status, 400);
  const second = await call(env, '/api/v1/duels', { user: 'yanis4life', method: 'POST', body: { language: 'javascript' } });
  const expiredId = (await second.json()).data.duel_id;
  env.DB.raw.prepare("UPDATE duels SET started_at = '2020-01-01' WHERE id = ?").run(expiredId);
  const expired = await call(env, `/api/v1/duels/${expiredId}`, { user: 'yanis4life' });
  const result = (await expired.json()).data;
  assert.equal(result.status, 'finished');
  assert.equal(result.xp_awarded, 0);
  assert.equal(env.DB.raw.prepare('SELECT status FROM duels WHERE id = ?').get(expiredId).status, 'finished');
});

test('contest ordering challenges accept an ordered list without exposing solutions', async () => {
  const env = await environment();
  lesson(env);
  env.DB.raw.exec(`UPDATE challenges SET type='order', solution_json='{"order":[1,0]}', payload_json='{"items":["second","first"]}' WHERE id=1`);
  env.DB.raw.exec("INSERT INTO contests(id,title,week_label,starts_at,ends_at,challenge_ids_json,status) VALUES (1,'Ordering','order-test','2020-01-01','2099-01-01','[1]','open')");
  await call(env, '/api/v1/contests/current/join', { user: 'yanis4life', method: 'POST' });
  const current = await call(env, '/api/v1/contests/current', { user: 'yanis4life' });
  assert.equal((await current.json()).data.challenges[0].solution, undefined);
  const result = await call(env, '/api/v1/contests/current/submit', { user: 'yanis4life', method: 'POST', body: { challenge_id: 1, answer: '1,0' } });
  assert.equal((await result.json()).data.passed, true);
});

test('concurrent rating changes preserve one rating per user and accurate aggregates', async () => {
  const env = await environment();
  env.DB.raw.exec("INSERT INTO snippets(id,user_id,title,language,content,is_public) VALUES (1,'yanis4life','Example','javascript','code',1)");
  const responses = await Promise.all([1, 5, 3, 4].map(rating => call(env, '/api/v1/snippets/1/rate', { user: 'other', method: 'POST', body: { rating } })));
  responses.forEach(response => assert.equal(response.status, 200));
  const actual = env.DB.raw.prepare('SELECT rating FROM snippet_ratings WHERE snippet_id=1').get();
  const aggregate = env.DB.raw.prepare('SELECT rating_sum,rating_count FROM snippets WHERE id=1').get();
  assert.equal(aggregate.rating_count, 1);
  assert.equal(aggregate.rating_sum, actual.rating);
});

test('the reserved owner username cannot be claimed through registration', async () => {
  const env = await environment();
  assert.equal((await call(env, '/api/v1/auth/register', { method: 'POST', body: { username: 'Yanis4Life', email: 'claim@example.test', password: 'Test-password-123' } })).status, 409);
  assert.equal(env.DB.raw.prepare("SELECT COUNT(*) AS n FROM users WHERE email = 'claim@example.test'").get().n, 0);
});
