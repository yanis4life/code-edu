import { requireLogin, renderShell, App, fallbackAvatar } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/messages');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Messages' }),
        el('p', { class: 'page-sub', text: 'Talk to other coders.' }))
    )
  );

  var chatLayout = el('div', { class: 'chat-layout' });
  var threadList = el('div', { class: 'thread-list', id: 'thread-list' });
  var chatPane = el('div', { class: 'chat-pane', id: 'chat-pane' });

  chatLayout.append(threadList, chatPane);
  root.append(chatLayout);

  var backBtn = el('button', { class: 'btn btn-ghost btn-sm chat-head', text: 'Back to threads', onclick: function() {
    threadList.style.display = 'block';
    chatPane.innerHTML = '';
  }});
  chatPane.append(backBtn);

  try {
    var data = await api.get('/messages/threads');
    if (!data.threads || !data.threads.length) {
      threadList.append(el('div', { class: 'muted small', style: { padding: '16px' }, text: 'No messages yet. Start a conversation!' }));
      return;
    }
    data.threads.forEach(function(t) {
      var item = el('div', { class: 'thread-item' },
        el('span', { class: 'avatar-sm', style: { background: 'var(--avatar-bg)' }, text: (t.username || '?')[0].toUpperCase() }),
        el('div', { style: { flex: 1, minWidth: 0 } },
          el('strong', { class: 'small', text: t.username }),
          el('div', { class: 'muted small', style: { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }, text: t.last_message || '' })),
        el('span', { class: 'muted small', text: timeAgo(t.last_message_at || new Date().toISOString()) })
      );
      item.addEventListener('click', function() {
        openThread(t.username, chatPane, threadList, backBtn);
      });
      threadList.append(item);
    });
  } catch (err) {
    threadList.append(el('div', { class: 'muted small', style: { padding: '16px' }, text: 'Could not load messages.' }));
  }
}

async function openThread(username, chatPane, threadList, backBtn) {
  if (window.innerWidth < 768) {
    threadList.style.display = 'none';
  }
  backBtn.style.display = 'block';
  chatPane.innerHTML = '';
  chatPane.append(backBtn);

  var scroll = el('div', { class: 'chat-scroll', id: 'chat-scroll' });
  chatPane.append(scroll);

  var inputBar = el('div', { class: 'chat-input' },
    el('input', { id: 'chat-input-field', type: 'text', placeholder: 'Type a message...' }),
    el('button', { class: 'btn btn-primary btn-sm', text: 'Send', id: 'chat-send-btn' })
  );
  chatPane.append(inputBar);

  try {
    var data = await api.get('/messages/thread/' + encodeURIComponent(username));
    (data.messages || []).forEach(function(m) {
      scroll.append(
        el('div', { class: 'bubble ' + (m.is_me ? 'me' : 'them') },
          el('span', { text: m.content }),
          el('div', { class: 'muted small', style: { fontSize: '0.7rem', marginTop: '4px', opacity: '0.7' }, text: timeAgo(m.created_at) }))
      );
    });
    scroll.scrollTop = scroll.scrollHeight;
  } catch (err) {
    scroll.append(el('p', { class: 'muted small', text: 'Could not load messages.' }));
  }

  qs('#chat-send-btn').addEventListener('click', async function() {
    var input = qs('#chat-input-field');
    var text = input.value.trim();
    if (!text) return;
    try {
      await api.post('/messages', { recipient: username, content: text });
      input.value = '';
      location.reload();
    } catch (err) { toast(err.message, 'error'); }
  });

  qs('#chat-input-field').addEventListener('keydown', function(e) {
    if (e.key === 'Enter') qs('#chat-send-btn').click();
  });
}

init().catch(function() {});