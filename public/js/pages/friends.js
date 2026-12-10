import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/friends');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Friends' }),
        el('p', { class: 'page-sub', text: 'Connect with other coders.' }))
    )
  );

  var tabs = el('div', { class: 'tabs' });
  var tabDefs = [
    { id: 'friends', label: 'My friends' },
    { id: 'requests', label: 'Requests' },
    { id: 'add', label: 'Add friend' }
  ];
  var panes = {};

  tabDefs.forEach(function(def) {
    var btn = el('button', { class: 'tab-btn' + (def.id === 'friends' ? ' active' : ''), text: def.label });
    tabs.append(btn);
  });
  root.append(tabs);

  panes.friends = el('div', { class: 'tab-pane active', id: 'friends-pane' });
  panes.requests = el('div', { class: 'tab-pane', id: 'requests-pane' });
  panes.add = el('div', { class: 'tab-pane', id: 'add-pane' },
    el('div', { class: 'card' },
      el('h3', { text: 'Send a friend request' }),
      el('div', { class: 'field' },
        el('label', { class: 'field-label', text: 'Username' }),
        el('input', { id: 'friend-username', type: 'text', placeholder: 'Enter username...' })),
      el('button', { class: 'btn btn-primary', id: 'send-request-btn', text: 'Send request' }))
  );
  root.append(panes.friends, panes.requests, panes.add);

  var tabBtns = [].slice.call(tabs.children);
  tabBtns.forEach(function(btn, i) {
    btn.addEventListener('click', function() {
      tabBtns.forEach(function(b) { b.classList.remove('active'); });
      btn.classList.add('active');
      Object.keys(panes).forEach(function(k) { panes[k].classList.remove('active'); });
      panes[tabDefs[i].id].classList.add('active');
    });
  });

  qs('#send-request-btn').addEventListener('click', async function() {
    var username = qs('#friend-username').value.trim();
    if (!username) { toast('Enter a username.', 'warning'); return; }
    try {
      await api.post('/friends/requests', { username: username });
      toast('Friend request sent!', 'success');
      qs('#friend-username').value = '';
    } catch (err) { toast(err.message, 'error'); }
  });

  loadFriends();
  loadRequests();
}

async function loadFriends() {
  var pane = qs('#friends-pane');
  try {
    var data = await api.get('/friends');
    if (!data.friends || !data.friends.length) {
      pane.append(el('p', { class: 'muted small', text: 'No friends yet. Add some!' }));
      return;
    }
    data.friends.forEach(function(f) {
      pane.append(
        el('div', { class: 'card', style: { marginBottom: '8px' } },
          el('div', { class: 'flex items-center justify-between' },
            el('div', { class: 'flex items-center gap-2' },
              el('span', { class: 'avatar-sm', style: { background: 'var(--avatar-bg)' }, text: (f.username || '?')[0].toUpperCase() }),
              el('strong', { text: f.username }),
              el('span', { class: 'muted small', text: 'Level ' + f.level + ' · ' + f.streak + ' day streak' })),
            el('button', { class: 'btn btn-ghost btn-sm', text: 'Remove', onclick: async function() {
              try { await api.del('/friends/' + encodeURIComponent(f.username)); toast('Removed.', 'info'); location.reload(); } catch (err) { toast(err.message, 'error'); }
            }}))
        )
      );
    });
  } catch (err) {
    pane.append(el('p', { class: 'muted small', text: 'Could not load friends.' }));
  }
}

async function loadRequests() {
  var pane = qs('#requests-pane');
  try {
    var data = await api.get('/friends/requests');
    (data.outgoing || []).forEach(function(r) { pane.append(el('p', { class: 'muted small', text: 'Request sent to ' + r.username })); });
    if (!data.incoming || !data.incoming.length) {
      pane.append(el('p', { class: 'muted small', text: 'No pending requests.' }));
      return;
    }
    data.incoming.forEach(function(r) {
      pane.append(
        el('div', { class: 'card', style: { marginBottom: '8px' } },
          el('div', { class: 'flex items-center justify-between' },
            el('strong', { text: r.username }),
            el('div', { class: 'flex gap-2' },
              el('button', { class: 'btn btn-sm btn-primary', text: 'Accept', onclick: async function() {
                try { await api.post('/friends/requests/' + r.id + '/accept'); toast('Accepted!', 'success'); location.reload(); } catch (err) { toast(err.message, 'error'); }
              }}),
              el('button', { class: 'btn btn-sm btn-ghost', text: 'Decline', onclick: async function() {
                try { await api.post('/friends/requests/' + r.id + '/decline'); toast('Declined.', 'info'); location.reload(); } catch (err) { toast(err.message, 'error'); }
              }}))
          )
        )
      );
    });
  } catch (err) {
    pane.append(el('p', { class: 'muted small', text: 'Could not load requests.' }));
  }
}

init().catch(function() {});