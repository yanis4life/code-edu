import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, confirmDialog } from '../ui.js';
import { CodeEditor } from '../editor.js';
import { highlight } from '../highlight.js';
import { playCorrect, playWrong, playLevelUp } from '../audio.js';

const WEB_LANGS = new Set(['html', 'css', 'javascript']);

let state = {
  lessonId: null,
  lesson: null,
  challenge: null,
  editor: null,
  selectedOption: null,
  order: []
};

async function init() {
  await requireLogin();
  renderShell('/lesson');

  const root = qs('#page-root');
  const params = new URLSearchParams(location.search);

  if (params.get('lang')) {
    const levels = await loadFirstLessonId(params.get('lang'));
    if (levels) return;
  }
  state.lessonId = Number(params.get('id'));
  if (!state.lessonId) {
    root.append(el('p', { class: 'muted', text: 'No lesson selected. Pick a course from the sidebar.' }));
    return;
  }

  let data;
  try {
    data = await api.get(`/lessons/${state.lessonId}`);
  } catch (err) {
    if (err.code === 'forbidden') {
      root.append(
        el('div', { class: 'card', style: { textAlign: 'center', marginTop: '60px' } },
          el('h2', { text: 'Level locked' }),
          el('p', { class: 'muted' }, 'Pass the previous level to unlock this one.'),
          el('a', { class: 'btn btn-primary', href: '/languages', text: 'Back to courses' }))
      );
      return;
    }
    root.append(el('p', { class: 'muted', text: err.message }));
    return;
  }

  state.lesson = data.lesson;
  state.challenge = data.challenge;

  const layout = el('div', { class: 'lesson-layout' });
  const left = el('div');
  const right = el('div');
  layout.append(left, right);
  root.append(buildBreadcrumb(), layout);

  left.append(buildTabs(data));
  right.append(buildSidePanel(data));
}

async function loadFirstLessonId(slug) {
  try {
    const data = await api.get(`/languages/${slug}/levels`);
    const firstUnpassed = data.levels.find(l => !l.passed) || data.levels[0];
    location.href = `/lesson?id=${firstUnpassed.id}`;
    return true;
  } catch (err) {
    toast(err.message, 'error');
    return false;
  }
}

function buildBreadcrumb() {
  const langMeta = App.languages.find(l => l.slug === state.lesson.language);
  return el('div', { style: { marginBottom: '18px' } },
    el('a', { class: 'muted small', href: `/languages#${state.lesson.language}`, text: langMeta?.name || state.lesson.language }),
    el('span', { class: 'muted small', text: ` / Level ${state.lesson.level_num}` })
  );
}

function buildTabs(data) {
  const wrap = el('div');
  const tabsRow = el('div', { class: 'tabs' });
  const panes = {};
  const defs = [
    ['theory', 'Theory'],
    ['example', 'Example'],
    ['challenge', 'Challenge']
  ];
  for (const [id, label] of defs) {
    const btn = el('button', { class: `tab-btn${id === 'theory' ? ' active' : ''}`, text: label });
    tabsRow.append(btn);
  }
  wrap.append(tabsRow);

  panes.theory = el('div', { class: 'tab-pane active theory-body' });
  for (const para of data.lesson.theory.split('\n\n')) {
    panes.theory.append(el('p', { text: para }));
  }
  panes.example = el('div', {}, el('div', { class: 'code-sample' }));
  panes.example.firstChild.innerHTML = highlight(data.lesson.example_code, data.lesson.language);
  panes.challenge = buildChallengePane(data);

  const tabBtns = [...tabsRow.children];
  tabBtns.forEach((btn, i) => {
    btn.addEventListener('click', () => {
      tabBtns.forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      Object.values(panes).forEach(p => p.classList.remove('active'));
      panes[defs[i][0]].classList.add('active');
    });
  });

  wrap.append(panes.theory, panes.example, panes.challenge);
  return wrap;
}

function buildChallengePane(data) {
  const pane = el('div', {});
  if (!data.challenge) {
    pane.append(el('p', { class: 'muted', text: 'This level has no challenge yet.' }));
    return pane;
  }
  const ch = data.challenge;
  pane.append(el('h3', {}, 'Challenge ', el('span', { class: `tag tag-brand`, text: typeLabel(ch.type) })));
  pane.append(el('p', { text: ch.prompt }));

  if (ch.type === 'mcq') {
    const list = el('div');
    ch.options.forEach((opt, i) => {
      const row = el('div', { class: 'option-row', dataset: { idx: String(i) } },
        el('span', { class: 'tag', text: String.fromCharCode(65 + i) }),
        el('span', { class: 'code-sample', style: { background: 'transparent', padding: '0', whiteSpace: 'pre-wrap' }, text: opt }));
      row.addEventListener('click', () => {
        [...list.children].forEach(r => r.classList.remove('selected'));
        row.classList.add('selected');
        state.selectedOption = i;
      });
      list.append(row);
    });
    pane.append(list);
  } else if (ch.type === 'output') {
    if (ch.code) {
      pane.append(el('div', { class: 'code-sample', style: { marginBottom: '12px' } }));
      pane.lastChild.innerHTML = highlight(ch.code, state.lesson.language);
    }
    pane.append(el('label', { class: 'field-label', text: 'Your predicted output:' }));
    pane.append(el('textarea', { id: 'output-answer', rows: 3, placeholder: 'Type the exact output...' }));
  } else if (ch.type === 'complete' || ch.type === 'fix') {
    pane.append(buildEditorBlock(ch.starter || ''));
  } else if (ch.type === 'order') {
    pane.append(buildDragDrop(ch.items || [], ch.shuffled || []));
  }

  const actions = el('div', { style: { display: 'flex', gap: '10px', flexWrap: 'wrap', marginTop: '16px' } });
  const runBtn = WEB_LANGS.has(state.lesson.language)
    ? el('button', { class: 'btn', id: 'run-btn', text: 'Run preview' })
    : null;
  if (runBtn) runBtn.addEventListener('click', () => runPreview());
  const submitBtn = el('button', { class: 'btn btn-primary', id: 'submit-btn', text: 'Submit solution' });
  submitBtn.addEventListener('click', () => submitChallenge());
  actions.append(submitBtn);
  if (runBtn) actions.prepend(runBtn);
  pane.append(actions);

  const resultBox = el('div', { id: 'result-box', style: { marginTop: '14px' } });
  pane.append(resultBox);

  if (data.hint_available && !data.progress?.passed) {
    pane.append(el('button', {
      class: 'btn btn-ghost btn-sm',
      style: { marginTop: '10px' },
      id: 'hint-btn',
      text: `Reveal hint (-${ch.hint_cost} XP)`
    }));
    qs('#hint-btn', pane)?.addEventListener('click', async () => {
      const okGo = await confirmDialog('Spend XP', `A hint costs ${ch.hint_cost} XP. Reveal it?`, 'Reveal');
      if (!okGo) return;
      try {
        const res = await api.get(`/challenges/${ch.id}/hint`);
        const hintBox = el('div', { class: 'result-panel', style: { borderColor: 'var(--warning)', marginTop: '10px' } },
          el('strong', { text: 'Hint: ' }), res.hint);
        qs('#hint-btn', pane)?.replaceWith(hintBox);
        if (res.xp_spent > 0) toast(`-${res.xp_spent} XP`, 'warning');
      } catch (err) {
        toast(err.message, 'error');
      }
    });
  }

  return pane;
}

function typeLabel(type) {
  return { mcq: 'multiple choice', output: 'predict output', complete: 'complete code', fix: 'fix bug', order: 'drag and drop' }[type] || type;
}

function buildEditorBlock(starter) {
  const container = el('div', { id: 'challenge-editor' });
  const previewHost = el('div', { id: 'preview-host', style: { marginTop: '14px' } });
  setTimeout(() => {
    state.editor = new CodeEditor(container, { language: state.lesson.language, value: starter });
  }, 0);
  return el('div', {}, container, previewHost);
}

function buildDragDrop(items, shuffled) {
  state.order = [...shuffled];
  const list = el('ul', { class: 'dnd-list', id: 'order-list' });
  const render = () => {
    list.innerHTML = '';
    state.order.forEach((itemIdx, pos) => {
      const li = el('li', { class: 'dnd-item', draggable: 'true', dataset: { pos: String(pos) } },
        el('span', { class: 'dnd-handle', text: '\u2261' }),
        el('span', { style: { flex: 1 }, text: items[itemIdx] }),
        el('span', { class: 'muted small', text: `${pos + 1}` }));
      li.addEventListener('dragstart', e => {
        e.dataTransfer.setData('text/plain', String(pos));
        li.classList.add('dragging');
      });
      li.addEventListener('dragend', () => li.classList.remove('dragging'));
      li.addEventListener('dragover', e => {
        e.preventDefault();
        li.classList.add('over');
      });
      li.addEventListener('dragleave', () => li.classList.remove('over'));
      li.addEventListener('drop', e => {
        e.preventDefault();
        li.classList.remove('over');
        const fromPos = Number(e.dataTransfer.getData('text/plain'));
        const toPos = pos;
        const moved = state.order.splice(fromPos, 1)[0];
        state.order.splice(toPos, 0, moved);
        render();
      });
      list.append(li);
    });
  };
  render();
  return list;
}

function collectAnswer() {
  const ch = state.challenge;
  if (ch.type === 'mcq') {
    if (state.selectedOption === null) throw new Error('Pick an answer first.');
    return { answer: String(state.selectedOption) };
  }
  if (ch.type === 'output') {
    const val = qs('#output-answer')?.value.trim();
    if (!val) throw new Error('Type your predicted output.');
    return { answer: val };
  }
  if (ch.type === 'order') {
    if (state.order.length !== ch.items.length) throw new Error('Arrange all lines first.');
    return { order: JSON.stringify(state.order) };
  }
  if (!state.editor || !state.editor.getValue().trim()) throw new Error('Write some code first.');
  return { code: state.editor.getValue() };
}

async function submitChallenge() {
  const submitBtn = qs('#submit-btn');
  let payload;
  try {
    payload = collectAnswer();
  } catch (err) {
    toast(err.message, 'warning');
    return;
  }
  submitBtn.disabled = true;
  try {
    const res = await api.post(`/challenges/${state.challenge.id}/submit`, payload);
    showResult(res);
    if (res.passed) {
      playCorrect();
      if (res.leveled_up) playLevelUp();
      toast(`Passed! +${res.xp_awarded} XP`, 'success');
    } else {
      playWrong();
      toast('Not quite yet. Check the failing checks.', 'error');
    }
  } catch (err) {
    toast(err.message, 'error');
  } finally {
    submitBtn.disabled = false;
  }
}

function showResult(res) {
  const box = qs('#result-box');
  box.innerHTML = '';
  const panel = el('div', { class: `result-panel ${res.passed ? 'result-pass' : 'result-fail'}` });
  panel.append(el('strong', { text: res.passed ? 'All checks passed.' : 'Some checks failed.' }));
  if (res.xp_awarded > 0) {
    panel.append(el('div', { class: 'xp-pill', style: { margin: '8px 0' }, text: `+${res.xp_awarded} XP` }));
  }
  if (res.results && res.results.length) {
    for (const test of res.results) {
      panel.append(el('div', { class: `test-line` },
        el('span', { class: test.passed ? 'test-ok' : 'test-no', text: test.passed ? '[PASS]' : '[FAIL]' }),
        el('span', { class: 'muted small', text: `${test.mode}: ${test.value}` })));
    }
  }
  if (res.passed && res.next_lesson_id) {
    panel.append(el('a', { class: 'btn btn-primary btn-sm', style: { marginTop: '10px' }, href: `/lesson?id=${res.next_lesson_id}`, text: 'Next level' }));
  } else if (res.passed) {
    panel.append(el('a', { class: 'btn btn-sm', style: { marginTop: '10px' }, href: '/languages', text: 'Course complete - back to courses' }));
  }
  box.append(panel);
}

function runPreview() {
  const host = document.getElementById('preview-host');
  if (!host) return;
  const code = state.editor?.getValue() ?? '';
  const lang = state.lesson.language;
  host.innerHTML = '';

  let docHtml;
  if (lang === 'html') {
    docHtml = code;
  } else if (lang === 'css') {
    docHtml = `<style>${code}</style><h1>Preview heading</h1><p>Paragraph sample text.</p><button>Button</button>`;
  } else {
    docHtml = `<body>${code}</body>`;
  }

  const captureScript = `<script>(function(){var send=function(args){parent.postMessage({__preview:true,text:args.map(function(a){try{return typeof a==='object'?JSON.stringify(a):String(a)}catch(e){return String(a)}}).join(' ')},'*');};var origLog=console.log;console.log=function(){send(Array.from(arguments));origLog.apply(console,arguments)};window.onerror=function(m){send(['Error: '+m])};})();<\/script>`;

  const blob = new Blob([captureScript + docHtml], { type: 'text/html' });
  const url = URL.createObjectURL(blob);
  const frame = el('iframe', {
    class: 'preview-frame',
    sandbox: 'allow-scripts allow-modals',
    title: 'Code preview'
  });
  frame.src = url;
  host.append(frame, el('div', { class: 'console-out', id: 'preview-console', style: { marginTop: '10px' }, text: '> console output appears here' }));

  window.addEventListener('message', e => {
    if (e.data && e.data.__preview) {
      const con = qs('#preview-console');
      if (con) con.textContent += `\n${e.data.text}`;
    }
  });
}

init().catch(() => {});
