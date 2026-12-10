import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, userName } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/ai');
  const root = qs('#page-root');
  const balance = el('span', { class: 'xp-pill', id: 'ai-balance' });
  root.append(el('div', { class: 'page-head' }, el('div', {}, el('p', { class: 'eyebrow', text: 'YOUR CODING COMPANION' }), el('h1', { class: 'page-title', text: 'Work through it together.' }), el('p', { class: 'page-sub', text: 'Ask about your code, unpack a concept, or plan your next project. Each reply costs 10 coins.' })), balance));
  const log = el('div', { class: 'tutor-log', id: 'ai-log', role: 'log', 'aria-label': 'Conversation' });
  const empty = el('div', { class: 'tutor-empty' }, el('span', { class: 'mono', text: '01 / START WITH A QUESTION' }), el('h2', { text: 'What are you working on?' }), el('p', { class: 'muted', text: 'Paste the code that has you stuck, or start with something you want to learn.' }));
  log.append(empty);
  const field = el('textarea', { id: 'ai-message', rows: 4, maxlength: 6000, required: true, placeholder: 'Why does my loop run one extra time?', 'aria-label': 'Your question' });
  const submit = el('button', { class: 'btn btn-primary', type: 'submit', text: 'Send · 10 coins' });
  const status = el('p', { id: 'ai-status', role: 'status', class: 'small muted' });
  const form = el('form', { class: 'tutor-composer' }, el('label', { for: 'ai-message', class: 'field-label', text: 'Your question' }), field, el('div', { class: 'flex justify-between items-center gap-2' }, el('a', { href: '/languages', class: 'small', text: 'Earn coins by completing levels' }), submit), status);
  root.append(el('section', { class: 'tutor-workspace' }, log, form));
  function update(coins) {
    balance.textContent = coins + ' coins available';
    qs('#coin-balance').textContent = coins + ' coins';
    App.user.coins = coins;
  }
  function turn(label, text, kind) {
    const content = el('div', { class: 'tutor-text' });
    const pieces = text.split('```');
    pieces.forEach((piece, i) => {
      if (i % 2) {
        const code = piece.replace(/^[a-zA-Z0-9+#.-]*\n/, '');
        content.append(el('pre', { class: 'code-sample' }, el('code', { text: code })));
      } else if (piece) content.append(el('p', { text: piece }));
    });
    log.append(el('article', { class: 'tutor-turn ' + kind }, el('div', { class: 'tutor-speaker small mono' }, label), content));
  }
  try {
    const data = await api.get('/ai');
    update(data.coins);
    const complete = data.messages.filter(m => m.status === 'complete');
    if (complete.length) empty.remove();
    complete.forEach(m => { turn(userName(App.user), m.prompt, 'tutor-user'); turn('CodeEdu', m.response, 'tutor-assistant'); });
    if (data.messages.some(m => m.status === 'pending')) status.textContent = 'A previous message is still processing. Refresh shortly to see the reply.';
  } catch (error) { status.textContent = error.message; }
  let pending = null;
  form.addEventListener('submit', async event => {
    event.preventDefault();
    const message = field.value.trim();
    if (!message || submit.disabled) return;
    if (!pending || pending.message !== message) pending = { id: crypto.randomUUID(), message };
    submit.disabled = true;
    field.disabled = true;
    status.textContent = 'Thinking through your question...';
    try {
      const data = await api.post('/ai', pending);
      empty.remove();
      turn(userName(App.user), message, 'tutor-user');
      turn('CodeEdu', data.response, 'tutor-assistant');
      update(data.coins);
      pending = null;
      field.value = '';
      status.textContent = 'Reply received. 10 coins spent.';
      log.lastChild.scrollIntoView({ block: 'nearest' });
    } catch (error) {
      status.textContent = error.message;
      if (error.code === 'ai_unavailable') pending = null;
      const data = await api.get('/ai').catch(() => null);
      if (data) {
        update(data.coins);
        if (data.messages.some(m => m.id === pending?.id && m.status === 'failed')) pending = null;
      }
    } finally { submit.disabled = false; field.disabled = false; field.focus(); }
  });
}

init().catch(() => {});
