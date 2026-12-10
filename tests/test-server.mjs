import { createServer } from 'node:http';
import { readFileSync, existsSync } from 'node:fs';
import { resolve, extname } from 'node:path';
import worker from '../src/index.js';
import { environment, lesson } from './helpers.mjs';

const env = await environment();
env.DB.raw.exec(readFileSync(new URL('../schema/seed.sql', import.meta.url), 'utf8'));
env.AI_FETCH = async url => url.endsWith('/prepare') ? Response.json({ conduit_token: 'test-only-token' }) : new Response('data: ' + JSON.stringify({ message: { author: { role: 'assistant' }, content: { parts: ['console.log prints a value to the console.\n```javascript\nconsole.log(42);\n```'] } } }) + '\n\ndata: [DONE]\n\n');
env.DB.raw.prepare("INSERT INTO wallets (user_id, coins) VALUES ('yanis4life', 200)").run();
const publicRoot = resolve('public');
const types = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml' };
env.ASSETS = { async fetch(request) {
  let path = decodeURIComponent(new URL(request.url).pathname);
  if (path === '/') path = '/index.html';
  if (!extname(path)) path += '.html';
  const file = resolve(publicRoot, '.' + path);
  if (!file.startsWith(publicRoot + '/') || !existsSync(file)) return new Response('Not found', { status: 404 });
  return new Response(readFileSync(file), { headers: { 'Content-Type': types[extname(file)] || 'application/octet-stream' } });
} };
const port = Number(process.env.TEST_PORT || 8787);
createServer(async (incoming, outgoing) => {
  try {
    const chunks = [];
    for await (const chunk of incoming) chunks.push(chunk);
    const body = Buffer.concat(chunks);
    const request = new Request(`http://127.0.0.1:${port}${incoming.url}`, { method: incoming.method, headers: incoming.headers, body: body.length ? body : undefined });
    const response = await worker.fetch(request, env, { waitUntil() {} });
    outgoing.writeHead(response.status, Object.fromEntries(response.headers));
    outgoing.end(Buffer.from(await response.arrayBuffer()));
  } catch {
    outgoing.writeHead(500); outgoing.end('Test server failure');
  }
}).listen(port, '127.0.0.1', () => console.log(`Test server ready on ${port}`));
