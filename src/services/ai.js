const INSTRUCTION = 'You are CodeEdu, a patient coding tutor. Teach from first principles, explain mistakes, and give accurate runnable examples. Use plain text and fenced code blocks. Never claim to have run code. Do not use emojis.';

export async function pythonChat(fetcher, message, history = []) {
  const headers = { 'User-Agent': 'ChatGPT/1.2027.000 (Android 15)', Accept: 'application/json', 'Content-Type': 'application/json', 'oai-client-type': 'android', 'oai-device-id': crypto.randomUUID(), 'x-oai-convo-session-id': crypto.randomUUID() };
  const signal = AbortSignal.timeout(25000);
  try {
    const prepare = await fetcher('https://android.chat.openai.com/backend-api/f/conversation/prepare', { method: 'POST', headers, signal, body: JSON.stringify({ action: 'next', model: 'gpt-5.6-sol' }) });
    if (prepare.ok) {
      const token = (await prepare.json()).conduit_token;
      if (token) headers['Conduit-Token'] = token;
    }
  } catch {}
  const messages = [{ role: 'user', content: INSTRUCTION }, ...history, { role: 'user', content: message }];
  const result = await fetcher('https://android.chat.openai.com/backend-api/f/conversation', { method: 'POST', headers, signal, body: JSON.stringify({ action: 'next', model: 'gpt-5.6-sol', parent_message_id: crypto.randomUUID(), stream: true, messages: messages.map(m => ({ id: crypto.randomUUID(), author: { role: m.role }, content: { content_type: 'text', parts: [m.content] } })) }) });
  if (!result.ok || !result.body) throw new Error('ai_upstream');
  const reader = result.body.getReader();
  const decoder = new TextDecoder();
  let buffer = '', answer = '', size = 0;
  try {
    while (true) {
      const { value, done } = await reader.read();
      if (done) break;
      size += value.byteLength;
      if (size > 1048576) throw new Error('ai_response_limit');
      buffer += decoder.decode(value, { stream: true });
      const lines = buffer.split('\n');
      buffer = lines.pop();
      for (const line of lines) {
        if (!line.startsWith('data: ')) continue;
        const payload = line.slice(6).trim();
        if (payload === '[DONE]') continue;
        try {
          const data = JSON.parse(payload);
          if (data.message?.author?.role === 'assistant') {
            const text = data.message.content?.parts?.filter(p => typeof p === 'string').join('\n');
            if (text) answer = text;
          }
        } catch {}
      }
    }
  } finally { await reader.cancel().catch(() => {}); reader.releaseLock(); }
  if (!answer.trim()) throw new Error('ai_empty_response');
  return answer.slice(0, 24000);
}

export async function tutorReply(env, message, history) {
  try { return await pythonChat(env.AI_FETCH || fetch, message, history); } catch {
    if (!env.AI) throw new Error('ai_unavailable');
    const result = await env.AI.run('@cf/meta/llama-3.1-8b-instruct', { messages: [{ role: 'system', content: INSTRUCTION }, ...history, { role: 'user', content: message }], max_tokens: 1800 });
    if (typeof result.response !== 'string' || !result.response.trim()) throw new Error('ai_empty_response');
    return result.response.slice(0, 24000);
  }
}
