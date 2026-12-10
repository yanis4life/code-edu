import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs } from '../ui.js';

const labels = { javascript: 'JavaScript', python: 'Python', html: 'HTML', css: 'CSS', sql: 'SQL', php: 'PHP', java: 'Java', kotlin: 'Kotlin', xml: 'XML', text: 'Plain text' };

function stored(key, fallback) {
  try { return JSON.parse(localStorage.getItem(key)) || fallback; } catch { return fallback; }
}

function exportNotes(notes) {
  const content = notes.map(note => '# ' + note.title + '\n\n```' + note.language + '\n' + note.content + '\n```\n').join('\n');
  const url = URL.createObjectURL(new Blob([content], { type: 'text/markdown' }));
  const a = el('a', { href: url, download: 'codedu-notebook.md' });
  document.body.append(a); a.click(); a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 5000);
}

async function notebook(host) {
  const data = await api.get('/tools/notebook');
  let notes = data.notes, current = crypto.randomUUID(), dirty = false;
  const list = el('div', { class: 'note-list', id: 'note-list', 'aria-label': 'Saved notes' });
  const title = el('input', { id: 'note-title', required: true, maxlength: 120, placeholder: 'What did you learn?' });
  const language = el('select', { id: 'note-language', 'aria-label': 'Note language' });
  Object.entries(labels).forEach(([value, name]) => language.append(el('option', { value, text: name })));
  const content = el('textarea', { id: 'note-content', rows: 16, maxlength: 12000, class: 'mono', placeholder: 'Keep code, explanations and questions here.', 'aria-label': 'Note content', spellcheck: 'false' });
  const status = el('p', { role: 'status', id: 'note-status', class: 'small muted' });
  const save = el('button', { class: 'btn btn-primary', type: 'submit', text: 'Save note' });
  const remove = el('button', { class: 'btn', type: 'button', text: 'Delete note', disabled: true });
  const form = el('form', { class: 'note-editor' }, el('label', { class: 'field-label', for: 'note-title', text: 'Note title' }), title, language, content, el('div', { class: 'flex gap-2', style: { flexWrap: 'wrap' } }, save, remove), status);
  host.append(el('div', { class: 'tool-heading' }, el('div', {}, el('h2', { text: 'Your private code notebook' }), el('p', { class: 'muted small', text: 'Up to 50 notes. Saved to your account. Export a copy whenever you need it.' })), el('div', { class: 'flex gap-2' }, el('button', { class: 'btn', text: 'New note', id: 'new-note', onclick: () => open(null) }), el('button', { class: 'btn', text: 'Export notes', onclick: () => exportNotes(notes) }))), el('div', { class: 'notebook-layout' }, list, form));
  function renderList() {
    list.replaceChildren();
    if (!notes.length) list.append(el('p', { class: 'muted small', text: 'Your first note starts here.' }));
    notes.forEach(note => list.append(el('button', { class: 'note-link', 'aria-pressed': String(note.id === current), text: note.title, onclick: () => open(note) })));
  }
  function open(note) {
    if (dirty && !confirm('Discard unsaved note changes?')) return;
    current = note?.id || crypto.randomUUID();
    title.value = note?.title || '';
    language.value = note?.language || 'javascript';
    content.value = note?.content || '';
    remove.disabled = !note;
    dirty = false; status.textContent = '';
    renderList();
  }
  form.addEventListener('input', () => { dirty = true; status.textContent = 'Unsaved changes'; });
  form.addEventListener('keydown', event => { if ((event.ctrlKey || event.metaKey) && event.key === 's') { event.preventDefault(); form.requestSubmit(); } });
  form.addEventListener('submit', async event => {
    event.preventDefault(); save.disabled = true;
    try {
      await api.post('/tools/notebook', { id: current, title: title.value, content: content.value, language: language.value });
      notes = (await api.get('/tools/notebook')).notes;
      dirty = false; remove.disabled = false; status.textContent = 'Saved to your account.'; renderList();
    } catch (error) { status.textContent = error.message; }
    finally { save.disabled = false; }
  });
  remove.addEventListener('click', async () => {
    if (!confirm('Delete this note?')) return;
    try {
      await api.del('/tools/notebook/' + current);
      notes = notes.filter(note => note.id !== current);
      dirty = false; open(null); status.textContent = 'Note deleted.';
    } catch (error) { status.textContent = error.message; }
  });
  window.addEventListener('beforeunload', event => { if (dirty) { event.preventDefault(); event.returnValue = ''; } });
  open(notes[0] || null);
}

async function flashcards(host) {
  const { cards } = await api.get('/tools/flashcards');
  const key = 'codedu-review-' + App.user.id;
  const progress = stored(key, {});
  const language = el('select', { id: 'review-language', 'aria-label': 'Review language' }, el('option', { value: '', text: 'All nine languages' }));
  Object.entries(labels).filter(([slug]) => slug !== 'text').forEach(([slug, label]) => language.append(el('option', { value: slug, text: label })));
  const question = el('h3', { id: 'review-question' });
  const answer = el('div', { id: 'review-answer', hidden: true });
  const count = el('p', { class: 'muted small', id: 'review-count' });
  const status = el('p', { class: 'muted small', role: 'status' });
  const grades = el('div', { class: 'flex gap-2', hidden: true, id: 'review-grades', style: { flexWrap: 'wrap' } });
  const reveal = el('button', { class: 'btn btn-primary', text: 'Reveal answer', id: 'review-reveal', onclick: () => { answer.hidden = false; grades.hidden = false; reveal.hidden = true; } });
  let current;
  for (const [label, delay] of [['Again · 1 minute', 60000], ['Good · tomorrow', 86400000], ['Known · 3 days', 259200000]]) grades.append(el('button', { class: 'btn', text: label, onclick: () => { progress[current.id] = Date.now() + delay; localStorage.setItem(key, JSON.stringify(progress)); status.textContent = 'Review saved on this device. ' + label; next(); } }));
  function next() {
    const pool = cards.filter(card => !language.value || card.language === language.value).sort((a, b) => (Number(progress[a.id]) || 0) - (Number(progress[b.id]) || 0));
    current = pool[0];
    const due = pool.filter(card => (Number(progress[card.id]) || 0) <= Date.now()).length;
    count.textContent = due + ' due now / ' + pool.length + ' cards' + (due ? '' : ' · Studying ahead');
    question.textContent = labels[current.language] + ': ' + current.question;
    answer.replaceChildren(el('strong', { text: current.answer }), el('p', { class: 'muted', text: current.explanation }), el('pre', { class: 'code-sample', text: current.code }));
    answer.hidden = true; grades.hidden = true; reveal.hidden = false;
  }
  language.addEventListener('change', next);
  host.append(el('div', { class: 'tool-heading' }, el('div', {}, el('h2', { text: 'Make the basics stick.' }), el('p', { class: 'muted small', text: 'Try an answer before revealing it. Rate your recall to schedule the next review on this device.' })), language), el('section', { class: 'review-card' }, count, question, answer, reveal, grades, status));
  next();
}

function timer(host) {
  const key = 'codedu-timer-' + App.user.id;
  const state = stored(key, { remaining: 1500000, end: null, sessions: 0, total: 0 });
  if (!Number.isFinite(state.remaining)) state.remaining = 1500000;
  let duration = Number(state.duration) || 1500000;
  const durationInput = el('input', { id: 'timer-minutes', type: 'number', min: 1, max: 120, value: String(Math.round(duration / 60000)), 'aria-label': 'Study interval in minutes' });
  const display = el('div', { class: 'timer-display mono', id: 'timer-display', role: 'timer', 'aria-label': 'Time remaining' });
  const summary = el('p', { class: 'muted', id: 'timer-summary' });
  const status = el('p', { class: 'muted small', id: 'timer-status', role: 'status' });
  const start = el('button', { class: 'btn btn-primary', id: 'timer-start' });
  const pause = el('button', { class: 'btn', text: 'Pause', id: 'timer-pause' });
  function save() { localStorage.setItem(key, JSON.stringify({ ...state, duration })); }
  function tick() {
    if (state.end) {
      state.remaining = Math.max(0, state.end - Date.now());
      if (state.remaining === 0) {
        state.end = null; state.sessions = (state.sessions || 0) + 1; state.total = (state.total || 0) + Math.round(duration / 60000);
        status.textContent = 'Session complete. Take a short break.'; save();
      }
    }
    const seconds = Math.ceil(Math.max(0, state.remaining) / 1000);
    display.textContent = String(Math.floor(seconds / 60)).padStart(2, '0') + ':' + String(seconds % 60).padStart(2, '0');
    summary.textContent = (state.sessions || 0) + ' completed sessions · ' + (state.total || 0) + ' focused minutes on this device';
    start.textContent = state.remaining > 0 && state.remaining < duration ? 'Resume session' : 'Start session';
    start.disabled = !!state.end; pause.disabled = !state.end; durationInput.disabled = !!state.end;
  }
  start.addEventListener('click', () => {
    const minutes = Number(durationInput.value);
    if (!Number.isInteger(minutes) || minutes < 1 || minutes > 120) { status.textContent = 'Choose a whole number from 1 to 120 minutes.'; return; }
    if (duration !== minutes * 60000 || state.remaining <= 0) state.remaining = minutes * 60000;
    duration = minutes * 60000; state.end = Date.now() + state.remaining; status.textContent = 'Focus session running.'; save(); tick();
  });
  pause.addEventListener('click', () => { state.remaining = Math.max(0, state.end - Date.now()); state.end = null; status.textContent = 'Paused. Resume when you are ready.'; save(); tick(); });
  const reset = el('button', { class: 'btn', text: 'Reset', id: 'timer-reset', onclick: () => { state.end = null; state.remaining = duration; status.textContent = 'Timer reset.'; save(); tick(); } });
  host.append(el('h2', { text: 'One interval. One thing to build.' }), el('p', { class: 'muted', text: 'Choose a task, set your interval and work until the timer finishes. Progress survives navigation on this device.' }), el('div', { class: 'focus-timer' }, el('label', { class: 'field-label', for: 'timer-minutes', text: 'Minutes per session' }), durationInput, display, el('div', { class: 'flex gap-2', style: { flexWrap: 'wrap' } }, start, pause, reset), summary, status));
  tick(); setInterval(tick, 1000);
}

async function init() {
  await requireLogin(); renderShell('/tools');
  const root = qs('#page-root');
  root.append(el('div', { class: 'page-head' }, el('div', {}, el('p', { class: 'eyebrow', text: 'YOUR STUDY WORKSPACE' }), el('h1', { class: 'page-title', text: 'Keep your learning close.' }), el('p', { class: 'page-sub', text: 'A notebook for what you discover, review for what you remember, and time for what comes next.' })), el('a', { class: 'btn', href: '/shop', text: 'Browse the shop' })));
  const data = await api.get('/tools');
  const active = new URLSearchParams(location.search).get('tool');
  const tabs = el('div', { class: 'shop-filters' });
  data.tools.forEach(tool => tabs.append(el('a', { class: 'btn btn-sm' + (active === tool.tool ? ' btn-primary' : ''), href: '/tools?tool=' + tool.tool, text: tool.name })));
  root.append(tabs);
  if (!active) {
    root.append(el('div', { class: 'shop-grid' }, ...data.tools.map(tool => el('article', { class: 'shop-item shop-item-body' }, el('h2', { text: tool.name }), el('p', { class: 'muted', text: tool.description }), el('a', { class: 'btn', href: tool.owned ? '/tools?tool=' + tool.tool : '/shop', text: tool.owned ? 'Open tool' : 'Unlock · ' + tool.price + ' coins' })))));
    return;
  }
  const tool = data.tools.find(tool => tool.tool === active);
  if (!tool?.owned) { root.append(el('p', { text: 'Unlock this study tool in the shop to start using it.' })); return; }
  const host = el('section', { class: 'study-tool', id: 'study-tool' }); root.append(host);
  try {
    if (active === 'notebook') await notebook(host);
    if (active === 'flashcards') await flashcards(host);
    if (active === 'timer') timer(host);
  } catch (error) { host.append(el('p', { role: 'alert', text: error.message })); }
}

init().catch(error => { qs('#page-root')?.append(el('p', { role: 'alert', text: error.message })); });
