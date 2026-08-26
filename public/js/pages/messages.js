import { requireLogin, renderShell, App, fallbackAvatar } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast } from '../ui.js';

let activeThread = null;

async function init() {
  await requireLogin();
  renderShell('/messages');
  const root = qs('#page-root');

  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Messages' }),
        el('p', { class: 'page-sub', text: 'Private chats with friends and rivals.' })))
  );

  const layout = el('div', { class: 'chat-layout' });
  const threadList = el('div', { class: 'thread-list', id: 'thread-list' });
  const chatPane = el('div', { class: 'chat-pane' });
  const isNarrow = () => matchMedia('(max-width: 760px)').matches;

  const backBtn = el('button', { class: 'btn btn-sm btn-ghost chat-back', text: '< Threads' });
  backBtn.addEventListener('click', () => threadList.classList.remove('hidden'));
  const chatHead = el('div', { class: 'chat-head' }, backBtn);

  chatPane.append(
    chatHead,
    el('div', { class: 'chat-scroll', id: 'chat-scroll' },
      el('p', { class: 'muted', style: { margin: 'auto', textAlign: 'center' }, text: 'Select a conversation or start a new one.' })),
    buildComposer()
  );

  layout.append(threadList, chatPane);
  root.append(layout);

  await loadThreads();
}

function buildComposer() {
  const input = el('input', { type: 'text', placeholder: 'Type a message...', maxlength: '4000' });
  const attachBtn = el('button', { class: 'icon-btn', title: 'Attach file (max 20MB)', text: '\u{1F4CE}' });
  attachBtn.textContent = '\u221F';
  const sendBtn = el('button', { class: 'btn btn-primary btn-sm', text: 'Send' });
  const fileInput = el('input', { type: 'file', style: { display: 'none' }, accept: '.pdf,.txt,.md,.png,.jpg,.jpeg,.webp,.zip,.gz' });
  let pendingAttachment = null;

  fileInput.addEventListener('change', async () => {
    const file = fileInput.files[0];
    if (!file) return;
    if (file.size > 20 * 1024 * 1024) {
      toast('Attachments are limited to 20MB.', 'error');
      return;
    }
    try {
      attachBtn.disabled = true;
      const res = await api.upload('/uploads?kind=attachment', file, file.name, file.type || 'application/octet-stream');
      pendingAttachment = res;
      toast(`Attached ${file.name}`, 'success');
      input.focus();
    } catch (err) {
      toast(err.message, 'error');
    } finally {
      attachBtn.disabled = false;
      fileInput.value = '';
    }
  });
  attachBtn.addEventListener('click', () => fileInput.click());

  async function send() {
    const body = input.value.trim();
    if (!body && !pendingAttachment) return;
    if (!activeThread) {
      toast('Open a conversation first.', 'warning');
      return;
    }
    try {
      sendBtn.disabled = true;
      await api.post('/messages', {
        to: activeThread,
        body: body || '(attachment)',
        attachment_key: pendingAttachment?.key
      });
      input.value = '';
      pendingAttachment = null;
      await loadThreadMessages(activeThread);
      await loadThreads();
    } catch (err) {
      toast(err.message, 'error');
    } finally {
      sendBtn.disabled = false;
    }
  }

  sendBtn.addEventListener('click', send);
  input.addEventListener('keydown', e => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      send();
    }
  });

  const bar = el('div', { class: 'chat-input' });
  bar.append(attachBtn, input, sendBtn, fileInput);
  return bar;
}

async function loadThreads() {
  const list = qs('#thread-list');
  list.innerHTML = '';
  try {
    const data = await api.get('/messages/threads');
    if (!data.threads.length) {
      list.append(el('p', { class: 'muted small', style: { padding: '14px' }, text: 'No conversations yet.' }));
    }
    for (const t of data.threads) {
      const item = el('div', { class: `thread-item${activeThread === t.username ? ' active' : ''}` },
        el('img', { class: 'avatar avatar-sm', src: t.avatar_url || fallbackAvatar(t.username), alt: '' }),
        el('div', { style: { flex: 1, minWidth: 0 } },
          el('strong', { class: 'small' }, t.username, t.unread ? el('span', { class: 'badge-dot', style: { position: 'static', display: 'inline-grid', marginLeft: '8px' }, text: String(t.unread) }) : null),
          el('div', { class: 'muted small', style: { whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }, text: `${t.from_me ? 'You: ' : ''}${t.last_message}` }))
      );
      item.addEventListener('click', () => {
        activeThread = t.username;
        [...list.children].forEach(x => x.classList.remove('active'));
        item.classList.add('active');
        if (isNarrow()) list.classList.add('hidden');
        loadThreadMessages(t.username);
      });
      list.append(item);
    }

    const newChat = el('button', { class: 'btn btn-sm', style: { margin: '12px', width: 'calc(100% - 24px)' }, text: '+ New conversation' });
    newChat.addEventListener('click', () => promptNewConversation());
    list.append(newChat);
  } catch (err) {
    list.append(el('p', { class: 'muted small', style: { padding: '14px' }, text: err.message }));
  }
}

function promptNewConversation() {
  import('../ui.js').then(({ openModal }) => {
    openModal('Start conversation', inner => {
      const usernameInput = el('input', { type: 'text', placeholder: 'Username', maxlength: '24' });
      const goBtn = el('button', { class: 'btn btn-primary', style: { width: '100%', marginTop: '10px' }, text: 'Open chat' });
      goBtn.addEventListener('click', async () => {
        try {
          await api.post('/messages', { to: usernameInput.value.trim(), body: 'Hi!' });
          activeThread = usernameInput.value.trim();
          await loadThreads();
          await loadThreadMessages(activeThread);
          document.querySelector('.modal-backdrop')?.remove();
        } catch (err) {
          toast(err.message, 'error');
        }
      });
      inner.append(usernameInput, goBtn);
    });
  });
}

async function loadThreadMessages(username) {
  const scroll = qs('#chat-scroll');
  try {
    const data = await api.get(`/messages/thread/${encodeURIComponent(username)}`);
    scroll.innerHTML = '';
    scroll.append(el('h3', { class: 'small muted', style: { textAlign: 'center' }, text: data.with.username }));
    for (const m of data.messages) {
      scroll.append(
        el('div', { class: `bubble ${m.from_me ? 'me' : 'them'}` },
          m.body,
          m.attachment_url ? el('a', { href: m.attachment_url, target: '_blank', rel: 'noopener', style: { display: 'block', fontSize: '13px' }, text: `[attachment] ${m.attachment_name || 'download'}` }) : null)
      );
    }
    scroll.scrollTop = scroll.scrollHeight;
  } catch (err) {
    toast(err.message, 'error');
  }
}

init().catch(() => {});
