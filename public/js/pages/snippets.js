import { requireLogin, renderShell, App, fallbackAvatar } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo, openModal } from '../ui.js';
import { highlight } from '../highlight.js';

let filterLang = '';
let sortMode = 'recent';
let mineOnly = false;

async function init() {
  await requireLogin();
  renderShell('/snippets');
  const root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Snippet library' }),
        el('p', { class: 'page-sub', text: 'Save, share and rate solutions.' })),
      el('button', { class: 'btn btn-primary', text: 'New snippet' })
    )
  );
  qs('.page-head .btn').addEventListener('click', () => openEditor());

  const controls = el('div', { style: { display: 'flex', gap: '10px', flexWrap: 'wrap', marginBottom: '18px' } });
  const langSel = el('select', { style: { maxWidth: '180px' } });
  langSel.append(el('option', { value: '', text: 'All languages' }));
  for (const l of App.languages) langSel.append(el('option', { value: l.slug, text: l.name }));
  langSel.addEventListener('change', () => { filterLang = langSel.value; load(); });

  const sortSel = el('select', { style: { maxWidth: '150px' } });
  sortSel.append(el('option', { value: 'recent', text: 'Most recent' }), el('option', { value: 'top', text: 'Top rated' }));
  sortSel.addEventListener('change', () => { sortMode = sortSel.value; load(); });

  const mineBtn = el('button', { class: 'btn btn-sm', text: 'My snippets' });
  mineBtn.addEventListener('click', () => {
    mineOnly = !mineOnly;
    mineBtn.classList.toggle('btn-primary', mineOnly);
    load();
  });
  controls.append(langSel, sortSel, mineBtn);
  root.append(controls);

  root.append(el('div', { class: 'grid grid-cards', id: 'snippet-grid' }));
  await load();

  if (location.hash.startsWith('#snippet-')) {
    openDetail(Number(location.hash.replace('#snippet-', '')));
  }
}

async function load() {
  const grid = qs('#snippet-grid');
  if (!grid) return;
  grid.innerHTML = '';
  try {
    const query = new URLSearchParams();
    if (filterLang) query.set('language', filterLang);
    query.set('sort', sortMode);
    if (mineOnly) query.set('mine', '1');
    const data = await api.get(`/snippets?${query}`);
    if (!data.snippets.length) {
      grid.append(el('p', { class: 'muted', style: { gridColumn: '1/-1' }, text: 'Nothing here yet. Be the first to publish!' }));
      return;
    }
    for (const s of data.snippets) {
      grid.append(buildCard(s));
    }
  } catch (err) {
    toast(err.message, 'error');
  }
}

function buildCard(s) {
  const card = el('div', { class: 'card hoverable', style: { cursor: 'pointer' } });
  card.append(
    el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'center' } },
      el('strong', {}, s.title),
      el('span', { class: `tag tag-brand`, text: s.language })),
    el('p', { class: 'muted small' },
      el('img', { class: 'avatar avatar-sm', style: { verticalAlign: 'middle', marginRight: '6px' }, src: s.author_avatar || fallbackAvatar(s.author), alt: '' }),
      `by ${s.author} - ${timeAgo(s.created_at)}`,
      s.avg_rating ? el('span', { class: 'tag tag-warning', style: { marginLeft: '8px' }, text: `${s.avg_rating}` }) : null)
  );
  card.addEventListener('click', () => openDetail(s.id));
  return card;
}

async function openDetail(id) {
  let data;
  try {
    data = await api.get(`/snippets/${id}`);
  } catch (err) {
    toast(err.message, 'error');
    return;
  }
  const s = data.snippet;
  window.__openSnippetId = id;
  openModal(s.title, (inner, close, modalEl) => {
    inner.append(
      el('p', { class: 'muted small' },
        el('img', { class: 'avatar avatar-sm', src: data.author.avatar_url || fallbackAvatar(data.author.username), alt: '', style: { verticalAlign: 'middle', marginRight: '6px' } }),
        `by ${data.author.username} - ${s.rating_count ? `${s.avg_rating} avg from ${s.rating_count} ratings` : 'unrated'} ${s.is_public ? '' : '- private'}`)
    );

    const codeBlock = el('div', { class: 'code-sample' });
    codeBlock.innerHTML = highlight(s.content, s.language);
    inner.append(codeBlock);

    const actionsRow = el('div', { style: { display: 'flex', gap: '8px', flexWrap: 'wrap', margin: '12px 0' } });
    const rateSel = el('select', { style: { maxWidth: '140px' } });
    rateSel.append(el('option', { value: '', text: 'Rate...' }));
    for (let i = 5; i >= 1; i--) rateSel.append(el('option', { value: String(i), text: `${i} star${i > 1 ? 's' : ''}` }));
    rateSel.value = data.my_rating ? String(data.my_rating) : '';
    rateSel.addEventListener('change', async () => {
      if (!rateSel.value) return;
      try {
        const res = await api.post(`/snippets/${id}/rate`, { rating: Number(rateSel.value) });
        toast(`Rated. Average is now ${res.average}`, 'success');
      } catch (err) {
        toast(err.message, 'error');
      }
    });
    actionsRow.append(rateSel);

    if (data.can_edit) {
      const delBtn = el('button', { class: 'btn btn-danger btn-sm', text: 'Delete' });
      delBtn.addEventListener('click', async () => {
        try {
          await api.del(`/snippets/${id}`);
          toast('Snippet deleted', 'info');
          close();
          load();
        } catch (err) {
          toast(err.message, 'error');
        }
      });
      actionsRow.append(delBtn);
    }
    inner.append(actionsRow);

    const commentsHead = el('h4', { text: 'Comments' });
    const commentsBox = el('div');
    const commentInput = el('textarea', { rows: 2, placeholder: 'Share feedback...', maxlength: '2000' });
    const commentBtn = el('button', { class: 'btn btn-sm btn-primary', style: { marginTop: '6px' }, text: 'Comment' });
    commentBtn.addEventListener('click', async () => {
      if (!commentInput.value.trim()) return;
      try {
        await api.post(`/snippets/${id}/comments`, { body: commentInput.value.trim() });
        commentInput.value = '';
        await fillComments(commentsBox);
      } catch (err) {
        toast(err.message, 'error');
      }
    });
    inner.append(commentsHead, commentsBox, commentInput, commentBtn);
    fillComments(commentsBox, id);
  }, { large: true });
}

async function fillComments(box, snippetId) {
  box.innerHTML = '';
  try {
    const comments = await api.get(`/snippets/${snippetId}/comments`);
    if (!comments.comments.length) {
      box.append(el('p', { class: 'muted small', text: 'No comments yet.' }));
    }
    for (const c of comments.comments) {
      box.append(
        el('div', { class: 'notif-item' },
          el('strong', { class: 'small', text: c.username }),
          el('div', { class: 'small', text: c.body }),
          el('div', { class: 'notif-time', text: timeAgo(c.created_at) }))
      );
    }
  } catch {}
}

function currentOpenId() {
  return window.__openSnippetId;
}

init().catch(() => {});

async function openEditor() {
  openModal('New snippet', (inner, close) => {
    const title = el('input', { type: 'text', placeholder: 'Snippet title', maxlength: '120' });
    const langSel = el('select');
    for (const l of App.languages) langSel.append(el('option', { value: l.slug, text: l.name }));
    const content = el('textarea', { rows: 12, placeholder: 'Paste your code here...', spellcheck: false, style: { fontFamily: 'var(--font-mono)' } });
    const publicCheck = el('input', { type: 'checkbox', checked: true, style: { width: 'auto' } });
    const saveBtn = el('button', { class: 'btn btn-primary', style: { width: '100%' }, text: 'Save snippet' });
    saveBtn.addEventListener('click', async () => {
      if (title.value.trim().length < 3 || !content.value.trim()) {
        toast('Give it a title and some code.', 'warning');
        return;
      }
      saveBtn.disabled = true;
      try {
        await api.post('/snippets', {
          title: title.value.trim(),
          language: langSel.value,
          content: content.value,
          is_public: publicCheck.checked
        });
        toast('Snippet saved to library', 'success');
        close();
        load();
      } catch (err) {
        saveBtn.disabled = false;
        toast(err.message, 'error');
      }
    });
    inner.append(
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Title' }), title),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Language' }), langSel),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Code' }), content),
      el('div', { class: 'field' }, el('label', { class: 'field-label' }, publicCheck, ' Publicly visible'), ),
      saveBtn
    );
  }, { large: true });
}
