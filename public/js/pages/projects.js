import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, openModal, timeAgo } from '../ui.js';

const LANG_COLORS = {
  javascript: '#f0db4f', python: '#4b8bbe', html: '#e34c26',
  css: '#264de4', sql: '#00758f', php: '#777bb3',
  java: '#f89820', kotlin: '#7f52ff', xml: '#ff6600',
  rust: '#dea584', go: '#00add8', typescript: '#3178c6',
  cpp: '#00599c', csharp: '#178600', ruby: '#cc342d',
  swift: '#f05138', scala: '#dc322f', r: '#198ce7'
};

async function init() {
  await requireLogin();
  renderShell('/projects');
  const root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Projects' }),
        el('p', { class: 'page-sub', text: 'Upload and share your open source projects.' })),
      el('button', { class: 'btn btn-primary', id: 'new-project-btn', text: 'New project' }))
  );
  const tabs = el('div', { class: 'tabs' },
    el('button', { class: 'tab-btn active', 'data-tab': 'browse', text: 'Browse' }),
    el('button', { class: 'tab-btn', 'data-tab': 'mine', text: 'My projects' })
  );
  root.append(tabs);
  const browsePane = el('div', { class: 'tab-pane active', id: 'tab-browse' });
  const minePane = el('div', { class: 'tab-pane', id: 'tab-mine' });
  root.append(browsePane, minePane);

  qsa('.tab-btn', tabs).forEach(btn => {
    btn.addEventListener('click', () => {
      qsa('.tab-btn', tabs).forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      qsa('.tab-pane', root).forEach(p => p.classList.remove('active'));
      const pane = qs(`#tab-${btn.dataset.tab}`, root);
      if (pane) pane.classList.add('active');
    });
  });

  loadProjects('browse', browsePane);
  loadProjects('mine', minePane);

  qs('#new-project-btn').addEventListener('click', showNewProjectModal);
}

async function loadProjects(mode, container) {
  container.innerHTML = '<div class="muted small" style="padding:20px;text-align:center;">Loading...</div>';
  try {
    const data = await api.get(`/projects${mode === 'mine' ? '?mine=1' : ''}`);
    container.innerHTML = '';
    if (!data.projects || !data.projects.length) {
      container.append(el('div', { class: 'muted small', style: { padding: '40px', textAlign: 'center' } },
        el('p', { style: { margin: '0 0 8px' }, text: mode === 'mine' ? 'You have not uploaded any projects yet.' : 'No projects found.' }),
        mode === 'mine' ? el('button', { class: 'btn btn-primary btn-sm', text: 'Upload your first project', onclick: () => showNewProjectModal() }) : null
      ));
      return;
    }
    const grid = el('div', { class: 'grid grid-cards' });
    for (const p of data.projects) {
      grid.append(buildProjectCard(p));
    }
    container.append(grid);
  } catch (err) {
    container.innerHTML = `<div class="muted small" style="padding:20px;text-align:center;">${err.message}</div>`;
  }
}

function buildProjectCard(p) {
  const card = el('div', { class: 'card hoverable', style: { cursor: 'pointer' } });
  card.append(
    el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: '8px' } },
      el('strong', { style: { fontSize: 'var(--text-lg)' }, text: p.title }),
      el('span', { class: `tag ${p.visibility === 'private' ? 'tag-warning' : 'tag-success'}`, text: p.visibility })),
    p.description ? el('p', { class: 'muted small', text: p.description.slice(0, 120) + (p.description.length > 120 ? '...' : '') }) : null,
    el('div', { style: { display: 'flex', gap: '8px', alignItems: 'center', flexWrap: 'wrap', marginTop: '8px' } },
      p.language ? el('span', { class: 'tag tag-brand', text: p.language }) : null,
      el('span', { class: 'muted small', text: `${(p.file_size / 1024).toFixed(1)} KB` }),
      el('span', { class: 'muted small', text: `${p.stars} stars` }),
      el('span', { class: 'muted small', text: `by ${p.author}` }),
      el('span', { class: 'muted small', text: timeAgo(p.created_at) }))
  );
  card.addEventListener('click', () => showProjectDetail(p.id));
  return card;
}

async function showProjectDetail(id) {
  try {
    const data = await api.get(`/projects/${id}`);
    const p = data.project;
    openModal(p.title, (inner, close) => {
      inner.append(
        p.description ? el('p', { class: 'muted small', text: p.description }) : null,
        el('div', { style: { display: 'flex', gap: '8px', flexWrap: 'wrap', marginBottom: '12px' } },
          p.language ? el('span', { class: 'tag tag-brand', text: p.language }) : null,
          el('span', { class: `tag ${p.visibility === 'private' ? 'tag-warning' : 'tag-success'}`, text: p.visibility }),
          el('span', { class: 'muted small', text: `${(p.file_size / 1024).toFixed(1)} KB` }),
          el('span', { class: 'muted small', text: `${p.stars} stars` })),
        p.repo_url ? el('p', { class: 'small' }, el('a', { href: p.repo_url, target: '_blank', rel: 'noopener', text: 'View on GitHub' })) : null,
        el('div', { style: { display: 'flex', gap: '8px', marginTop: '12px' } },
          p.file_key ? el('a', { class: 'btn btn-primary btn-sm', href: `/api/v1/projects/${id}/download`, text: 'Download' }) : null,
          data.can_edit ? el('button', { class: 'btn btn-ghost btn-sm', text: 'Edit', onclick: () => { close(); showEditProjectModal(p); } }) : null,
          data.can_edit ? el('button', { class: 'btn btn-danger btn-sm', text: 'Delete', onclick: async () => { if (confirm('Delete this project?')) { await api.del(`/projects/${id}`); close(); location.reload(); } } }) : null)
      );
    }, { large: true });
  } catch (err) {
    toast(err.message, 'error');
  }
}

function showNewProjectModal() {
  openModal('New project', async (inner, close) => {
    const form = el('form', { style: { display: 'flex', flexDirection: 'column', gap: '12px' } });
    form.append(
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Title' }), el('input', { id: 'proj-title', type: 'text', required: true, placeholder: 'My awesome project' })),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Description' }), el('textarea', { id: 'proj-desc', rows: 3, placeholder: 'What does your project do?' })),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Language' }), el('input', { id: 'proj-lang', type: 'text', placeholder: 'e.g. JavaScript, Python, Rust' })),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Visibility' }), el('select', { id: 'proj-vis' }, el('option', { value: 'public', text: 'Public' }), el('option', { value: 'private', text: 'Private (only me)' }))),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Repository URL (optional)' }), el('input', { id: 'proj-url', type: 'url', placeholder: 'https://github.com/username/repo' })),
      el('button', { class: 'btn btn-primary', type: 'submit', text: 'Create project' })
    );
    form.addEventListener('submit', async e => {
      e.preventDefault();
      const btn = form.querySelector('button[type="submit"]');
      btn.disabled = true;
      try {
        const data = await api.post('/projects', {
          title: qs('#proj-title').value,
          description: qs('#proj-desc').value,
          language: qs('#proj-lang').value,
          visibility: qs('#proj-vis').value,
          repo_url: qs('#proj-url').value
        });
        toast('Project created!', 'success');
        close();
        showUploadModal(data.project_id);
      } catch (err) {
        btn.disabled = false;
        toast(err.message, 'error');
      }
    });
    inner.append(form);
  });
}

function showUploadModal(projectId) {
  openModal('Upload project files', (inner, close) => {
    const input = el('input', { type: 'file', accept: '.zip,.tar,.gz,.tar.gz', style: { marginBottom: '12px' } });
    const status = el('p', { class: 'muted small', text: 'Select a zip or tar archive to upload (max 50MB).' });
    inner.append(status, input);
    input.addEventListener('change', async () => {
      if (!input.files[0]) return;
      const file = input.files[0];
      if (file.size > 50 * 1024 * 1024) {
        toast('File exceeds 50MB limit', 'error');
        return;
      }
      status.textContent = 'Uploading...';
      input.disabled = true;
      try {
        const data = await api.upload(`/projects/${projectId}/upload`, file, file.name, file.type);
        toast('File uploaded!', 'success');
        status.textContent = `Uploaded: ${file.name} (${(file.size / 1024 / 1024).toFixed(2)} MB)`;
        close();
        location.reload();
      } catch (err) {
        status.textContent = err.message;
        input.disabled = false;
      }
    });
  });
}

function showEditProjectModal(p) {
  openModal('Edit project', async (inner, close) => {
    const form = el('form', { style: { display: 'flex', flexDirection: 'column', gap: '12px' } });
    form.append(
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Title' }), el('input', { id: 'edit-title', type: 'text', value: p.title, required: true })),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Description' }), el('textarea', { id: 'edit-desc', rows: 3 }, p.description || '')),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Language' }), el('input', { id: 'edit-lang', type: 'text', value: p.language })),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Visibility' }), el('select', { id: 'edit-vis' }, el('option', { value: 'public', text: 'Public' }), el('option', { value: 'private', text: 'Private' }))),
      el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Repository URL' }), el('input', { id: 'edit-url', type: 'url', value: p.repo_url || '' })),
      el('button', { class: 'btn btn-primary', type: 'submit', text: 'Save changes' })
    );
    qs('#edit-vis').value = p.visibility;
    form.addEventListener('submit', async e => {
      e.preventDefault();
      const btn = form.querySelector('button[type="submit"]');
      btn.disabled = true;
      try {
        await api.put(`/projects/${p.id}`, {
          title: qs('#edit-title').value,
          description: qs('#edit-desc').value,
          language: qs('#edit-lang').value,
          visibility: qs('#edit-vis').value,
          repo_url: qs('#edit-url').value
        });
        toast('Project updated!', 'success');
        close();
        location.reload();
      } catch (err) {
        btn.disabled = false;
        toast(err.message, 'error');
      }
    });
    inner.append(form);
  });
}

init().catch(() => {});