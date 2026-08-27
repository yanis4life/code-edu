import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, openModal, timeAgo } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/projects');
  const root = qs('#page-root');
  root.innerHTML = '';

  const head = el('div', { class: 'page-head' });
  head.append(
    el('div', {},
      el('h1', { class: 'page-title', text: 'Projects' }),
      el('p', { class: 'page-sub', text: 'Upload and share your projects.' })),
    el('button', { class: 'btn btn-primary', id: 'new-project-btn', text: 'New' })
  );
  root.append(head);

  const tabs = el('div', { class: 'tabs' });
  const browseBtn = el('button', { class: 'tab-btn active', 'data-tab': 'browse', text: 'Browse' });
  const mineBtn = el('button', { class: 'tab-btn', 'data-tab': 'mine', text: 'My projects' });
  tabs.append(browseBtn, mineBtn);
  root.append(tabs);

  const browsePane = el('div', { class: 'tab-pane active', id: 'tab-browse' });
  const minePane = el('div', { class: 'tab-pane', id: 'tab-mine' });
  root.append(browsePane, minePane);

  tabs.addEventListener('click', e => {
    const btn = e.target.closest('.tab-btn');
    if (!btn) return;
    qsa('.tab-btn', tabs).forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    qsa('.tab-pane', root).forEach(p => p.classList.remove('active'));
    const pane = qs(`#tab-${btn.dataset.tab}`, root);
    if (pane) pane.classList.add('active');
  });

  loadProjects('browse', browsePane);
  loadProjects('mine', minePane);
  qs('#new-project-btn').addEventListener('click', showNewProjectModal);
}

async function loadProjects(mode, container) {
  container.innerHTML = '<p class="muted small" style="padding:24px;text-align:center;">Loading...</p>';
  try {
    const data = await api.get('/projects' + (mode === 'mine' ? '?mine=1' : ''));
    container.innerHTML = '';
    if (!data.projects || !data.projects.length) {
      const empty = el('div', { style: { padding: '40px 16px', textAlign: 'center' } },
        el('p', { style: { margin: '0 0 12px', color: 'var(--text-dim)' }, text: mode === 'mine' ? 'No projects yet.' : 'No projects found.' }));
      if (mode === 'mine') {
        empty.append(el('button', { class: 'btn btn-primary btn-sm', text: 'Upload your first project', onclick: () => showNewProjectModal() }));
      }
      container.append(empty);
      return;
    }
    const grid = el('div', { class: 'grid grid-cards' });
    for (const p of data.projects) {
      grid.append(buildCard(p));
    }
    container.append(grid);
  } catch (err) {
    container.innerHTML = `<p class="muted small" style="padding:24px;text-align:center;">${err.message}</p>`;
  }
}

function buildCard(p) {
  const card = el('div', { class: 'card hoverable', style: { cursor: 'pointer' } });
  const top = el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: '8px', marginBottom: '6px' } });
  top.append(
    el('strong', { style: { fontSize: '1rem' }, text: p.title }),
    el('span', { class: 'tag ' + (p.visibility === 'private' ? 'tag-warning' : 'tag-success'), text: p.visibility })
  );
  card.append(top);

  if (p.description) {
    card.append(el('p', { class: 'muted small', style: { marginBottom: '8px' }, text: p.description.length > 100 ? p.description.slice(0, 100) + '...' : p.description }));
  }

  const meta = el('div', { style: { display: 'flex', gap: '6px', alignItems: 'center', flexWrap: 'wrap', fontSize: '0.8rem' } });
  if (p.language) meta.append(el('span', { class: 'tag tag-brand', text: p.language }));
  meta.append(el('span', { style: { color: 'var(--text-dim)' }, text: (p.file_size / 1024).toFixed(1) + ' KB' }));
  meta.append(el('span', { style: { color: 'var(--text-dim)' }, text: p.stars + ' stars' }));
  meta.append(el('span', { style: { color: 'var(--text-dim)' }, text: p.author }));
  card.append(meta);

  card.addEventListener('click', () => showDetail(p.id));
  return card;
}

async function showDetail(id) {
  try {
    const data = await api.get('/projects/' + id);
    const p = data.project;
    openModal(p.title, (inner, close) => {
      if (p.description) inner.append(el('p', { style: { color: 'var(--text-dim)', fontSize: '0.9rem', marginBottom: '12px' }, text: p.description }));
      const tags = el('div', { style: { display: 'flex', gap: '6px', flexWrap: 'wrap', marginBottom: '12px' } });
      if (p.language) tags.append(el('span', { class: 'tag tag-brand', text: p.language }));
      tags.append(el('span', { class: 'tag ' + (p.visibility === 'private' ? 'tag-warning' : 'tag-success'), text: p.visibility }));
      tags.append(el('span', { style: { color: 'var(--text-dim)', fontSize: '0.8rem', padding: '2px 0' }, text: (p.file_size / 1024).toFixed(1) + ' KB' }));
      tags.append(el('span', { style: { color: 'var(--text-dim)', fontSize: '0.8rem', padding: '2px 0' }, text: p.stars + ' stars' }));
      inner.append(tags);

      if (p.repo_url) {
        inner.append(el('p', { style: { marginBottom: '12px' } }, el('a', { href: p.repo_url, target: '_blank', rel: 'noopener', text: 'View on GitHub' })));
      }

      const actions = el('div', { style: { display: 'flex', gap: '8px', flexWrap: 'wrap' } });
      if (p.file_key) {
        actions.append(el('a', { class: 'btn btn-primary btn-sm', href: '/api/v1/projects/' + id + '/download', text: 'Download' }));
      }
      if (data.can_edit) {
        actions.append(el('button', { class: 'btn btn-ghost btn-sm', text: 'Edit', onclick: () => { close(); showEdit(p); } }));
        actions.append(el('button', { class: 'btn btn-danger btn-sm', text: 'Delete', onclick: async () => {
          if (!confirm('Delete this project?')) return;
          try { await api.del('/projects/' + id); close(); location.reload(); } catch (e) { toast(e.message, 'error'); }
        } }));
      }
      inner.append(actions);
    }, { large: true });
  } catch (err) {
    toast(err.message, 'error');
  }
}

function showNewProjectModal() {
  openModal('New project', (inner, close) => {
    const form = el('form');
    form.innerHTML = `
      <div class="field"><label class="field-label">Title</label><input id="np-title" type="text" required placeholder="My project"></div>
      <div class="field"><label class="field-label">Description</label><textarea id="np-desc" rows="3" placeholder="What does it do?"></textarea></div>
      <div class="field"><label class="field-label">Language</label><input id="np-lang" type="text" placeholder="e.g. JavaScript, Python"></div>
      <div class="field"><label class="field-label">Visibility</label><select id="np-vis"><option value="public">Public</option><option value="private">Private (only me)</option></select></div>
      <div class="field"><label class="field-label">Repo URL (optional)</label><input id="np-url" type="url" placeholder="https://github.com/user/repo"></div>
      <button class="btn btn-primary" type="submit" style="width:100%">Create project</button>`;
    form.addEventListener('submit', async e => {
      e.preventDefault();
      const btn = form.querySelector('button');
      btn.disabled = true;
      try {
        const data = await api.post('/projects', {
          title: qs('#np-title').value,
          description: qs('#np-desc').value,
          language: qs('#np-lang').value,
          visibility: qs('#np-vis').value,
          repo_url: qs('#np-url').value
        });
        toast('Project created!', 'success');
        close();
        uploadFile(data.project_id);
      } catch (err) {
        btn.disabled = false;
        toast(err.message, 'error');
      }
    });
    inner.append(form);
  });
}

function uploadFile(projectId) {
  openModal('Upload files', (inner, close) => {
    const status = el('p', { style: { color: 'var(--text-dim)', fontSize: '0.85rem', marginBottom: '12px' }, text: 'Select a zip or tar archive (max 50MB).' });
    const input = el('input', { type: 'file', accept: '.zip,.tar,.gz' });
    inner.append(status, input);
    input.addEventListener('change', async () => {
      const file = input.files[0];
      if (!file) return;
      if (file.size > 50 * 1024 * 1024) { toast('File too large', 'error'); return; }
      status.textContent = 'Uploading...';
      input.disabled = true;
      try {
        await api.upload('/projects/' + projectId + '/upload', file, file.name, file.type);
        toast('Uploaded!', 'success');
        close();
        location.reload();
      } catch (err) {
        status.textContent = err.message;
        input.disabled = false;
      }
    });
  });
}

function showEdit(p) {
  openModal('Edit project', (inner, close) => {
    const form = el('form');
    form.innerHTML = `
      <div class="field"><label class="field-label">Title</label><input id="ep-title" type="text" value="${p.title.replace(/"/g, '&quot;')}" required></div>
      <div class="field"><label class="field-label">Description</label><textarea id="ep-desc" rows="3">${(p.description || '').replace(/"/g, '&quot;')}</textarea></div>
      <div class="field"><label class="field-label">Language</label><input id="ep-lang" type="text" value="${(p.language || '').replace(/"/g, '&quot;')}"></div>
      <div class="field"><label class="field-label">Visibility</label><select id="ep-vis"><option value="public">Public</option><option value="private">Private</option></select></div>
      <div class="field"><label class="field-label">Repo URL</label><input id="ep-url" type="url" value="${(p.repo_url || '').replace(/"/g, '&quot;')}"></div>
      <button class="btn btn-primary" type="submit" style="width:100%">Save</button>`;
    form.querySelector('#ep-vis').value = p.visibility;
    form.addEventListener('submit', async e => {
      e.preventDefault();
      const btn = form.querySelector('button');
      btn.disabled = true;
      try {
        await api.put('/projects/' + p.id, {
          title: qs('#ep-title').value,
          description: qs('#ep-desc').value,
          language: qs('#ep-lang').value,
          visibility: qs('#ep-vis').value,
          repo_url: qs('#ep-url').value
        });
        toast('Saved!', 'success');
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