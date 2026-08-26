import { requireLogin, renderShell, App, fallbackAvatar } from '../shell.js';
import { api } from '../api.js';
import { el, qs } from '../ui.js';

let currentScope = 'global';

async function init() {
  await requireLogin();
  renderShell('/leaderboard');
  const root = qs('#page-root');

  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Leaderboard' }),
        el('p', { class: 'page-sub', text: 'Global rankings by XP and streaks.' })))
  );

  const tabs = el('div', { class: 'tabs' });
  const globalBtn = el('button', { class: 'tab-btn active', text: 'Global' });
  const friendsBtn = el('button', { class: 'tab-btn', text: 'Friends' });
  const contestBtn = el('button', { class: 'tab-btn', text: 'Contests' });
  tabs.append(globalBtn, friendsBtn, contestBtn);
  root.append(tabs);

  const xpBtn = el('button', { class: 'btn btn-sm', text: 'By XP' });
  const streakBtn = el('button', { class: 'btn btn-sm', text: 'By streak' });
  let metric = 'xp';
  const metricRow = el('div', { style: { display: 'flex', gap: '8px', margin: '14px 0' } }, xpBtn, streakBtn);
  root.append(metricRow);

  const container = el('div');
  root.append(container);

  function setActive(activeBtn) {
    [globalBtn, friendsBtn, contestBtn].forEach(b => b.classList.remove('active'));
    activeBtn.classList.add('active');
  }

  async function showRanking() {
    container.innerHTML = '';
    try {
      const data = await api.get(`/leaderboard?scope=${currentScope}&metric=${metric}`);
      if (!data.entries.length) {
        container.append(el('p', { class: 'muted', text: currentScope === 'friends' ? 'Add friends to compare scores.' : 'No players yet.' }));
        return;
      }
      container.append(buildTable(data.entries));
    } catch (err) {
      container.append(el('p', { class: 'muted', text: err.message }));
    }
  }

  async function showContests() {
    container.innerHTML = '';
    try {
      const list = await api.get('/contests');
      for (const c of list.contests) {
        const card = el('div', { class: 'card hoverable', style: { marginBottom: '12px', cursor: 'pointer' } },
          el('strong', { text: c.title }),
          el('div', { class: 'muted small', text: `${c.week_label} - ${c.status}` }));
        card.addEventListener('click', () => openContestBoard(c.id));
        container.append(card);
      }
      if (!list.contests.length) container.append(el('p', { class: 'muted', text: 'No contests yet.' }));
    } catch (err) {
      container.append(el('p', { class: 'muted', text: err.message }));
    }
  }

  async function openContestBoard(contestId) {
    container.innerHTML = '';
    try {
      const data = await api.get(`/contests/${contestId}/leaderboard`);
      container.append(el('h3', { text: data.contest.title }));
      if (!data.standings.length) {
        container.append(el('p', { class: 'muted', text: 'Nobody has competed yet.' }));
        return;
      }
      container.append(buildTable(data.standings.map(s => ({
        username: s.username,
        avatar_url: s.avatar_url,
        level: s.level,
        value: s.score
      })), 'Score'));
    } catch (err) {
      container.append(el('p', { class: 'muted', text: err.message }));
    }
  }

  globalBtn.addEventListener('click', () => {
    setActive(globalBtn);
    currentScope = 'global';
    metricRow.style.display = 'flex';
    showRanking();
  });
  friendsBtn.addEventListener('click', () => {
    setActive(friendsBtn);
    currentScope = 'friends';
    metricRow.style.display = 'flex';
    showRanking();
  });
  contestBtn.addEventListener('click', () => {
    setActive(contestBtn);
    metricRow.style.display = 'none';
    showContests();
  });
  xpBtn.addEventListener('click', () => { metric = 'xp'; showRanking(); });
  streakBtn.addEventListener('click', () => { metric = 'streak'; showRanking(); });

  showRanking();
}

function buildTable(entries, valueLabel) {
  const table = el('table', { class: 'data-table' });
  table.append(el('thead', {}, el('tr', {},
    el('th', { text: '#' }),
    el('th', { text: 'Player' }),
    el('th', { text: 'Level' }),
    el('th', { text: valueLabel || (metric === 'xp' ? 'XP' : 'Streak') }))));
  const tbody = el('tbody');
  entries.forEach((entry, i) => {
    tbody.append(
      el('tr', {},
        el('td', { class: 'muted', text: medal(i + 1) }),
        el('td', {},
          el('a', { href: `/profile?u=${encodeURIComponent(entry.username)}`, style: { display: 'flex', gap: '10px', alignItems: 'center', color: 'var(--text)', textDecoration: 'none' } },
            el('img', { class: 'avatar avatar-sm', src: entry.avatar_url || fallbackAvatar(entry.username), alt: '' }),
            el('strong', { text: entry.username }),
            i < 3 && currentScope !== 'friends' ? el('span', { class: 'tag tag-warning', text: ['gold', 'silver', 'bronze'][i] }) : null)),
        el('td', { text: String(entry.level ?? '') }),
        el('td', {}, el('span', { class: 'xp-pill', text: String(entry.xp ?? entry.streak ?? entry.score ?? '') })))
    );
  });
  table.append(tbody);
  return table;
}

function medal(rank) {
  return { 1: '\u2460', 2: '\u2461', 3: '\u2462' }[rank] || String(rank);
}

init().catch(() => {});
