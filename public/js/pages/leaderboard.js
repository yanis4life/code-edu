import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { userName, el, qs, toast, timeAgo } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/leaderboard');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Leaderboard' }),
        el('p', { class: 'page-sub', text: 'Top coders ranked by XP. Climb the ranks.' }))
    )
  );

  var tableWrap = el('div', { style: { overflowX: 'auto' } });
  var table = el('table', { class: 'data-table' });
  var thead = el('thead');
  thead.innerHTML = '<tr><th>Rank</th><th>User</th><th>XP</th><th>Level</th><th>Streak</th><th>Joined</th></tr>';
  table.append(thead);
  var tbody = el('tbody');
  table.append(tbody);
  tableWrap.append(table);
  root.append(tableWrap);

  try {
    var data = await api.get('/leaderboard');
    data.entries.forEach(function(entry, i) {
      var rank = i + 1;
      var tr = el('tr');
      var rankDisplay = rank <= 3 ? el('span', { class: 'tag tag-brand', text: '#' + rank }) : el('span', { text: '#' + rank });
      tr.append(
        el('td', {}, el('strong', { text: '#' + rank })),
        el('td', {},
          el('div', { class: 'flex items-center gap-2' },
            el('span', { class: 'avatar-sm', style: { background: 'var(--avatar-bg)' }, text: (entry.username || '?')[0].toUpperCase() }),
            el('strong', {}, userName(entry)))),
        el('td', {}, el('span', { class: 'mono', text: entry.xp.toLocaleString() })),
        el('td', { text: String(entry.level || 0) }),
        el('td', {}, el('span', { class: 'streak-flame', text: String(entry.streak || 0) + ' days' })),
        el('td', { class: 'muted small', text: timeAgo(entry.created_at || new Date().toISOString()) })
      );
      tbody.append(tr);
    });
  } catch (err) {
    tbody.append(el('tr', {}, el('td', { colspan: '6', class: 'muted small text-center', text: 'Could not load leaderboard.' })));
  }
}

init().catch(function() {});