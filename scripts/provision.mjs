import { readFileSync, writeFileSync } from 'node:fs';
import { randomBytes } from 'node:crypto';
import { spawnSync } from 'node:child_process';

const account = process.env.CLOUDFLARE_ACCOUNT_ID;
const token = process.env.CLOUDFLARE_API_TOKEN;
if (!account || !token) throw new Error('Cloudflare deployment credentials are not configured');
const root = `https://api.cloudflare.com/client/v4/accounts/${account}`;
async function request(path, method = 'GET', body, allowMissing = false) {
  const response = await fetch(root + path, {
    method,
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: body === undefined ? undefined : JSON.stringify(body)
  });
  if (response.status === 404 && allowMissing) return null;
  const data = await response.json();
  if (!response.ok || !data.success) throw new Error(`Cloudflare ${method} ${path} failed (${response.status}; codes ${(data.errors || []).map(error => error.code).join(',')})`);
  return data.result;
}

const databases = await request('/d1/database?per_page=100');
let database = databases.find(item => item.name === 'code-edu-worker');
if (!database) database = await request('/d1/database', 'POST', { name: 'code-edu-worker' });
const namespaces = await request('/storage/kv/namespaces?per_page=100');
let cache = namespaces.find(item => item.title === 'code-edu-worker-cache');
if (!cache) cache = await request('/storage/kv/namespaces', 'POST', { title: 'code-edu-worker-cache' });
const buckets = await request('/r2/buckets');
if (!buckets.buckets.some(item => item.name === 'code-edu-worker-files')) await request('/r2/buckets', 'POST', { name: 'code-edu-worker-files' });
const queues = await request('/queues?per_page=100');
for (const name of ['code-edu-worker-jobs', 'code-edu-worker-jobs-dlq']) {
  if (!queues.some(item => item.queue_name === name)) await request('/queues', 'POST', { queue_name: name });
}
let config = readFileSync('wrangler.toml', 'utf8');
config = config.replace(/database_id = "[^"]+"/, `database_id = "${database.uuid}"`);
config = config.replace(/(\[\[kv_namespaces\]\][\s\S]*?\nid = )"[^"]+"/, `$1"${cache.id}"`);
writeFileSync('wrangler.toml', config);
const secrets = await request('/workers/scripts/code-edu/secrets', 'GET', undefined, true);
if (!secrets?.some(item => item.name === 'JWT_SECRET')) {
  const result = spawnSync('npx', ['wrangler', 'secret', 'put', 'JWT_SECRET'], { input: randomBytes(48).toString('base64url') + '\n', encoding: 'utf8', stdio: ['pipe', 'inherit', 'inherit'] });
  if (result.status !== 0) throw new Error('Could not configure the Worker signing secret');
}
console.log('Dedicated Worker database, file bucket, cache and queues are ready.');
