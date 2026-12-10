import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo } from '../ui.js';
import { challengeForm } from '../challenge-form.js';

async function showDuel(id, target) {
  const duel = await api.get('/duels/' + encodeURIComponent(id));
  renderDuel(duel, target);
}

function renderDuel(duel, target) {
  target.replaceChildren(
    el('h2', { text: duel.language + ' practice duel' }),
    el('p', { class: 'muted', text: 'You: ' + duel.user_score + ' · Practice bot: ' + duel.bot_score }),
    el('p', { class: 'small', text: duel.answered_rounds + '/' + duel.total_rounds + ' rounds · ' + Math.ceil(duel.remaining_ms / 1000) + ' seconds remaining' }));
  if (duel.current_round) {
    target.append(challengeForm(duel.current_round, async values => {
      const result = await api.post('/duels/' + encodeURIComponent(duel.id) + '/answer', { answer: values.answer });
      renderDuel(result, target);
    }));
  } else {
    target.append(el('p', { class: 'tag tag-brand', text: 'Finished · ' + (duel.winner === 'user' ? 'You won' : duel.winner === 'bot' ? 'Bot won' : 'Tie') + ' · ' + duel.xp_awarded + ' XP' }));
  }
  duel.history.filter(round => round.your_answer !== null).forEach(round => {
    target.append(el('div', { class: 'card', style: { marginTop: '12px' } },
      el('p', { text: round.prompt }),
      el('p', { class: 'small', text: (round.correct ? 'Correct' : 'Incorrect') + ' · Your answer: ' + round.your_answer + ' · Expected: ' + round.answer })));
  });
}

async function init() {
  await requireLogin();
  renderShell('/duel');
  const root = qs('#page-root');
  root.append(el('div', { class: 'page-head' }, el('div', {},
    el('h1', { class: 'page-title', text: 'Practice duels' }),
    el('p', { class: 'page-sub', text: 'Five rounds against a simulated opponent. Finish within five minutes.' }))));
  const language = el('select', { id: 'duel-language', 'aria-label': 'Duel language' }, App.languages.map(item => el('option', { value: item.slug, text: item.name })));
  const active = el('section', { class: 'card', id: 'active-duel', 'aria-live': 'polite' });
  root.append(el('div', { class: 'card' }, el('h2', { text: 'Start a duel' }),
    el('div', { class: 'field' }, el('label', { for: 'duel-language', text: 'Language' }), language),
    el('button', { class: 'btn btn-primary', id: 'duel-create-btn', text: 'Play against the bot', onclick: async function() {
      this.disabled = true;
      try {
        const result = await api.post('/duels', { language: language.value });
        history.replaceState(null, '', '/duel?id=' + encodeURIComponent(result.duel_id));
        await showDuel(result.duel_id, active);
      } catch (error) { toast(error.message, 'error'); }
      finally { this.disabled = false; }
    } })), active);
  const id = new URLSearchParams(location.search).get('id');
  if (id) await showDuel(id, active);
  else active.append(el('p', { class: 'muted small', text: 'Choose a language to begin.' }));
  const previous = el('section', { class: 'card', style: { marginTop: '20px' } }, el('h2', { text: 'Your duels' }));
  root.append(previous);
  const data = await api.get('/duels/history');
  if (!data.duels.length) previous.append(el('p', { class: 'muted small', text: 'Your completed and active duels appear here.' }));
  data.duels.forEach(duel => previous.append(el('p', {}, el('a', { href: '/duel?id=' + encodeURIComponent(duel.id), text: duel.language + ' · ' + duel.status + ' · ' + timeAgo(duel.started_at) }))));
}

init().catch(error => toast(error.message, 'error'));
