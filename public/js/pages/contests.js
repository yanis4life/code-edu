import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo } from '../ui.js';
import { highlight } from '../highlight.js';
import { playCorrect, playWrong } from '../audio.js';

async function init() {
  await requireLogin();
  renderShell('/contests');
  const root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Weekly contests' }),
        el('p', { class: 'page-sub', text: 'New contest every Monday. Solve all challenges for a perfect score.' })))
  );

  const currentCard = el('div', { id: 'contest-current' });
  root.append(currentCard);

  const pastHead = el('h3', { style: { marginTop: '28px' }, text: 'Past & current contests' });
  const pastBox = el('div', { id: 'contest-list' });
  root.append(pastHead, pastBox);
  loadCurrent(currentCard);
  loadList(pastBox);
}

async function loadCurrent(box) {
  box.innerHTML = '';
  let data;
  try {
    data = await api.get('/contests/current');
  } catch (err) {
    box.append(el('p', { class: 'muted', text: err.message }));
    return;
  }
  if (!data.contest) {
    box.append(el('div', { class: 'card' }, el('p', { class: 'muted', text: data.message || 'No open contest.' })));
    return;
  }

  const card = el('div', { class: 'card' });
  const joined = data.joined;
  card.append(
    el('div', { style: { display: 'flex', justifyContent: 'space-between', flexWrap: 'wrap', gap: '10px' } },
      el('div', {},
        el('h2', {}, data.contest.title, el('span', { class: 'tag tag-brand', style: { marginLeft: '10px' }, text: data.contest.week })),
        el('p', { class: 'muted small' }, `${data.contest.challenge_count} challenges - ends ${new Date(data.contest.ends_at + 'Z').toLocaleString()}`)),
      buildJoinArea(data)
    )
  );

  if (joined && data.participation) {
    card.append(el('p', { class: 'small' },
      el('span', { class: 'xp-pill', text: `${data.participation.score} points` }),
      data.participation.finished ? el('span', { class: 'tag tag-success', style: { marginLeft: '8px' }, text: 'Finished' }) : null));
  }

  if (joined) {
    for (const ch of data.challenges) {
      card.append(buildChallengeRow(ch, data.participation));
    }
  }
  box.append(card);
}

function buildJoinArea(data) {
  const area = el('div');
  if (!data.joined) {
    const joinBtn = el('button', { class: 'btn btn-primary', text: 'Join contest' });
    joinBtn.addEventListener('click', async () => {
      try {
        await api.post('/contests/current/join');
        toast('You are in. Good luck!', 'success');
        loadCurrent(qs('#contest-current'));
      } catch (err) {
        toast(err.message, 'error');
      }
    });
    area.append(joinBtn);
  } else {
    const boardBtn = el('button', { class: 'btn btn-sm', text: 'Standings' });
    boardBtn.addEventListener('click', () => showBoard(data.contest.id));
    area.append(boardBtn);
  }
  return area;
}

function buildChallengeRow(ch, participation) {
  const solved = participation?.answered?.includes(String(ch.id));
  const row = el('details', { class: 'card', style: { marginTop: '12px' } });
  row.append(
    el('summary', { style: { cursor: 'pointer', display: 'flex', justifyContent: 'space-between', alignItems: 'center' } },
      el('span', {}, el('strong', { text: ch.prompt.slice(0, 90) }), el('span', { class: 'tag', style: { marginLeft: '8px' }, text: ch.language })),
      solved ? el('span', { class: 'tag tag-success', text: `Solved +${ch.xp_value}` }) : el('span', { class: 'tag', text: `${ch.xp_value} pts` }))
  );

  const body = el('div', { style: { marginTop: '12px' } });
  if (ch.code) {
    body.append(el('div', { class: 'code-sample' }));
    body.lastChild.innerHTML = highlight(ch.code, ch.language);
  }
  if (ch.starter) {
    body.append(el('div', { class: 'code-sample' }));
    body.lastChild.innerHTML = highlight(ch.starter, ch.language);
  }

  let answerInput;
  if (ch.type === 'mcq') {
    answerInput = el('select');
    answerInput.append(el('option', { value: '', text: 'Choose...' }));
    (ch.options || []).forEach((opt, i) => answerInput.append(el('option', { value: String(i), text: opt })));
  } else if (ch.type === 'order') {
    answerInput = el('input', { type: 'text', placeholder: 'Comma separated order e.g. 0,2,1' });
  } else {
    answerInput = el('textarea', { rows: 2, placeholder: 'Your answer / code...' });
  }

  const submitBtn = el('button', { class: 'btn btn-primary btn-sm', style: { marginTop: '10px' }, text: solved ? 'Solved' : 'Submit' });
  submitBtn.disabled = Boolean(solved);
  submitBtn.addEventListener('click', async () => {
    if (!answerInput.value && answerInput.value !== '0') {
      toast('Enter an answer first.', 'warning');
      return;
    }
    try {
      submitBtn.disabled = true;
      const payload = { challenge_id: ch.id, answer: String(answerInput.value).trim() };
      if (['complete', 'fix'].includes(ch.type)) payload.code = payload.answer;
      const res = await api.post('/contests/current/submit', payload);
      if (res.passed) {
        playCorrect();
        toast(res.finished ? 'Contest complete!' : `Correct! ${res.solved}/${res.total} solved.`, 'success');
      } else {
        playWrong();
        toast('Incorrect. Try again.', 'error');
      }
      loadCurrent(qs('#contest-current'));
    } catch (err) {
      submitBtn.disabled = false;
      toast(err.message, 'error');
    }
  });

  body.append(answerInput, submitBtn);
  row.append(body);
  return row;
}

async function showBoard(contestId) {
  openBoardModal(contestId);
}

function openBoardModal(contestId) {
  import('../ui.js').then(async ({ openModal }) => {
    openModal('Contest standings', async inner => {
      inner.append(el('div', { class: 'skeleton' }));
      try {
        const data = await api.get(`/contests/${contestId}/leaderboard`);
        inner.innerHTML = '';
        const table = el('table', { class: 'data-table' });
        table.append(el('thead', {}, el('tr', {}, el('th', { text: '#' }), el('th', { text: 'Player' }), el('th', { text: 'Score' }))));
        const tbody = el('tbody');
        for (const s of data.standings) {
          tbody.append(
            el('tr', {},
              el('td', { class: 'muted', text: String(s.rank) }),
              el('td', {}, el('a', { href: `/profile?u=${encodeURIComponent(s.username)}`, text: s.username })),
              el('td', {}, el('span', { class: 'xp-pill', text: String(s.score) })))
          );
        }
        table.append(tbody);
        inner.append(table);
      } catch (err) {
        inner.innerHTML = '';
        inner.append(el('p', { class: 'muted', text: err.message }));
      }
    });
  });
}

async function loadList(box) {
  try {
    const list = await api.get('/contests');
    for (const c of list.contests) {
      box.append(
        el('div', { class: 'card hoverable', style: { marginBottom: '10px', cursor: 'pointer', display: 'flex', justifyContent: 'space-between' } },
          el('span', {}, el('strong', { text: c.title }), el('span', { class: 'muted small', text: ` - ${c.week_label}` })),
          el('span', { class: `tag ${c.status === 'open' ? 'tag-brand' : ''}`, text: c.status }))
      );
      box.lastChild.addEventListener('click', () => openBoardModal(c.id));
    }
    if (!list.contests.length) box.append(el('p', { class: 'muted small', text: 'The first contest starts Monday.' }));
  } catch {}
}

init().catch(() => {});
