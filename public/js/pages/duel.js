import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/duel');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Duels' }),
        el('p', { class: 'page-sub', text: 'Challenge friends to real-time coding battles.' }))
    )
  );

  var mainGrid = el('div', { class: 'grid', style: { gridTemplateColumns: 'minmax(0, 1fr) minmax(280px, 340px)' } });
  if (window.innerWidth < 980) mainGrid.style.gridTemplateColumns = '1fr';

  var left = el('div');
  var right = el('div');

  var createCard = el('div', { class: 'card' },
    el('h3', { text: 'Start a duel' }),
    el('p', { class: 'muted small', text: 'Challenge another user to a coding duel. Both players solve the same challenge.' }),
    el('div', { class: 'field' },
      el('label', { class: 'field-label', text: 'Opponent username' }),
      el('input', { id: 'duel-opponent', type: 'text', placeholder: 'Enter username...' })),
    el('button', { class: 'btn btn-primary', id: 'duel-create-btn', text: 'Challenge' })
  );
  left.append(createCard);

  var historyCard = el('div', { class: 'card' },
    el('h3', { text: 'Duel history' }),
    el('div', { id: 'duel-history', style: { marginTop: '12px' } }, el('p', { class: 'muted small', text: 'Loading...' }))
  );
  left.append(historyCard);

  right.append(
    el('div', { class: 'card' },
      el('h3', { text: 'How it works' }),
      el('p', { class: 'muted small', text: 'You and your opponent receive the same coding challenge. The first to solve it correctly wins. XP is awarded based on speed and accuracy.' }),
      el('div', { class: 'tag tag-brand', style: { display: 'inline-block' }, text: 'Coming soon' }))
  );

  mainGrid.append(left, right);
  root.append(mainGrid);

  qs('#duel-create-btn').addEventListener('click', async function() {
    var opponent = qs('#duel-opponent').value.trim();
    if (!opponent) { toast('Enter an opponent username.', 'warning'); return; }
    try {
      var data = await api.post('/duels', { opponent: opponent });
      toast('Duel created!', 'success');
      location.href = '/duel?id=' + data.duel_id;
    } catch (err) { toast(err.message, 'error'); }
  });

  try {
    var history = await api.get('/duels/history');
    var histContainer = qs('#duel-history');
    histContainer.innerHTML = '';
    if (!history.duels || !history.duels.length) {
      histContainer.append(el('p', { class: 'muted small', text: 'No duels yet. Challenge someone!' }));
    } else {
      history.duels.forEach(function(d) {
        histContainer.append(
          el('div', { class: 'flex items-center justify-between', style: { padding: '8px 0', borderBottom: '1px solid var(--ln)' } },
            el('div', {},
              el('strong', { class: 'small', text: 'vs ' + d.opponent }),
              el('span', { class: 'muted small', style: { marginLeft: '8px' }, text: timeAgo(d.created_at) })),
            el('span', { class: 'tag ' + (d.won ? 'tag-success' : 'tag-danger'), text: d.won ? 'Won' : 'Lost' }))
        );
      });
    }
  } catch (err) {
    qs('#duel-history').innerHTML = '';
    qs('#duel-history').append(el('p', { class: 'muted small', text: 'Could not load history.' }));
  }
}

init().catch(function() {});