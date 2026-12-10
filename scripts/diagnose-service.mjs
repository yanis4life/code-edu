const account = process.env.CLOUDFLARE_ACCOUNT_ID;
const token = process.env.CLOUDFLARE_API_TOKEN;
const endpoint = `https://api.cloudflare.com/client/v4/accounts/${account}/workers/scripts/code-edu-image-worker/tails`;
const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };
const response = await fetch(endpoint, { method: 'POST', headers, body: '{}' });
if (!response.ok) throw new Error(`Runtime diagnostics unavailable (${response.status})`);
const { result } = await response.json();
const socket = new WebSocket(result.url, 'trace-v1');
try {
  await Promise.race([new Promise((resolve, reject) => {
    socket.addEventListener('open', resolve, { once: true });
    socket.addEventListener('error', () => reject(new Error('Runtime diagnostic connection failed')), { once: true });
  }), new Promise((_, reject) => setTimeout(() => reject(new Error('Runtime connection timed out')), 15000))]);
  socket.send(JSON.stringify({ filters: [] }));
  socket.addEventListener('message', async event => {
    const raw = typeof event.data === 'string' ? event.data : await event.data.text();
    try {
      const item = JSON.parse(raw);
      for (const exception of item.exceptions || []) console.log(JSON.stringify({ name: exception.name, message: exception.message, stack: exception.stack }));
    } catch {}
  });
  await new Promise(resolve => setTimeout(resolve, 1000));
  const probe = await fetch('https://code-edu-image-worker.kakarott.workers.dev/', { method: 'POST', body: new Uint8Array(40) });
  console.log(`Image diagnostic response: ${probe.status}`);
  await new Promise(resolve => setTimeout(resolve, 5000));
} finally {
  socket.close();
  setTimeout(() => process.exit(0), 1000).unref();
  await fetch(endpoint + '/' + result.id, { method: 'DELETE', headers });
}
