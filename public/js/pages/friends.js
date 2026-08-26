import { requireLogin, renderShell, fallbackAvatar } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, openModal } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/friends');
  const root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Friends' }),
        el('p', { class: 'page-sub', text: 'Compare progress and challenge each other.' })),
      el('button', { class: 'btn btn-primary', id: 'add-btn', text: 'Add friend' }))
  );

  const grid = el('div', { class: 'grid', style: { gridTemplateColumns: 'repeat(auto-fit,minmax(300px,1fr))' } });
  const friendsCard = el('div', { class: 'card' }, el('h3', {}, 'Friends ', el('span', { class: 'muted small', id: 'friends-count' })));
  const requestsCard = el('div', { class: 'card' }, el('h3', { text: 'Requests' }));
  grid.append(friendsCard, requestsCard);
  root.append(grid);

  qs('#add-btn').addEventListener('click', () => {
    openModal('Add a friend', inner => {
      const usernameInput = el('input', { type: 'text', placeholder: 'Username', maxlength: '24' });
      const sendBtn = el('button', { class: 'btn btn-primary', style: { width: '100%', marginTop: '10px' }, text: 'Send request' });
      sendBtn.addEventListener('click', async () => {
        try {
          await api.post('/friends/requests', { username: usernameInput.value.trim() });
          toast('Request sent', 'success');
          document.querySelector('.modal-backdrop.open')?.classList.remove('open');
          setTimeout(() => document.querySelector('.modal-backdrop')?.remove(), 200);
          init();
        } catch (err) {
          toast(err.message, 'error');
        }
      });
      inner.append(usernameInput, sendBtn);
    });
  });

  await fillFriends(friendsCard);
  await fillRequests(requestsCard);
}

async function fillFriends(card) {
  card.querySelectorAll('.friend-row').forEach(r => r.remove());
  try {
    const data = await api.get('/friends');
    qs('#friends-count').textContent = `(${data.friends.length})`;
    if (!data.friends.length) {
      card.append(el('p', { class: 'muted small friend-row', text: 'No friends yet. Add someone above.' }));
    }
    for (const f of data.friends) {
      const row = el('div', { class: 'friend-row', style: { display: 'flex', alignItems: 'center', gap: '10px', padding: '10px 0', borderBottom: '1px solid var(--border)' } },
        el('img', { class: 'avatar avatar-sm', src: f.avatar_url || fallbackAvatar(f.username), alt: '' }),
        el('div', { style: { flex: 1 } },
          el('a', { href: `/profile?u=${encodeURIComponent(f.username)}`, text: f.username, style: { fontWeight: '700' } }),
          el('div', { class: 'muted small', text: `Level ${f.level} - ${f.streak}d streak` }),
          f.active_today ? el('span', { class: 'tag tag-success', text: 'active today' }) : el('span', { class: 'tag', text: 'away' })),
        messageLink(f.username),
        removeButton(f.username)
      );
      card.append(row);
    }
  } catch (err) {
    card.append(el('p', { class: 'muted small friend-row', text: err.message }));
  }
}

function messageLink(username) {
  return el('a', { class: 'btn btn-ghost btn-sm', href: '/messages', title: 'Message', text: 'Message' });
}

function removeButton(username) {
  const btn = el('button', { class: 'btn btn-danger btn-sm', text: 'Remove' });
  btn.addEventListener('click', async () => {
    try {
      await api.del(`/friends/${username}`);
      toast('Removed', 'info');
      init();
    } catch (err) {
      toast(err.message, 'error');
    }
  });
  return btn;
}

async function fillRequests(card) {
  try {
    const data = await api.get('/friends/requests');
    if (!data.incoming.length && !data.outgoing.length) {
      card.append(el('p', { class: 'muted small', text: 'No pending requests.' }));
    }
    for (const r of data.incoming) {
      const row = el('div', { style: { display: 'flex', alignItems: 'center', gap: '8px', padding: '8px 0', borderBottom: '1px solid var(--border)' } },
        el('img', { class: 'avatar avatar-sm', src: r.avatar_url || fallbackAvatar(r.username), alt: '' }),
        el('span', { style: { flex: 1 }, text: r.username }),
        acceptButton(r.id),
        declineButton(r.id));
      card.append(row);
    }
    if (data.outgoing.length) {
      card.append(el('div', { class: 'side-section', style: { marginTop: '14px' }, text: 'Sent by you' }));
      for (const r of data.outgoing) {
        card.append(
          el('div', { style: { display: 'flex', justifyContent: 'space-between', padding: '6px 0' } },
            el('span', { class: 'small', text: r.username }),
            el('span', { class: 'tag', text: 'awaiting reply' }))
        );
      }
    }
  } catch {}
}

function acceptButton(id) {
  const btn = el('button', { class: 'btn btn-primary btn-sm', text: 'Accept' });
  btn.addEventListener('click', () => respond(id, 'accept'));
  return btn;
}

function declineButton(id) {
  const btn = el('button', { class: 'btn btn-danger btn-sm', text: 'Decline' });
  btn.addEventListener('click', () => respond(id, 'decline'));
  return btn;
}

async function respond(id, action) {
  try {
    await api.post(`/friends/requests/${id}/${action}`);
    toast(action === 'accept' ? 'Friend added' : 'Declined', 'success');
    init();
  } catch (err) {
    toast(err.message, 'error');
  }
}

init().catch(() => {});
