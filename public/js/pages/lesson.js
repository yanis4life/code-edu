import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, confirmDialog } from '../ui.js';
import { CodeEditor } from '../editor.js';
import { highlight } from '../highlight.js';
import { playCorrect, playWrong, playLevelUp } from '../audio.js';

var frameCleanup = null;
var WEB_LANGS = new Set(['html', 'css', 'javascript']);

var DIFF_LABELS = { beginner: 'Beginner', easy: 'Easy', medium: 'Medium', hard: 'Hard', expert: 'Expert' };

var state = {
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

  var root = qs('#page-root');
  var params = new URLSearchParams(location.search);

  if (params.get('lang')) {
    var levels = await loadFirstLessonId(params.get('lang'));
    if (levels) return;
  }
  state.lessonId = Number(params.get('id'));
  if (!state.lessonId) {
    root.append(el('p', { class: 'muted', text: 'No lesson selected. Pick a course from the sidebar.' }));
    return;
  }

  var data;
  try {
    data = await api.get('/lessons/' + state.lessonId);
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

  var layout = el('div', { class: 'lesson-layout' });
  var left = el('div');
  var right = el('div');
  layout.append(left, right);
  root.append(buildBreadcrumb(), layout);
  root.append(buildLessonTutor());

  left.append(buildTabs(data));
  right.append(buildSidePanel(data));
}

async function loadFirstLessonId(slug) {
  try {
    var data = await api.get('/languages/' + slug + '/levels');
    var firstUnpassed = data.levels.find(function(l) { return !l.passed; }) || data.levels[0];
    location.href = '/lesson?id=' + firstUnpassed.id;
    return true;
  } catch (err) {
    toast(err.message, 'error');
    return false;
  }
}

function diffBadge(diff) {
  var labels = { beginner: 'Beginner', easy: 'Easy', medium: 'Medium', hard: 'Hard', expert: 'Expert' };
  return el('span', { class: 'level-badge ' + (diff || 'beginner'), text: labels[diff] || 'Beginner' });
}

function buildBreadcrumb() {
  var langMeta = App.languages.find(function(l) { return l.slug === state.lesson.language; });
  return el('div', { style: { marginBottom: '18px', display: 'flex', alignItems: 'center', gap: '8px' } },
    el('a', { class: 'muted small', href: '/languages#' + state.lesson.language, text: langMeta ? langMeta.name : state.lesson.language }),
    el('span', { class: 'muted small', text: '/ Level ' + state.lesson.level_num }),
    diffBadge(state.lesson.difficulty)
  );
}

function buildTabs(data) {
  var wrap = el('div');
  var tabsRow = el('div', { class: 'tabs' });
  var panes = {};
  var defs = [
    ['theory', 'Theory'],
    ['example', 'Example'],
    ['challenge', 'Challenge']
  ];
  defs.forEach(function(d) {
    var btn = el('button', { class: 'tab-btn' + (d[0] === 'theory' ? ' active' : ''), text: d[1] });
    tabsRow.append(btn);
  });
  wrap.append(tabsRow);

  panes.theory = el('div', { class: 'tab-pane active theory-body' });
  data.lesson.theory.split('\n\n').forEach(function(para) {
    panes.theory.append(el('p', { text: para }));
  });
  panes.example = el('div', { class: 'tab-pane' }, el('div', { class: 'code-sample' }));
  panes.example.firstChild.innerHTML = highlight(data.lesson.example_code, data.lesson.language);
  panes.challenge = buildChallengePane(data);

  var tabBtns = [].slice.call(tabsRow.children);
  tabBtns.forEach(function(btn, i) {
    btn.addEventListener('click', function() {
      tabBtns.forEach(function(b) { b.classList.remove('active'); });
      btn.classList.add('active');
      Object.keys(panes).forEach(function(k) { panes[k].classList.remove('active'); });
      panes[defs[i][0]].classList.add('active');
      if (defs[i][0] === 'challenge' && state.editor) {
        state.editor.refresh();
        if (state.challenge.type === 'complete') state.editor.selectNextBlank();
      }
    });
  });

  wrap.append(panes.theory, panes.example, panes.challenge);
  return wrap;
}

function buildChallengePane(data) {
  var pane = el('div', { class: 'tab-pane' });
  if (!data.challenge) {
    pane.append(el('p', { class: 'muted', text: 'This level has no challenge yet.' }));
    return pane;
  }
  var ch = data.challenge;
  pane.append(el('h3', {}, 'Challenge ', el('span', { class: 'tag tag-brand', text: typeLabel(ch.type) })));
  pane.append(el('p', { text: ch.prompt }));

  if (ch.type === 'mcq') {
    var list = el('div');
    ch.options.forEach(function(opt, i) {
      var row = el('div', { class: 'option-row', dataset: { idx: String(i) } },
        el('span', { class: 'tag', text: String.fromCharCode(65 + i) }),
        el('span', { class: 'code-sample', style: { background: 'transparent', padding: '0', whiteSpace: 'pre-wrap' }, text: opt }));
      row.addEventListener('click', function() {
        [].slice.call(list.children).forEach(function(r) { r.classList.remove('selected'); });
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
    if (ch.type === 'complete') pane.append(el('p', { class: 'muted small', text: 'Replace each ___ with your code.' }), el('button', { class: 'btn btn-sm', id: 'next-blank', text: 'Go to blank', onclick: function() { state.editor?.selectNextBlank(); } }));
    pane.append(buildEditorBlock(ch.starter || ''));
  } else if (ch.type === 'order') {
    pane.append(buildDragDrop(ch.items || [], ch.shuffled || []));
  }

  var actions = el('div', { style: { display: 'flex', gap: '10px', flexWrap: 'wrap', marginTop: '16px' } });
  var runBtn = WEB_LANGS.has(state.lesson.language)
    ? el('button', { class: 'btn', id: 'run-btn', text: 'Run preview' })
    : null;
  if (runBtn) runBtn.addEventListener('click', function() { runPreview(); });
  var submitBtn = el('button', { class: 'btn btn-primary', id: 'submit-btn', text: 'Submit solution' });
  submitBtn.addEventListener('click', function() { submitChallenge(); });
  actions.append(submitBtn);
  if (runBtn) actions.prepend(runBtn);
  pane.append(actions);

  var resultBox = el('div', { id: 'result-box', style: { marginTop: '14px' } });
  pane.append(resultBox);

  if (data.hint_available && !(data.progress && data.progress.passed)) {
    pane.append(el('button', {
      class: 'btn btn-ghost btn-sm',
      style: { marginTop: '10px' },
      id: 'hint-btn',
      text: 'Reveal hint'
    }));
    qs('#hint-btn', pane).addEventListener('click', async function() {

      try {
        var res = await api.post('/challenges/' + ch.id + '/hint');
        var hintBox = el('div', { class: 'result-panel', style: { borderColor: 'var(--warning)', marginTop: '10px' } },
          el('strong', { text: 'Hint: ' }), res.hint);
        qs('#hint-btn', pane).replaceWith(hintBox);
        if (res.xp_spent > 0) toast('-' + res.xp_spent + ' XP', 'warning');
      } catch (err) { toast(err.message, 'error'); }
    });
  }

  return pane;
}

function typeLabel(type) {
  var map = { mcq: 'multiple choice', output: 'predict output', complete: 'complete code', fix: 'fix bug', order: 'drag and drop' };
  return map[type] || type;
}

function buildEditorBlock(starter) {
  var container = el('div', { id: 'challenge-editor' });
  var previewHost = el('div', { id: 'preview-host', style: { marginTop: '14px' } });
  setTimeout(function() {
    state.editor = new CodeEditor(container, { language: state.lesson.language, value: starter });
  }, 0);
  return el('div', {}, container, previewHost);
}

function buildDragDrop(items, shuffled) {
  state.order = [].concat(shuffled);
  var list = el('ul', { class: 'dnd-list', id: 'order-list' });
  var render = function() {
    list.innerHTML = '';
    state.order.forEach(function(itemIdx, pos) {
      var li = el('li', { class: 'dnd-item', draggable: 'true', dataset: { pos: String(pos) } },
        el('span', { style: { flex: 1 }, text: items[itemIdx] }),
        el('span', { class: 'muted small', text: String(pos + 1) }));
      li.addEventListener('dragstart', function(e) {
        e.dataTransfer.setData('text/plain', String(pos));
        li.classList.add('dragging');
      });
      li.addEventListener('dragend', function() { li.classList.remove('dragging'); });
      li.addEventListener('dragover', function(e) {
        e.preventDefault();
        li.classList.add('over');
      });
      li.addEventListener('dragleave', function() { li.classList.remove('over'); });
      li.addEventListener('drop', function(e) {
        e.preventDefault();
        li.classList.remove('over');
        var fromPos = Number(e.dataTransfer.getData('text/plain'));
        var toPos = pos;
        var moved = state.order.splice(fromPos, 1)[0];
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
  var ch = state.challenge;
  if (ch.type === 'mcq') {
    if (state.selectedOption === null) throw new Error('Pick an answer first.');
    return { answer: String(state.selectedOption) };
  }
  if (ch.type === 'output') {
    var val = qs('#output-answer') ? qs('#output-answer').value.trim() : '';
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
  var submitBtn = qs('#submit-btn');
  var payload;
  try {
    payload = collectAnswer();
  } catch (err) {
    toast(err.message, 'warning');
    return;
  }
  submitBtn.disabled = true;
  try {
    var res = await api.post('/challenges/' + state.challenge.id + '/submit', payload);
    showResult(res);
    if (res.passed) {
      playCorrect();
      if (res.leveled_up) playLevelUp();
      toast('Passed! +' + res.xp_awarded + ' XP, +' + (res.coins_awarded || 0) + ' coins', 'success');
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
  var box = qs('#result-box');
  box.innerHTML = '';
  var panel = el('div', { class: 'result-panel ' + (res.passed ? 'result-pass' : 'result-fail') });
  panel.append(el('strong', { text: res.passed ? 'All checks passed.' : 'Some checks failed.' }));
  if (res.xp_awarded > 0) {
    panel.append(el('div', { class: 'xp-pill', style: { margin: '8px 0' }, text: '+' + res.xp_awarded + ' XP' }));
  }
  if (res.results && res.results.length) {
    res.results.forEach(function(test) {
      panel.append(el('div', { class: 'test-line' },
        el('span', { class: test.passed ? 'test-ok' : 'test-no', text: test.passed ? '[PASS]' : '[FAIL]' }),
        el('span', { class: 'muted small', text: test.mode + ': ' + test.value })));
    });
  }
  if (res.passed && res.next_lesson_id) {
    panel.append(el('a', { class: 'btn btn-primary btn-sm', style: { marginTop: '10px' }, href: '/lesson?id=' + res.next_lesson_id, text: 'Next level' }));
  } else if (res.passed) {
    panel.append(el('a', { class: 'btn btn-sm', style: { marginTop: '10px' }, href: '/languages', text: 'Course complete - back to courses' }));
  }
  box.append(panel);
}

function runPreview() {
  var host = document.getElementById('preview-host');
  if (!host) return;
  var code = state.editor ? state.editor.getValue() : '';
  var lang = state.lesson.language;
  host.innerHTML = '';

  var docHtml;
  if (lang === 'html') {
    docHtml = code;
  } else if (lang === 'css') {
    docHtml = '<style>' + code + '</style><h1>Preview heading</h1><p>Paragraph sample text.</p><button>Button</button>';
  } else {
    docHtml = '<body>' + code + '</body>';
  }

  var captureScript = '<script>(function(){var send=function(args){parent.postMessage({__preview:true,text:args.map(function(a){try{return typeof a==="object"?JSON.stringify(a):String(a)}catch(e){return String(a)}}).join(" ")},\'*\');};var origLog=console.log;console.log=function(){send(Array.from(arguments));origLog.apply(console,arguments)};window.onerror=function(m){send(["Error: "+m])};})();</script>';

  var blob = new Blob([captureScript + docHtml], { type: 'text/html' });
  var url = URL.createObjectURL(blob);
  frameCleanup?.();
  frameCleanup = function() { URL.revokeObjectURL(url); };
  var frame = el('iframe', {
    class: 'preview-frame',
    sandbox: 'allow-scripts allow-modals',
    title: 'Code preview'
  });
  frame.src = url;
  host.append(frame, el('div', { class: 'console-out', id: 'preview-console', style: { marginTop: '10px' }, text: '> console output appears here' }));

  window.addEventListener('message', function(e) {
    if (e.source === frame.contentWindow && e.data && e.data.__preview) {
      var con = qs('#preview-console');
      if (con) con.textContent += '\n' + e.data.text;
    }
  });
}

function buildSidePanel(data) {
  var side = el('div', { class: 'lesson__side' });
  var xpCard = el('div', { class: 'card' });
  xpCard.append(
    el('h4', { text: 'Your progress' }),
    el('div', { class: 'progress', style: { marginBottom: '8px' } },
      el('span', { class: 'progress-bar', style: { width: Math.min(100, (data.progress ? data.progress.percent : 0)) + '%' } }))
  );
  var xp = data.progress ? data.progress.xp : 0;
  var nextXp = data.progress ? data.progress.next_xp : 100;
  xpCard.append(
    el('div', { class: 'flex justify-between small muted' },
      el('span', { text: xp + ' XP' }),
      el('span', { text: nextXp + ' XP' }))
  );
  side.append(xpCard);

  if (data.progress && data.progress.streak > 0) {
    var streakCard = el('div', { class: 'card', style: { borderColor: 'color-mix(in srgb, var(--wa) 30%, transparent)' } },
      el('h4', { text: 'Streak' }),
      el('div', { class: 'flex items-center gap-2' },
        el('span', { class: 'streak-flame', style: { fontSize: '1.5rem' } }),
        el('span', { class: 'stat-value', style: { fontSize: '1.5rem' }, text: data.progress.streak + ' days' }))
    );
    side.append(streakCard);
  }

  var tocCard = el('div', { class: 'card' });
  tocCard.append(el('h4', {}, 'Levels'));
  if (data.levels) {
    data.levels.forEach(function(lvl) {
      tocCard.append(
        el('div', { class: 'level-card' + (lvl.passed ? ' completed' : '') + (lvl.id === state.lessonId ? ' current' : '') + (lvl.unlocked ? '' : ' locked') },
          el('span', { class: 'level-number', text: String(lvl.level_num) }),
          el('div', { style: { flex: 1, minWidth: 0 } },
            el('div', { class: 'small', style: { fontWeight: 600, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }, text: lvl.title }),
            el('span', { class: 'level-badge ' + (lvl.difficulty || 'beginner'), style: { fontSize: '10px', marginTop: '2px' }, text: DIFF_LABELS[lvl.difficulty] || 'Beginner' }))
        )
      );
    });
  }
  side.append(tocCard);
  return side;
}

function buildLessonTutor() {
  var launcher = el('button', {
    class: 'lesson-ai-launcher',
    type: 'button',
    'aria-label': 'Open CodeEdu robot tutor',
    'aria-expanded': 'false',
    'aria-controls': 'lesson-ai-panel'
  },
    el('span', { class: 'lesson-ai-orbit lesson-ai-orbit-one', 'aria-hidden': 'true' }),
    el('span', { class: 'lesson-ai-orbit lesson-ai-orbit-two', 'aria-hidden': 'true' }),
    el('span', { class: 'lesson-ai-face', 'aria-hidden': 'true' }, el('i', { class: 'fa-solid fa-robot' })),
    el('span', { class: 'lesson-ai-ping', 'aria-hidden': 'true' })
  );
  var close = el('button', { class: 'lesson-ai-close icon-btn', type: 'button', 'aria-label': 'Close robot tutor' }, el('i', { class: 'fa-solid fa-xmark', 'aria-hidden': 'true' }));
  var log = el('div', { class: 'lesson-ai-log', role: 'log', 'aria-label': 'Lesson tutor conversation' });
  var status = el('p', { class: 'lesson-ai-status', role: 'status' });
  var field = el('textarea', { class: 'lesson-ai-input', rows: 2, maxlength: 1500, placeholder: 'Ask about this lesson...', 'aria-label': 'Ask the lesson tutor' });
  var send = el('button', { class: 'btn btn-primary lesson-ai-send', type: 'submit' }, el('i', { class: 'fa-solid fa-arrow-up', 'aria-hidden': 'true' }), ' Ask tutor');
  var form = el('form', { class: 'lesson-ai-form' }, field, el('div', { class: 'lesson-ai-form-foot' }, el('span', { text: '10 coins per reply' }), send), status);
  var panel = el('aside', { id: 'lesson-ai-panel', class: 'lesson-ai-panel', 'aria-label': 'CodeEdu robot tutor', hidden: true },
    el('div', { class: 'lesson-ai-panel-head' },
      el('div', { class: 'lesson-ai-title' },
        el('span', { class: 'lesson-ai-mini-face', 'aria-hidden': 'true' }, el('i', { class: 'fa-solid fa-robot' })),
        el('div', {}, el('strong', { text: 'CodeEdu tutor' }), el('span', { text: 'Inside this lesson' }))),
      close),
    log,
    form
  );
  var intro = el('div', { class: 'lesson-ai-message lesson-ai-message-bot' },
    el('span', { class: 'lesson-ai-message-mark', 'aria-hidden': 'true' }, el('i', { class: 'fa-solid fa-sparkles' })),
    el('p', { text: 'I can explain the current idea, give you a nudge, or help you read an error. I will not solve the challenge for you.' })
  );
  log.append(intro);

  function setOpen(open) {
    panel.hidden = !open;
    launcher.classList.toggle('is-open', open);
    launcher.setAttribute('aria-expanded', String(open));
    if (open) setTimeout(function() { field.focus(); }, 80);
  }
  function addMessage(text, kind) {
    var message = el('div', { class: 'lesson-ai-message lesson-ai-message-' + kind });
    message.append(el('span', { class: 'lesson-ai-message-mark', 'aria-hidden': 'true' }, el('i', { class: kind === 'bot' ? 'fa-solid fa-sparkles' : 'fa-solid fa-arrow-turn-up' })), el('p', { text: text }));
    log.append(message);
    log.scrollTop = log.scrollHeight;
  }
  function updateCoins(coins) {
    var balance = qs('#coin-balance');
    if (balance && typeof coins === 'number') balance.textContent = coins + ' coins';
    if (typeof coins === 'number' && App.user) App.user.coins = coins;
  }

  launcher.addEventListener('click', function() { setOpen(panel.hidden); });
  close.addEventListener('click', function() { setOpen(false); });
  document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape' && !panel.hidden) setOpen(false);
  });
  form.addEventListener('submit', async function(event) {
    event.preventDefault();
    var question = field.value.trim();
    if (!question || send.disabled) return;
    send.disabled = true;
    field.disabled = true;
    addMessage(question, 'user');
    status.textContent = 'Reading the lesson...';
    var theory = String(state.lesson.theory || '').slice(0, 2400);
    var challenge = state.challenge && state.challenge.prompt ? String(state.challenge.prompt).slice(0, 900) : 'There is no active challenge.';
    var context = 'I am helping a learner inside a CodeEdu lesson. Language: ' + state.lesson.language + '. Lesson title: ' + state.lesson.title + '. Lesson explanation: ' + theory + '. Challenge prompt: ' + challenge + '. The learner asks: ' + question + '. Give a concise explanation or hint that teaches the concept without giving away the challenge answer.';
    try {
      var data = await api.post('/ai', { id: crypto.randomUUID(), message: context });
      addMessage(data.response, 'bot');
      updateCoins(data.coins);
      field.value = '';
      status.textContent = 'Reply received. 10 coins spent.';
    } catch (error) {
      status.textContent = error.message;
      addMessage('I could not answer right now. Try again in a moment.', 'bot');
    } finally {
      send.disabled = false;
      field.disabled = false;
      field.focus();
    }
  });
  return el('div', { class: 'lesson-ai' }, panel, launcher);
}

init().catch(function() {});
