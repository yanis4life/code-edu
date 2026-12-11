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

  var similarityStatus = el('p', { class: 'similarity-status', role: 'status', 'aria-live': 'polite', text: 'Compare successful code submissions for one challenge.' });
  var similarityResults = el('div', { class: 'similarity-results', 'aria-live': 'polite' });
  var challengeId = el('input', { type: 'number', min: '1', step: '1', inputmode: 'numeric', required: true, 'aria-label': 'Challenge ID', placeholder: 'Challenge ID' });
  var scanButton = el('button', { class: 'btn btn-primary', type: 'submit', text: 'Run GPU scan' });
  var similarityForm = el('form', { class: 'similarity-tool-form' },
    el('label', { class: 'visually-hidden', for: 'similarity-challenge-id', text: 'Challenge ID' }),
    challengeId,
    scanButton
  );
  challengeId.id = 'similarity-challenge-id';
  similarityForm.addEventListener('submit', async function(event) {
    event.preventDefault();
    var id = Number(challengeId.value);
    if (!Number.isSafeInteger(id) || id < 1) return;
    scanButton.disabled = true;
    similarityStatus.textContent = 'Preparing source comparison...';
    similarityResults.replaceChildren();
    try {
      var report = await api.get('/admin/code-similarity?challenge_id=' + encodeURIComponent(id));
      if (report.submissions_checked < 2) {
        similarityStatus.textContent = 'This challenge has fewer than two successful source-code submissions to compare.';
        return;
      }
      similarityStatus.textContent = 'Compared ' + report.submissions_checked + ' submissions with ' + String(report.accelerator || 'GPU').toUpperCase() + '.';
      if (!report.matches.length) {
        similarityResults.append(el('p', { class: 'similarity-empty', text: 'No pairs reached the 60% similarity threshold.' }));
        return;
      }
      report.matches.forEach(function(match) {
        similarityResults.append(el('div', { class: 'similarity-match' },
          el('span', { class: 'similarity-names', text: match.users.join(' · ') }),
          el('strong', { class: 'similarity-score', text: (match.similarity * 100).toFixed(1) + '%' })
        ));
      });
    } catch (error) {
      similarityStatus.textContent = error.message || 'The scan could not be completed.';
    } finally {
      scanButton.disabled = false;
    }
  });
  root.append(el('section', { class: 'similarity-tool', 'aria-labelledby': 'similarity-heading' },
    el('div', { class: 'similarity-tool-head' },
      el('div', {},
        el('span', { class: 'similarity-kicker', text: 'ZERO-GPU ANALYSIS' }),
        el('h2', { id: 'similarity-heading', text: 'Submission similarity' }),
        el('p', { class: 'muted small', text: 'Compare successful code for a challenge. Source text stays private; the report shows account names and similarity scores.' })
      ),
      el('i', { class: 'fa-solid fa-microchip similarity-icon', 'aria-hidden': 'true' })
    ),
    similarityForm,
    similarityStatus,
    similarityResults
  ));

  root.append(
    el('div', { class: 'card', style: { marginTop: '24px' } },
      el('h3', { text: 'Recent activity' }),
      el('p', { class: 'muted small', text: 'Loading...' }))
  );
}

init().catch(function() {});
