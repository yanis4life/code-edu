import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { userName, el, qs, toast, timeAgo, openModal } from '../ui.js';
import { highlight } from '../highlight.js';

async function viewSnippet(id) {
  const data = await api.get('/snippets/' + id);
  const snippet = data.snippet;
  openModal(snippet.title, function(inner) {
    const code = el('pre', { class: 'code-sample', id: 'snippet-content' });
    code.innerHTML = highlight(snippet.content, snippet.language);
    inner.append(el('p', { class: 'muted small', }, userName(data.author), ' · ' + snippet.language), code);
    if (snippet.is_public) {
      const rating = el('select', { 'aria-label': 'Rating' }, [1, 2, 3, 4, 5].map(value => el('option', { value, text: value + ' / 5' })));
      rating.value = String(data.my_rating || 5);
      inner.append(el('div', { class: 'field' }, el('label', { text: 'Your rating' }), rating), el('button', { class: 'btn btn-secondary', text: 'Save rating', onclick: async () => {
        try { await api.post('/snippets/' + id + '/rate', { rating: Number(rating.value) }); toast('Rating saved.', 'success'); }
        catch (error) { toast(error.message, 'error'); }
      } }));
    }
    const comments = el('div', { 'aria-live': 'polite' });
    const body = el('textarea', { rows: 2, maxLength: 2000, 'aria-label': 'Comment' });
    inner.append(el('h3', { text: 'Comments' }), comments, el('div', { class: 'field' }, body), el('button', { class: 'btn btn-primary', text: 'Post comment', onclick: async () => {
      try {
        await api.post('/snippets/' + id + '/comments', { body: body.value });
        body.value = '';
        await loadComments();
      } catch (error) { toast(error.message, 'error'); }
    } }));
    async function loadComments() {
      const result = await api.get('/snippets/' + id + '/comments');
      comments.replaceChildren(...result.comments.map(comment => el('p', {}, el('strong', {}, userName(comment), ': '), el('span', { text: comment.body }))));
      if (!result.comments.length) comments.append(el('p', { class: 'muted small', text: 'No comments yet.' }));
    }
    loadComments().catch(error => toast(error.message, 'error'));
  }, { large: true });
}

async function init() {
  await requireLogin();
  renderShell('/snippets');
  const root = qs('#page-root');
  const list = el('div', { id: 'snippets-list', class: 'grid grid-cards' });
  root.append(el('div', { class: 'page-head' }, el('div', {},
    el('h1', { class: 'page-title', text: 'Snippets' }),
    el('p', { class: 'page-sub', text: 'Save code, read community examples and share feedback.' })),
    el('button', { class: 'btn btn-primary', id: 'create-snippet-btn', text: 'New snippet', onclick: () => {
      openModal('Create snippet', (inner, close) => {
        const title = el('input', { id: 'snippet-title', required: true, minLength: 3, maxLength: 120 });
        const language = el('select', { id: 'snippet-lang' }, App.languages.map(item => el('option', { value: item.slug, text: item.name })));
        const code = el('textarea', { id: 'snippet-code', rows: 10, required: true, spellcheck: false });
        const form = el('form', {},
          el('div', { class: 'field' }, el('label', { for: 'snippet-title', text: 'Title' }), title),
          el('div', { class: 'field' }, el('label', { for: 'snippet-lang', text: 'Language' }), language),
          el('div', { class: 'field' }, el('label', { for: 'snippet-code', text: 'Code' }), code),
          el('button', { type: 'submit', class: 'btn btn-primary', text: 'Save snippet' }));
        form.addEventListener('submit', async event => {
          event.preventDefault();
          try {
            await api.post('/snippets', { title: title.value, language: language.value, content: code.value });
            close();
            await load();
          } catch (error) { toast(error.message, 'error'); }
        });
        inner.append(form);
      }, { large: true });
    } })), list);
  async function load() {
    const data = await api.get('/snippets');
    list.replaceChildren();
    data.snippets.forEach(snippet => list.append(el('article', { class: 'card' },
      el('h2', { text: snippet.title }),
      el('p', { class: 'muted small' }, snippet.language + ' · ' + snippet.size + ' characters · by ', userName({ username: snippet.author, role: snippet.role })),
      el('p', { class: 'small', text: 'Rating: ' + (snippet.avg_rating ?? 'Unrated') + ' · ' + timeAgo(snippet.created_at) }),
      el('button', { class: 'btn btn-secondary', text: 'Read code', onclick: () => viewSnippet(snippet.id).catch(error => toast(error.message, 'error')) }))));
    if (!data.snippets.length) list.append(el('p', { class: 'muted small', text: 'No snippets yet. Save your first piece of code.' }));
  }
  await load();
}

init().catch(error => toast(error.message, 'error'));
