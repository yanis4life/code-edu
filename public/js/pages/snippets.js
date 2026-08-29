import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo, openModal } from '../ui.js';
import { highlight } from '../highlight.js';

async function init() {
  await requireLogin();
  renderShell('/snippets');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Snippets' }),
        el('p', { class: 'page-sub', text: 'Save and share code snippets.' })),
      el('button', { class: 'btn btn-primary', id: 'create-snippet-btn', text: 'New snippet' }))
  );

  var mainGrid = el('div', { class: 'grid', style: { gridTemplateColumns: 'minmax(0, 1fr) minmax(260px, 340px)' } });
  if (window.innerWidth < 980) mainGrid.style.gridTemplateColumns = '1fr';

  var left = el('div', { id: 'snippets-list' });
  var right = el('div');

  right.append(
    el('div', { class: 'card' },
      el('h3', { text: 'Community snippets' }),
      el('p', { class: 'muted small', text: 'Browse, rate, and comment on code snippets shared by the community.' }))
  );

  mainGrid.append(left, right);
  root.append(mainGrid);

  qs('#create-snippet-btn').addEventListener('click', function() {
    openModal('Create snippet', function(inner, close) {
      inner.append(
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Title' }),
          el('input', { id: 'snippet-title', type: 'text', placeholder: 'My snippet' })),
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Language' }),
          el('select', { id: 'snippet-lang' },
            App.languages.map(function(l) { return el('option', { value: l.slug, text: l.name }); }))),
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Code' }),
          el('textarea', { id: 'snippet-code', rows: 10, placeholder: 'Paste your code here...' })),
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Description (optional)' }),
          el('textarea', { id: 'snippet-desc', rows: 2, placeholder: 'What does this snippet do?' })),
        el('button', { class: 'btn btn-primary', text: 'Save snippet', onclick: async function() {
          try {
            var data = await api.post('/snippets', {
              title: qs('#snippet-title').value,
              language: qs('#snippet-lang').value,
              code: qs('#snippet-code').value,
              description: qs('#snippet-desc').value
            });
            toast('Snippet created!', 'success');
            close();
            location.reload();
          } catch (err) { toast(err.message, 'error'); }
        }})
      );
    }, { large: true });
  });

  try {
    var data = await api.get('/snippets');
    var list = qs('#snippets-list');
    if (!data.snippets || !data.snippets.length) {
      list.append(el('p', { class: 'muted small', text: 'No snippets yet. Create the first one!' }));
      return;
    }
    data.snippets.forEach(function(s) {
      var card = el('div', { class: 'card', style: { marginBottom: '12px' } },
        el('div', { class: 'flex items-center justify-between' },
          el('h3', { style: { fontSize: 'var(--text-lg)', marginBottom: '4px' }, text: s.title }),
          el('span', { class: 'tag tag-brand', text: s.language })),
        s.description ? el('p', { class: 'muted small', text: s.description }) : null,
        el('div', { class: 'code-sample small', style: { maxHeight: '120px', overflow: 'hidden', marginBottom: '8px' } }),
        el('div', { class: 'flex items-center justify-between small muted' },
          el('span', { text: 'by ' + s.author + ' - ' + timeAgo(s.created_at) }),
          el('div', { class: 'flex gap-2' },
            el('span', { text: 'Rating: ' + (s.rating || 0) })))
      );
      card.querySelector('.code-sample').innerHTML = highlight(s.code, s.language);
      card.addEventListener('click', function() {
        openModal(s.title, function(inner) {
          inner.append(
            el('p', { class: 'muted small', text: 'by ' + s.author + ' - ' + s.language }),
            s.description ? el('p', { class: 'small', text: s.description }) : null,
            el('div', { class: 'code-sample' })
          );
          inner.querySelector('.code-sample').innerHTML = highlight(s.code, s.language);
        }, { large: true });
      });
      list.append(card);
    });
  } catch (err) {
    qs('#snippets-list').append(el('p', { class: 'muted small', text: 'Could not load snippets.' }));
  }
}

init().catch(function() {});