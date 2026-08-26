import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, openModal } from '../ui.js';
import { playCorrect, playWrong } from '../audio.js';

let duel = null;
let timerInterval = null;
let roundStartTs = 0;

async function init() {
  await requireLogin();
  renderShell('/duel');
  const root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Coding duels' }),
        el('p', { class: 'page-sub', text: 'Five rounds against the clock and a simulated rival. Speed earns bonus points.' })))
  );
  showLobby(root);
}

function showLobby(root) {
  root.innerHTML = '';
  const card = el('div', { class: 'card', style: { maxWidth: '520px', margin: '30px auto' } });
  card.append(el('h3', { text: 'New duel' }));
  const langSel = el('select');
  for (const lang of App.languages) langSel.append(el('option', { value: lang.slug, text: lang.name }));
  card.append(
    el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Language' }), langSel),
    el('button', { class: 'btn btn-primary', style: { width: '100%' }, text: 'Find opponent' })
  );
  card.lastChild.addEventListener('click', async () => {
    try {
      const res = await api.post('/duels', { language: langSel.value });
      await loadDuel(res.duel_id);
    } catch (err) {
      toast(err.message, 'error');
    }
  });

  const historyCard = el('div', { class: 'card', style: { maxWidth: '520px', margin: '16px auto' } }, el('h3', { text: 'Recent duels' }));
  root.append(card, historyCard);
  loadHistory(historyCard);
}

async function loadHistory(card) {
  try {
    const history = await api.get('/duels/history');
    if (!history.duels.length) {
      card.append(el('p', { class: 'muted small', text: 'No duels yet.' }));
      return;
    }
    for (const d of history.duels.slice(0, 8)) {
      card.append(
        el('div', { style: { display: 'flex', justifyContent: 'space-between', padding: '8px 0', borderBottom: '1px solid var(--border)' } },
          el('span', {}, el('strong', { text: d.opponent }), el('span', { class: 'muted small', text: ` - ${d.language}` })),
          el('span', {}, el('span', { class: `tag ${d.winner === 'user' ? 'tag-success' : d.winner === 'tie' ? '' : 'tag-danger'}`, text: `${d.user_score}-${d.bot_score}` }),
            d.status === 'active' ? resumeLink(d.id) : null))
      );
    }
  } catch {}
}

function resumeLink(id) {
  const link = el('a', { class: 'small', href: '#', text: 'resume' });
  link.style.marginLeft = '10px';
  link.addEventListener('click', async e => {
    e.preventDefault();
    await loadDuel(id);
  });
  return link;
}

async function loadDuel(duelId) {
  try {
    duel = await api.get(`/duels/${duelId}`);
    if (duel.status === 'finished') {
      showResults();
      return;
    }
    showArena();
  } catch (err) {
    toast(err.message, 'error');
  }
}

function showArena() {
  const root = qs('#page-root');
  root.innerHTML = '';
  roundStartTs = Date.now();

  const header = el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'center', flexWrap: 'wrap', gap: '10px', marginBottom: '14px' } });
  const myScore = el('span', { class: 'xp-pill', id: 'my-score' });
  updateScore(myScore);
  header.append(
    el('div', {}, el('strong', {}, `You vs ${duel.opponent}`), el('span', { class: 'muted small', text: ` (${duel.language})` })),
    el('div', { style: { display: 'flex', gap: '10px', alignItems: 'center' } },
      el('span', { class: 'muted small', id: 'round-indicator' }), myScore,
      el('span', { class: 'tag tag-warning', id: 'opp-score' }))
  );

  const timerBar = el('div', { class: 'timer-bar', style: { marginBottom: '18px' } }, el('span'));
  const questionCard = el('div', { class: 'card', id: 'question-card' });

  root.append(header, timerBar, questionCard);
  startTimer(timerBar.firstChild);
  renderRound();
}

function updateScore(pillEl) {
  pillEl.textContent = `${duel.user_score} pts`;
}

function startTimer(barSpan) {
  clearInterval(timerInterval);
  const total = duel.time_limit_ms;
  barSpan.style.width = '100%';
  timerInterval = setInterval(() => {
    const remaining = duel.remaining_ms - (Date.now() - roundStartTs);
    const frac = Math.max(0, remaining / total);
    barSpan.style.width = `${frac * 100}%`;
    if (remaining <= 0) {
      clearInterval(timerInterval);
      loadDuel(duel.id).then(() => toast('Time is up.', 'warning'));
    }
  }, 500);
}

function renderRound() {
  const indicator = qs('#round-indicator');
  if (indicator) indicator.textContent = `Round ${Math.min(duel.answered_rounds + 1, duel.total_rounds)} / ${duel.total_rounds}`;
  updateScore(qs('#my-score'));
  const oppScore = qs('#opp-score');
  if (oppScore) oppScore.textContent = `${duel.opponent}: ${duel.bot_score}`;

  const card = qs('#question-card');
  card.innerHTML = '';
  const r = duel.current_round;
  if (!r) {
    showResults();
    return;
  }
  card.append(el('h3', {}, 'Round ', el('span', { class: 'tag tag-brand', text: r.type === 'mcq' ? 'multiple choice' : 'predict output' })));
  card.append(el('p', { text: r.prompt }));

  let answerControl;
  if (r.type === 'mcq') {
    answerControl = el('input', { type: 'hidden' });
    const list = el('div');
    let selected = null;
    (r.options || []).forEach((opt, i) => {
      const row = el('div', { class: 'option-row' },
        el('span', { class: 'tag', text: String.fromCharCode(65 + i) }),
        el('code', { class: 'code-sample', style: { background: 'transparent', padding: '0', whiteSpace: 'pre-wrap' }, text: opt }));
      row.addEventListener('click', () => {
        [...list.children].forEach(x => x.classList.remove('selected'));
        row.classList.add('selected');
        selected = i;
      });
      list.append(row);
    });
    answerControl.getValue = () => (selected === null ? null : String(selected));
    card.append(list);
  } else {
    const input = el('textarea', { rows: 3, placeholder: 'Predicted output...' });
    answerControl = input;
    answerControl.getValue = () => input.value.trim() || null;
    card.append(input);
  }

  const submitBtn = el('button', { class: 'btn btn-primary', style: { marginTop: '12px' }, text: 'Lock answer' });
  submitBtn.addEventListener('click', async () => {
    const value = answerControl.getValue();
    if (value === null || value === '') {
      toast('Pick or type an answer first.', 'warning');
      return;
    }
    submitBtn.disabled = true;
    try {
      const res = await api.post(`/duels/${duel.id}/answer`, { answer: value });
      duel = res;
      const correctNow = res.history[res.answered_rounds - 1]?.correct;
      if (correctNow) playCorrect(); else playWrong();
      if (res.status === 'finished') {
        clearInterval(timerInterval);
        showResults();
      } else {
        renderRound();
      }
    } catch (err) {
      submitBtn.disabled = false;
      if (err.code === 'conflict') {
        clearInterval(timerInterval);
        await loadDuel(duel.id);
      }
      toast(err.message, 'error');
    }
  });
  card.append(submitBtn);
}

function showResults() {
  const root = qs('#page-root');
  root.innerHTML = '';
  const won = duel.winner === 'user';
  const tie = duel.winner === 'tie';
  const card = el('div', { class: 'card', style: { maxWidth: '560px', margin: '40px auto', textAlign: 'center' } });
  card.append(el('h2', { text: tie ? 'It is a tie.' : won ? 'Victory!' : 'Defeat.' }));
  card.append(el('p', { class: 'muted' },
    `${duel.user_score} - ${duel.bot_score} against ${duel.opponent}. ${duel.xp_awarded ? `+${duel.xp_awarded} XP earned.` : 'No XP this time.'}`));

  for (const h of duel.history) {
    card.append(
      el('div', { style: { textAlign: 'left', display: 'flex', gap: '10px', alignItems: 'center', padding: '7px 0', borderBottom: '1px solid var(--border)', fontSize: '13px' } },
        el('span', { class: h.correct ? 'test-ok' : 'test-no', text: h.correct ? '[PASS]' : '[FAIL]' }),
        el('span', { style: { flex: 1 }, text: h.prompt.slice(0, 80) }),
        el('span', { class: 'muted small', text: h.answer !== undefined && h.answer !== null ? `answer: ${String(h.answer).slice(0, 20)}` : '' }))
    );
  }

  card.append(
    el('div', { style: { display: 'flex', gap: '10px', justifyContent: 'center', marginTop: '18px' } },
      el('button', { class: 'btn btn-primary', text: 'New duel', onclick: () => showLobby(root) }),
      el('a', { class: 'btn', href: '/leaderboard', text: 'Leaderboard' }))
  );

  if (won) playLevelUpSafe();
  root.append(card);
}

function playLevelUpSafe() {
  import('../audio.js').then(m => m.playLevelUp());
}

init().catch(() => {});
