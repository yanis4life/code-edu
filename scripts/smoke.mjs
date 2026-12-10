import assert from 'node:assert/strict';

const account = process.env.CLOUDFLARE_ACCOUNT_ID;
const token = process.env.CLOUDFLARE_API_TOKEN;
let base = process.env.WORKER_URL;
if (!base) {
  const response = await fetch(`https://api.cloudflare.com/client/v4/accounts/${account}/workers/subdomain`, { headers: { Authorization: `Bearer ${token}` } });
  if (!response.ok) throw new Error(`Worker domain lookup failed (${response.status})`);
  const json = await response.json();
  assert.ok(json.result?.subdomain, 'Worker subdomain unavailable');
  base = `https://code-edu.${json.result.subdomain}.workers.dev`;
}
let health;
for (let attempt = 0; attempt < 12; attempt++) {
  health = await fetch(base + '/api/v1/health');
  if (health.status === 200) break;
  if (attempt < 11) await new Promise(resolve => setTimeout(resolve, 5000));
}
assert.equal(health.status, 200);
assert.equal((await health.json()).status, 'ok');
assert.equal(health.headers.get('X-Content-Type-Options'), 'nosniff');
const home = await fetch(base);
assert.equal(home.status, 200);
assert.ok((await home.text()).includes('400 lessons'));
for (const language of ['javascript', 'python', 'html', 'css', 'sql', 'php', 'java', 'kotlin', 'xml']) {
  const response = await fetch(base + `/api/v1/languages/${language}/levels`);
  assert.equal(response.status, 200);
  const body = await response.json();
  assert.equal(body.data.levels.length, 400, language);
  assert.equal(body.data.levels[0].unlocked, true, language);
}
const privateRoute = await fetch(base + '/api/v1/dashboard');
assert.equal(privateRoute.status, 401);
const rejectedOrigin = await fetch(base + '/api/v1/auth/login', { method: 'POST', headers: { Origin: 'https://attacker.example.test', 'Content-Type': 'application/json' }, body: '{}' });
assert.equal(rejectedOrigin.status, 403);
console.log(`Published Worker verified: ${base}`);
