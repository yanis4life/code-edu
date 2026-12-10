import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { userName, el, qs, toast, timeAgo, openModal } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/projects');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Projects' }),
        el('p', { class: 'page-sub', text: 'Build and showcase your coding projects.' })),
      el('button', { class: 'btn btn-primary', id: 'create-project-btn', text: 'New project' }))
  );

  var projectsGrid = el('div', { class: 'grid grid-cards', id: 'projects-grid' });
  root.append(projectsGrid);

  qs('#create-project-btn').addEventListener('click', function() {
    openModal('Create project', function(inner, close) {
      inner.append(
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Project name' }),
          el('input', { id: 'project-name', type: 'text', placeholder: 'My awesome project' })),
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Description' }),
          el('textarea', { id: 'project-desc', rows: 3, placeholder: 'What does this project do?' })),
        el('div', { class: 'field' },
          el('label', { class: 'field-label', text: 'Language' }),
          el('select', { id: 'project-lang' },
            App.languages.map(function(l) { return el('option', { value: l.slug, text: l.name }); }))),
        el('button', { class: 'btn btn-primary', text: 'Create project', onclick: async function() {
          try {
            var data = await api.post('/projects', {
              title: qs('#project-name').value,
              description: qs('#project-desc').value,
              language: qs('#project-lang').value
            });
            toast('Project created!', 'success');
            close();
            location.reload();
          } catch (err) { toast(err.message, 'error'); }
        }})
      );
    });
  });

  try {
    var data = await api.get('/projects');
    var grid = qs('#projects-grid');
    if (!data.projects || !data.projects.length) {
      grid.append(el('p', { class: 'muted small', text: 'No projects yet. Create your first one!' }));
      return;
    }
    data.projects.forEach(function(p) {
      var card = el('a', { class: 'card hoverable', href: '/projects?id=' + p.id, style: { textDecoration: 'none', color: 'inherit' } },
        el('div', { class: 'flex items-center gap-2', style: { marginBottom: '8px' } },
          el('span', { class: 'tag tag-brand', text: p.language }),
          el('span', { class: 'muted small' }, 'by ', userName({ username: p.author, role: p.role }))),
        el('h3', { style: { fontSize: 'var(--text-lg)' }, text: p.title }),
        p.description ? el('p', { class: 'muted small', text: p.description }) : null,
        el('div', { class: 'flex items-center gap-3 small muted', style: { marginTop: '8px' } },
          el('span', { text: 'Stars: ' + (p.stars || 0) }),
          el('span', { text: timeAgo(p.created_at) }))
      );
      grid.append(card);
    });
  } catch (err) {
    qs('#projects-grid').append(el('p', { class: 'muted small', text: 'Could not load projects.' }));
  }
}

init().catch(function() {});