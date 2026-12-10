import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/admin');
  var root = qs('#page-root');

  if (!['admin', 'owner'].includes(App.user.role)) {
    root.append(el('p', { class: 'muted', text: 'Access denied. Admin only.' }));
    return;
  }

  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Admin panel' }),
        el('p', { class: 'page-sub', text: 'Manage the platform.' }))
    )
  );

  var cards = [
    { title: 'Users', desc: 'Manage user accounts and permissions.', icon: 'fas fa-users' },
    { title: 'Content', desc: 'Manage lessons, levels, and challenges.', icon: 'fas fa-book' },
    { title: 'Analytics', desc: 'View platform usage and engagement metrics.', icon: 'fas fa-chart-bar' },
    { title: 'System', desc: 'Configuration and maintenance.', icon: 'fas fa-cog' }
  ];

  var grid = el('div', { class: 'grid grid-cards' });
  cards.forEach(function(c) {
    grid.append(
      el('div', { class: 'card hoverable' },
        el('div', { style: { fontSize: '2rem', marginBottom: 'var(--space-2)' } },
          el('i', { class: c.icon })),
        el('h3', { text: c.title }),
        el('p', { class: 'muted small', text: c.desc }))
    );
  });
  root.append(grid);

  root.append(
    el('div', { class: 'card', style: { marginTop: '24px' } },
      el('h3', { text: 'Recent activity' }),
      el('p', { class: 'muted small', text: 'Loading...' }))
  );
}

init().catch(function() {});