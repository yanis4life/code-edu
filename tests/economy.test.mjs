import test from 'node:test';
import assert from 'node:assert/strict';
import { environment, call, lesson } from './helpers.mjs';
import { pythonChat } from '../src/services/ai.js';
import { requireAdmin } from '../src/middleware/auth.js';

function fund(env, coins = 100) {
  env.DB.raw.prepare('INSERT INTO wallets (user_id, coins) VALUES (?, ?)').run('yanis4life', coins);
}
function stream(answer = 'Use console.log(42);') {
  return new Response('data: ' + JSON.stringify({ message: { author: { role: 'assistant' }, content: { parts: [answer] } } }) + '\n\ndata: [DONE]\n\n');
}
function provider(env) {
  env.AI_FETCH = async url => url.endsWith('/prepare') ? Response.json({ conduit_token: 'test-token' }) : stream();
}
const send = (env, id = crypto.randomUUID(), message = 'Explain printing') => call(env, '/api/v1/ai', { method: 'POST', user: 'yanis4life', body: { id, message } });

test('level completion grants XP and 20 coins once under concurrent submissions', async () => {
  const env = await environment();
  lesson(env);
  const responses = await Promise.all(Array.from({ length: 6 }, () => call(env, '/api/v1/challenges/1/submit', { method: 'POST', user: 'yanis4life', body: { answer: '0' } })));
  const bodies = await Promise.all(responses.map(r => r.json()));
  assert.equal(bodies.reduce((sum, r) => sum + r.data.coins_awarded, 0), 20);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 20);
  assert.equal(env.DB.raw.prepare("SELECT xp FROM users WHERE id = 'yanis4life'").get().xp, 30);
});

test('shop prices are server controlled, concurrent purchases debit once and XP never changes', async () => {
  const env = await environment();
  fund(env);
  const responses = await Promise.all(Array.from({ length: 6 }, () => call(env, '/api/v1/shop/purchase', { method: 'POST', user: 'yanis4life', body: { item_id: 'accent-amber', price: -99999 } })));
  assert.ok(responses.every(r => r.status === 200));
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 60);
  assert.equal(env.DB.raw.prepare("SELECT xp FROM users WHERE id = 'yanis4life'").get().xp, 0);
  assert.equal((await call(env, '/api/v1/shop/equip', { method: 'POST', user: 'other', body: { item_id: 'accent-amber' } })).status, 403);
  assert.equal((await call(env, '/api/v1/shop/equip', { method: 'POST', user: 'yanis4life', body: { item_id: 'accent-amber' } })).status, 200);
  assert.equal((await (await call(env, '/api/v1/auth/me', { user: 'yanis4life' })).json()).data.user.accent, 'amber');
});

test('competing purchases cannot overdraw a wallet', async () => {
  const env = await environment();
  fund(env, 60);
  const responses = await Promise.all(['accent-amber', 'accent-cyan'].map(item_id => call(env, '/api/v1/shop/purchase', { method: 'POST', user: 'yanis4life', body: { item_id } })));
  assert.deepEqual(responses.map(r => r.status).sort(), [200, 409]);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 20);
  assert.equal(env.DB.raw.prepare('SELECT COUNT(*) AS n FROM purchases').get().n, 1);
});

test('AI route charges 10 coins, persists the answer and safely replays the same ID', async () => {
  const env = await environment();
  fund(env); provider(env);
  const id = crypto.randomUUID();
  const first = await send(env, id);
  assert.equal(first.status, 200);
  const data = (await first.json()).data;
  assert.equal(data.coins, 90);
  assert.equal(data.response, 'Use console.log(42);');
  assert.equal((await send(env, id)).status, 200);
  assert.equal((await send(env, id, 'Different content')).status, 409);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 90);
  assert.equal(env.DB.raw.prepare("SELECT xp FROM users WHERE id = 'yanis4life'").get().xp, 0);
  assert.equal((await (await call(env, '/api/v1/ai', { user: 'other' })).json()).data.messages.length, 0);
});

test('AI charges only one concurrent request and never runs without sufficient coins', async () => {
  const env = await environment();
  fund(env, 10);
  let release;
  env.AI_FETCH = async url => {
    if (url.endsWith('/prepare')) return Response.json({});
    await new Promise(resolve => { release = resolve; });
    return stream();
  };
  const first = send(env);
  while (!release) await new Promise(resolve => setTimeout(resolve, 1));
  const second = await send(env);
  assert.equal(second.status, 409);
  release();
  assert.equal((await first).status, 200);
  assert.equal((await send(env)).status, 409);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 0);
});

test('AI upstream failure refunds once and can recover using Workers AI', async () => {
  const env = await environment();
  fund(env, 20);
  env.AI_FETCH = async () => new Response('Unavailable', { status: 503 });
  const id = crypto.randomUUID();
  assert.equal((await send(env, id)).status, 503);
  assert.equal((await send(env, id)).status, 409);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 20);
  env.AI = { async run(model, body) { assert.ok(body.messages.some(m => m.role === 'system')); return { response: 'A variable stores a value.' }; } };
  assert.equal((await send(env)).status, 200);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 10);
});

test('abandoned AI messages are refunded without leaking another users history', async () => {
  const env = await environment();
  fund(env, 10);
  env.DB.raw.prepare("INSERT INTO ai_messages (user_id, id, prompt, created_at) VALUES ('yanis4life', 'abandoned-request-123', 'private question', '2020-01-01')").run();
  await call(env, '/api/v1/ai', { user: 'other' });
  assert.equal(env.DB.raw.prepare('SELECT status FROM ai_messages').get().status, 'pending');
  await call(env, '/api/v1/ai', { user: 'yanis4life' });
  await call(env, '/api/v1/ai', { user: 'yanis4life' });
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 10);
});

test('AI and shop endpoints require authentication and CSRF; malformed prompts cost nothing', async () => {
  const env = await environment();
  fund(env);
  for (const path of ['/api/v1/ai', '/api/v1/shop']) assert.equal((await call(env, path)).status, 401);
  assert.equal((await call(env, '/api/v1/ai', { method: 'POST', user: 'yanis4life', body: {}, headers: { 'X-CSRF-Token': '' } })).status, 403);
  for (const message of ['', 123, 'x'.repeat(6001)]) assert.equal((await send(env, crypto.randomUUID(), message)).status, 400);
  assert.equal(env.DB.raw.prepare("SELECT coins FROM wallets WHERE user_id = 'yanis4life'").get().coins, 100);
});

test('Python protocol translation handles split SSE chunks and ignores user events', async () => {
  const encoder = new TextEncoder();
  const event = 'data: ' + JSON.stringify({ message: { author: { role: 'assistant' }, content: { parts: ['A useful answer'] } } }) + '\n\n';
  const response = await pythonChat(async (url, options) => {
    const body = JSON.parse(options.body);
    assert.equal(body.model, 'gpt-5.6-sol');
    if (url.endsWith('/prepare')) return Response.json({ conduit_token: 'test-token' });
    assert.equal(options.headers['Conduit-Token'], 'test-token');
    return new Response(new ReadableStream({ start(controller) { for (const part of [event.slice(0, 9), event.slice(9, 40), event.slice(40)]) controller.enqueue(encoder.encode(part)); controller.close(); } }));
  }, 'Help');
  assert.equal(response, 'A useful answer');
});

test('rank fields are public, owner passes administration and profile updates cannot grant ranks', async () => {
  const env = await environment();
  env.DB.raw.exec("UPDATE users SET role = 'owner' WHERE id = 'yanis4life'");
  const profile = (await (await call(env, '/api/v1/users/admin')).json()).data.profile;
  assert.equal(profile.role, 'admin');
  const board = (await (await call(env, '/api/v1/leaderboard')).json()).data.entries;
  assert.equal(board.find(u => u.username === 'yanis4life').role, 'owner');
  const c = { user: { id: 'yanis4life', role: 'owner' } };
  await requireAdmin()(c);
  await assert.rejects(requireAdmin()({ user: { role: 'user' } }), /Admin access required/);
  await call(env, '/api/v1/users/me', { method: 'PUT', user: 'other', body: { role: 'owner' } });
  assert.equal(env.DB.raw.prepare("SELECT role FROM users WHERE id = 'other'").get().role, 'user');
});

test('shop offers 27 complete resources and three functional study tools', async () => {
  const env = await environment();
  fund(env, 5000);
  const { items } = (await (await call(env, '/api/v1/shop', { user: 'yanis4life' })).json()).data;
  assert.equal(items.length, 33);
  assert.equal(items.filter(i => i.category === 'tools').length, 3);
  assert.equal(items.filter(i => i.category === 'reference').length, 9);
  assert.equal(items.filter(i => i.category === 'debugging').length, 9);
  assert.equal(items.filter(i => i.category === 'projects').length, 9);
  for (const item of items.filter(i => i.language)) {
    const path = '/api/v1/shop/resources/' + item.id;
    assert.equal((await call(env, path, { user: 'yanis4life' })).status, 403);
    assert.equal((await call(env, '/api/v1/shop/purchase', { method: 'POST', user: 'yanis4life', body: { item_id: item.id } })).status, 200);
    const resource = await call(env, path, { user: 'yanis4life' });
    assert.equal(resource.status, 200);
    assert.match(resource.headers.get('Content-Disposition'), /attachment/);
    assert.equal(resource.headers.get('Cache-Control'), 'private, no-store');
    const text = await resource.text();
    assert.ok(text.length > 1200, item.id);
    assert.ok(text.startsWith('# '));
    if (item.category === 'projects') assert.equal((text.match(/### Complete reference/g) || []).length, 10);
    assert.equal((await call(env, path, { user: 'other' })).status, 403);
  }
});

test('private notebook enforces purchases, validates notes and isolates user data', async () => {
  const env = await environment();
  fund(env);
  assert.equal((await call(env, '/api/v1/tools/notebook', { user: 'yanis4life' })).status, 403);
  await call(env, '/api/v1/shop/purchase', { method: 'POST', user: 'yanis4life', body: { item_id: 'tool-notebook' } });
  const id = crypto.randomUUID();
  const body = { id, title: 'Closures', language: 'javascript', content: 'const counter = () => 1;' };
  assert.equal((await call(env, '/api/v1/tools/notebook', { method: 'POST', user: 'yanis4life', body })).status, 200);
  await call(env, '/api/v1/tools/notebook', { method: 'POST', user: 'yanis4life', body: { ...body, content: 'const counter = () => 2;' } });
  let notes = (await (await call(env, '/api/v1/tools/notebook', { user: 'yanis4life' })).json()).data.notes;
  assert.equal(notes.length, 1);
  assert.equal(notes[0].content, 'const counter = () => 2;');
  env.DB.raw.prepare("INSERT INTO wallets (user_id, coins) VALUES ('other', 100)").run();
  await call(env, '/api/v1/shop/purchase', { method: 'POST', user: 'other', body: { item_id: 'tool-notebook' } });
  assert.equal((await (await call(env, '/api/v1/tools/notebook', { user: 'other' })).json()).data.notes.length, 0);
  await call(env, '/api/v1/tools/notebook/' + id, { method: 'DELETE', user: 'other' });
  assert.equal(env.DB.raw.prepare('SELECT COUNT(*) AS n FROM study_notes').get().n, 1);
  const invalid = await call(env, '/api/v1/tools/notebook', { method: 'POST', user: 'yanis4life', body: { ...body, content: 'x'.repeat(12001) } });
  assert.equal(invalid.status, 400);
  await call(env, '/api/v1/tools/notebook/' + id, { method: 'DELETE', user: 'yanis4life' });
  assert.equal(env.DB.raw.prepare('SELECT COUNT(*) AS n FROM study_notes').get().n, 0);
});

test('flashcards unlock 90 concrete questions with explanations across nine languages', async () => {
  const env = await environment(); fund(env);
  assert.equal((await call(env, '/api/v1/tools/flashcards', { user: 'yanis4life' })).status, 403);
  await call(env, '/api/v1/shop/purchase', { method: 'POST', user: 'yanis4life', body: { item_id: 'tool-flashcards' } });
  const cards = (await (await call(env, '/api/v1/tools/flashcards', { user: 'yanis4life' })).json()).data.cards;
  assert.equal(cards.length, 90);
  assert.equal(new Set(cards.map(c => c.language)).size, 9);
  assert.ok(cards.every(card => card.question && card.answer && card.explanation.length > 40 && card.code.length > 10));
});

test('owner assignment binds to the account present at initial migration and never follows a later signup', async () => {
  const env = await environment();
  env.DB.raw.exec('DELETE FROM owner_setup');
  env.DB.raw.prepare("UPDATE users SET role = 'user' WHERE id = 'yanis4life'").run();
  const migration = await import('node:fs').then(fs => fs.readFileSync(new URL('../schema/economy.sql', import.meta.url), 'utf8'));
  env.DB.raw.exec(migration);
  assert.equal(env.DB.raw.prepare("SELECT role FROM users WHERE id = 'yanis4life'").get().role, 'owner');
  env.DB.raw.prepare("UPDATE users SET role = 'user' WHERE id = 'yanis4life'").run();
  env.DB.raw.exec(migration);
  assert.equal(env.DB.raw.prepare("SELECT role FROM users WHERE id = 'yanis4life'").get().role, 'owner');
  assert.equal(env.DB.raw.prepare('SELECT COUNT(*) AS n FROM owner_assignments').get().n, 1);
});
