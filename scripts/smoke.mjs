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
const homeHtml = await home.text();
assert.ok(homeHtml.includes('400 lessons'));
assert.ok(homeHtml.includes('/images/codeedu-mark.svg'));
for (const [path, marker] of [['/ai', 'data-page="ai"'], ['/shop', 'data-page="shop"'], ['/tools', 'data-page="tools"']]) {
  const page = await fetch(base + path);
  assert.equal(page.status, 200, path);
  assert.ok((await page.text()).includes(marker), path);
}
const logo = await fetch(base + '/images/codeedu-mark.svg');
assert.equal(logo.status, 200);
assert.ok((await logo.text()).includes('<svg'));
for (const language of ['javascript', 'python', 'html', 'css', 'sql', 'php', 'java', 'kotlin', 'xml']) {
  const response = await fetch(base + `/api/v1/languages/${language}/levels`);
  assert.equal(response.status, 200);
  const body = await response.json();
  assert.equal(body.data.levels.length, 400, language);
  assert.equal(body.data.levels[0].unlocked, true, language);
}
for (const path of ['/api/v1/dashboard', '/api/v1/ai', '/api/v1/shop', '/api/v1/tools']) {
  const privateRoute = await fetch(base + path);
  assert.equal(privateRoute.status, 401, path);
}
const rejectedOrigin = await fetch(base + '/api/v1/auth/login', { method: 'POST', headers: { Origin: 'https://attacker.example.test', 'Content-Type': 'application/json' }, body: '{}' });
assert.equal(rejectedOrigin.status, 403);
console.log(`Published Worker verified: ${base}`);

const domain = new URL(base).hostname.replace(/^code-edu\./, '');
if (domain.endsWith('.workers.dev')) {
  for (const service of ['pdf', 'analytics', 'code-analysis', 'image']) {
    const response = await fetch(`https://code-edu-${service}-worker.${domain}/`);
    assert.equal(response.status, 200, service);
    assert.equal((await response.json()).status, 'ok', service);
  }
  const image = new Uint8Array(40);
  image.set([137, 80, 78, 71, 13, 10, 26, 10]);
  image.set([73, 72, 68, 82], 12);
  image[19] = 100;
  image[23] = 80;
  const imageResponse = await fetch(`https://code-edu-image-worker.${domain}/`, { method: 'POST', body: image });
  assert.equal(imageResponse.status, 200);
  assert.equal((await imageResponse.json()).valid, true);
}
