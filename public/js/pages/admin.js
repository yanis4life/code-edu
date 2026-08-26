import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, confirmDialog, timeAgo } from '../ui.js';

let activeTab = 'overview';

async function init() {
  await requireLogin();
  renderShell('/admin');
  const root = qs('#page-root');

  if (App.user.role !== 'admin') {
    root.append(
      el('div', { class: 'card', style: { textAlign: 'center', marginTop: '80px' } },
        el('h2', { text: 'Admins only' }),
        el('p', { class: 'muted', text: 'This area requires elevated privileges.' }))
    );
    return;
  }

  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Admin panel' }),
        el('p', { class: 'page-sub', text: 'Platform health, content and moderation.' })))
  );

  const tabs = el('div', { class: 'tabs' });
  const panes = {};
  const defs = [
    ['overview', 'Overview'],
    ['users', 'Users'],
    ['lessons', 'Lessons & challenges'],
    ['storage', 'Storage (R2)'],
    ['jobs', 'Queues & jobs']
  ];
  for (const [id, label] of defs) {
    const btn = el('button', { class: `tab-btn${id === activeTab ? ' active' : ''}`, text: label });
    btn.addEventListener('click', () => {
      activeTab = id;
      [...tabs.children].forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      Object.values(panes).forEach(p => p.classList.remove('active'));
      panes[id].classList.add('active');
      loadPane(id);
    });
    tabs.append(btn);
    panes[id] = el('div', { class: `tab-pane${id === activeTab ? ' active' : ''}` });
  }
  root.append(tabs, ...Object.values(panes));
  loadPane(activeTab);
}

function loadPane(id) {
  const pane = qs(`.tab-pane#${paneId(id)}`);
  if (!pane) return;
  pane.innerHTML = '';
  pane.append(el('div', { class: 'skeleton' }));
  renderers[id](pane);
}

function paneId(id) {
  return `pane-${id}`;
}

const renderers = {
  overview(pane) {
    api.get('/admin/stats').then(stats => {
      pane.innerHTML = '';
      const row = el('div', { class: 'grid stat-row' });
      for (const [label, value] of [
        ['Players', stats.users],
        ['Active today', stats.active_today],
        ['Banned', stats.banned_users],
        ['Lessons', stats.lessons],
        ['Submissions', stats.submissions],
        ['Pass rate', `${stats.pass_rate}%`],
        ['Stored files', stats.stored_files],
        ['Storage used', `${(stats.storage_bytes / 1048576).toFixed(1)} MB`]
      ]) {
        row.append(el('div', { class: 'card stat-card' },
          el('div', { class: 'stat-value', text: String(value) }),
          el('div', { class: 'stat-label', text: label })));
      }
      pane.append(row);

      const actions = el('div', { style: { display: 'flex', gap: '10px', flexWrap: 'wrap', marginTop: '18px' } });
      actions.append(
        actionButton('Create weekly contest now', async () => {
          await api.post('/admin/contests/create');
          toast('Contest creation queued', 'success');
        }),
        actionButton('Close ended contests & award podium', async () => {
          const res = await api.post('/admin/contests/finalize');
          toast(`Closed ${res.closed} contests`, 'success');
        }),
        actionButton('Refresh leaderboards', async () => {
          await api.post('/admin/storage/cleanup').catch(() => {});
          toast('Leaderboard refresh scheduled via cron', 'info');
        })
      );
      pane.append(actions);
    }).catch(err => renderError(pane, err));
  },

  users(pane) {
    const searchBox = el('input', { type: 'search', placeholder: 'Search by username or email...', style: { maxWidth: '360px', marginBottom: '14px' } });
    searchBox.addEventListener('input', debounceLoad(() => fillUsers(pane, searchBox.value)));
    pane.innerHTML = '';
    pane.append(searchBox);
    fillUsers(pane, '');
  },

  lessons(pane) {
    pane.innerHTML = '';
    const createBtn = el('button', { class: 'btn btn-primary', style: { marginBottom: '14px' }, text: '+ New lesson' });
    createBtn.addEventListener('click', () => lessonForm());
    pane.append(createBtn);

    const tableWrap = el('div');
    pane.append(tableWrap);

    api.get('/admin/lessons').then(data => {
      tableWrap.innerHTML = '';
      const table = el('table', { class: 'data-table' });
      table.append(el('thead', {}, el('tr', {},
        el('th', { text: 'Language' }), el('th', { text: 'Level' }), el('th', { text: 'Title' }),
        el('th', { text: 'Challenges' }), el('th', { text: 'Actions' }))));
      for (const l of data.lessons) {
        const editBtn = el('button', { class: 'btn btn-sm btn-ghost', text: 'Edit' });
        editBtn.addEventListener('click', () => lessonForm(l));
        const addChBtn = el('button', { class: 'btn btn-sm btn-ghost', text: '+ challenge' });
        addChBtn.addEventListener('click', () => challengeForm(l.id));
        const delBtn = el('button', { class: 'btn btn-danger btn-sm', text: 'Delete' });
        delBtn.addEventListener('click', async () => {
          const go = await confirmDialog('Delete lesson', `Delete level ${l.level_num} of ${l.language} and its challenges?`, 'Delete');
          if (!go) return;
          try {
            await api.del(`/admin/lessons/${l.id}`);
            toast('Lesson deleted', 'info');
            loadPane('lessons');
          } catch (err) {
            toast(err.message, 'error');
          }
        });
        table.append(el('tr', {},
          el('td', {}, el('span', { class: 'tag tag-brand', text: l.language })),
          el('td', { text: String(l.level_num) }),
          el('td', { text: l.title }),
          el('td', { text: String(l.challenge_count) }),
          el('td', { style: { display: 'flex', gap: '6px' } }, editBtn, addChBtn, delBtn)));
      }
      tableWrap.append(table);
    }).catch(err => renderError(tableWrap, err));
  },

  storage(pane) {
    pane.innerHTML = '';
    Promise.all([api.get('/admin/storage')]).then(([data]) => {
      pane.innerHTML = '';
      const summary = el('div', { class: 'grid stat-row', style: { marginBottom: '16px' } });
      let totalFiles = 0;
      let totalBytes = 0;
      for (const k of data.by_kind) {
        totalFiles += k.count;
        totalBytes += k.bytes;
        summary.append(
          el('div', { class: 'card stat-card' },
            el('div', { class: 'stat-value', text: `${(k.bytes / 1048576).toFixed(1)} MB` }),
            el('div', { class: 'stat-label', text: `${k.kind} (${k.count} files)` })));
      }
      pane.append(summary);

      const cleanupBtn = el('button', { class: 'btn btn-primary', text: `Clean up ${data.orphan_candidates.length} orphaned files` });
      cleanupBtn.addEventListener('click', async () => {
        const go = await confirmDialog('Cleanup storage', 'Queue deletion of files no longer referenced anywhere?', 'Clean up');
        if (!go) return;
        await api.post('/admin/storage/cleanup');
        toast('Cleanup job queued', 'success');
      });
      pane.append(cleanupBtn);

      if (data.orphan_candidates.length) {
        const table = el('table', { class: 'data-table', style: { marginTop: '14px' } });
        table.append(el('thead', {}, el('tr', {}, el('th', { text: 'Key' }), el('th', { text: 'Kind' }), el('th', { text: 'Size' }), el('th', { text: 'Created' }))));
        for (const f of data.orphan_candidates) {
          table.append(el('tr', {},
            el('td', { class: 'small', text: f.key }),
            el('td', {}, el('span', { class: 'tag', text: f.kind })),
            el('td', { text: `${(f.size / 1024).toFixed(1)} KB` }),
            el('td', { class: 'muted small', text: timeAgo(f.created_at) })));
        }
        pane.append(table);
      }
    }).catch(err => renderError(pane, err));
  },

  jobs(pane) {
    pane.innerHTML = '';
    const statusSel = el('select', { style: { maxWidth: '160px', marginBottom: '12px' } });
    statusSel.append(el('option', { value: '', text: 'All statuses' }));
    for (const s of ['queued', 'done', 'error']) statusSel.append(el('option', { value: s, text: s }));
    statusSel.addEventListener('change', () => fillJobs(pane, statusSel.value));
    pane.append(statusSel);
    fillJobs(pane, '');
  }
};

function actionButton(label, fn) {
  const btn = el('button', { class: 'btn', text: label });
  btn.addEventListener('click', async () => {
    btn.disabled = true;
    try {
      await fn();
    } catch (err) {
      toast(err.message, 'error');
    } finally {
      btn.disabled = false;
    }
  });
  return btn;
}

function debounceLoad(fn) {
  let t;
  return () => {
    clearTimeout(t);
    t = setTimeout(fn, 300);
  };
}

async function fillUsers(pane, q) {
  const existing = pane.querySelector('.users-table-wrap');
  if (existing) existing.remove();
  const wrap = el('div', { class: 'users-table-wrap' });
  pane.append(wrap);
  try {
    const data = await api.get(`/admin/users?q=${encodeURIComponent(q)}&limit=100`);
    const table = el('table', { class: 'data-table' });
    table.append(el('thead', {}, el('tr', {},
      el('th', { text: 'Username' }), el('th', { text: 'Email' }), el('th', { text: 'Level' }),
      el('th', { text: 'XP' }), el('th', { text: 'Status' }), el('th', { text: 'Actions' }))));
    for (const u of data.users) {
      const banLabel = u.banned ? 'Unban' : 'Ban';
      const banBtn = el('button', { class: `btn btn-sm ${u.banned ? '' : 'btn-danger'}`, text: banLabel });
      banBtn.addEventListener('click', async () => {
        try {
          await api.post(`/admin/users/${u.id}/ban`, { banned: !u.banned });
          toast(u.banned ? 'User unbanned' : 'User banned', 'success');
          loadPane('users');
        } catch (err) {
          toast(err.message, 'error');
        }
      });
      const resetBtn = el('button', { class: 'btn btn-sm btn-ghost', text: 'Reset progress' });
      resetBtn.addEventListener('click', async () => {
        const go = await confirmDialog('Reset progress', `Wipe all progress, XP, duels and badges for ${u.username}?`, 'Reset');
        if (!go) return;
        try {
          await api.post(`/admin/users/${u.id}/reset`);
          toast('Progress reset', 'success');
        } catch (err) {
          toast(err.message, 'error');
        }
      });
      table.append(el('tr', {},
        el('td', {}, el('a', { href: `/profile?u=${encodeURIComponent(u.username)}`, text: u.username })),
        el('td', { class: 'muted small', text: u.email }),
        el('td', { text: String(u.level) }),
        el('td', { text: String(u.xp) }),
        el('td', {}, u.banned ? el('span', { class: 'tag tag-danger', text: 'banned' }) : el('span', { class: 'tag tag-success', text: 'active' })),
        el('td', { style: { display: 'flex', gap: '6px' } }, banBtn, resetBtn)));
    }
    wrap.append(table);
  } catch (err) {
    renderError(wrap, err);
  }
}

async function fillJobs(pane, status) {
  const existing = pane.querySelector('.jobs-wrap');
  if (existing) existing.remove();
  const wrap = el('div', { class: 'jobs-wrap' });
  pane.append(wrap);
  try {
    const data = await api.get(`/admin/jobs${status ? `?status=${status}` : ''}`);
    const table = el('table', { class: 'data-table' });
    table.append(el('thead', {}, el('tr', {},
      el('th', { text: 'Type' }), el('th', { text: 'Status' }), el('th', { text: 'Result' }),
      el('th', { text: 'Created' }), el('th', { text: '' }))));
    for (const j of data.jobs) {
      const retryCell = el('td');
      if (j.status === 'error') {
        const retryBtn = el('button', { class: 'btn btn-sm', text: 'Retry' });
        retryBtn.addEventListener('click', async () => {
          try {
            await api.post(`/admin/jobs/${j.id}/retry`);
            toast('Job requeued', 'success');
          } catch (err) {
            toast(err.message, 'error');
          }
        });
        retryCell.append(retryBtn);
      }
      table.append(el('tr', {},
        el('td', {}, el('span', { class: 'tag', text: j.type })),
        el('td', {}, el('span', { class: `tag ${j.status === 'done' ? 'tag-success' : j.status === 'error' ? 'tag-danger' : ''}`, text: j.status })),
        el('td', { class: 'muted small', text: (j.result || '').slice(0, 60) || '-' }),
        el('td', { class: 'muted small', text: timeAgo(j.created_at) }),
        retryCell));
    }
    wrap.append(table);
  } catch (err) {
    renderError(wrap, err);
  }
}

function lessonForm(existing) {
  import('../ui.js').then(({ openModal }) => {
    openModal(existing ? `Edit lesson #${existing.id}` : 'New lesson', inner => {
      const langSel = el('select');
      for (const l of App.languages) langSel.append(el('option', { value: l.slug, text: l.name }));
      if (existing?.language) langSel.value = existing.language;
      const levelNum = el('input', { type: 'number', min: '1', max: '100', placeholder: 'Level number (1-15)' });
      if (existing?.level_num) levelNum.value = String(existing.level_num);
      const title = el('input', { type: 'text', maxlength: '120', placeholder: 'Lesson title' });
      title.value = existing?.title || '';
      const theory = el('textarea', { rows: 5, maxlength: '8000', placeholder: 'Theory markdown-free plain paragraphs...' });
      const example = el('textarea', { rows: 6, spellcheck: false, placeholder: 'Example code', style: { fontFamily: 'var(--font-mono)' } });

      const save = el('button', { class: 'btn btn-primary', style: { width: '100%' }, text: existing ? 'Save changes' : 'Create lesson' });
      save.addEventListener('click', async () => {
        save.disabled = true;
        try {
          const payload = {
            language: langSel.value,
            level_num: Number(levelNum.value),
            title: title.value.trim(),
            theory: theory.value,
            example_code: example.value
          };
          if (existing) delete payload.language;
          if (existing) await api.put(`/admin/lessons/${existing.id}`, payload);
          else await api.post('/admin/lessons', payload);
          toast('Saved', 'success');
          document.querySelector('.modal-backdrop.open')?.classList.remove('open');
          setTimeout(() => document.querySelector('.modal-backdrop')?.remove(), 200);
          loadPane('lessons');
        } catch (err) {
          save.disabled = false;
          toast(err.message, 'error');
        }
      });

      inner.append(
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: existing ? '(Language fixed on edit)' : 'Language' }), langSel),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Level number' }), levelNum),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Title' }), title),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Theory' }), theory),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Example code' }), example),
        save
      );
      if (existing) {
        api.get(`/lessons/${existing.id}`).then(d => {
          theory.value = d.lesson.theory;
          example.value = d.lesson.example_code;
        }).catch(() => {});
      }
    }, { large: true });
  });
}

function challengeForm(lessonId) {
  import('../ui.js').then(({ openModal }) => {
    openModal(`New challenge for lesson ${lessonId}`, inner => {
      const typeSel = el('select');
      for (const t of ['mcq', 'output', 'complete', 'fix', 'order']) typeSel.append(el('option', { value: t, text: t }));
      const prompt = el('input', { type: 'text', maxlength: '500', placeholder: 'Challenge question / instructions' });
      const payload = el('textarea', { rows: 4, spellcheck: false, placeholder: '{"options":["a","b"],"answer_index":null}' });
      const solution = el('textarea', { rows: 2, spellcheck: false, placeholder: '{"answer":0}' });
      const tests = el('textarea', { rows: 3, spellcheck: false, placeholder: '[{"mode":"includes","value":"console.log"}]' });
      const hint = el('input', { type: 'text', maxlength: '300', placeholder: 'Hint shown for XP cost' });
      const xp = el('input', { type: 'number', min: '1', max: '500', value: '20' });

      const save = el('button', { class: 'btn btn-primary', style: { width: '100%' }, text: 'Create challenge' });
      save.addEventListener('click', async () => {
        save.disabled = true;
        try {
          await api.post('/admin/challenges', {
            lesson_id: lessonId,
            type: typeSel.value,
            prompt: prompt.value.trim(),
            payload_json: payload.value || '{}',
            solution_json: solution.value || '{}',
            tests_json: tests.value || '[]',
            hint: hint.value.trim(),
            xp_reward: Number(xp.value)
          });
          toast('Challenge created', 'success');
          document.querySelector('.modal-backdrop.open')?.classList.remove('open');
          setTimeout(() => document.querySelector('.modal-backdrop')?.remove(), 200);
        } catch (err) {
          save.disabled = false;
          toast(err.message, 'error');
        }
      });

      inner.append(
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Type' }), typeSel),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Prompt' }), prompt),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Payload JSON' }), payload),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Solution JSON' }), solution),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Tests JSON (complete/fix types)' }), tests),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'Hint' }), hint),
        el('div', { class: 'field' }, el('label', { class: 'field-label', text: 'XP reward' }), xp),
        save
      );
    }, { large: true });
  });
}

function renderError(pane, err) {
  pane.innerHTML = '';
  pane.append(el('p', { class: 'muted', text: err.message }));
}

init().catch(() => {});
