import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { userName, el, qs, toast, timeAgo } from '../ui.js';
import { challengeForm } from '../challenge-form.js';

async function init() {
  await requireLogin();
  renderShell('/contests');
  var root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Contests' }),
        el('p', { class: 'page-sub', text: 'Compete in timed coding contests. Practice weekly challenges and compare scores.' }))
    )
  );

  var currentCard = el('div', { class: 'card card-highlight', id: 'current-contest' },
    el('h3', { text: 'Current contest' }),
    el('p', { class: 'muted small', text: 'Loading...' })
  );
  root.append(currentCard);

  try {
    var current = await api.get('/contests/current');
    currentCard.innerHTML = '';
    if (current.contest) {
      var c = current.contest;
      currentCard.append(
        el('h3', { text: c.title }),
        el('p', { class: 'muted small', text: c.challenge_count + ' coding challenges' }),
        el('div', { class: 'flex items-center gap-3', style: { marginTop: '12px' } },
          el('span', { class: 'tag tag-brand', text: c.week }),
          el('span', { class: 'muted small', text: 'Ends ' + timeAgo(c.ends_at) }),
          el('span', { class: 'tag', text: 'Weekly contest' })),
        el('div', { style: { marginTop: '16px' } },
          current.joined
            ? el('p', { class: 'tag tag-success', text: 'You have joined this contest' })
            : el('button', { class: 'btn btn-primary', id: 'join-contest-btn', text: 'Join contest' }))
      );
      if (current.joined) {
        currentCard.append(el('p', { id: 'contest-score', text: 'Score: ' + current.participation.score }));
        current.challenges.forEach(challenge => {
          const card = el('section', { class: 'card', style: { marginTop: '16px' } }, el('h3', { text: challenge.language + ' · ' + challenge.xp_value + ' points' }));
          currentCard.append(card);
          if (current.participation.answered.includes(String(challenge.id))) {
            card.append(el('p', { class: 'tag tag-success', text: 'Solved' }));
          } else {
            const form = challengeForm(challenge, async (values, feedback) => {
              const result = await api.post('/contests/current/submit', { challenge_id: challenge.id, ...values });
              qs('#contest-score').textContent = 'Score: ' + result.score;
              if (result.passed) form.replaceWith(el('p', { class: 'tag tag-success', text: 'Solved' }));
              else feedback.textContent = 'Not correct yet. Review your answer and try again.';
            });
            card.append(form);
          }
        });
      }
      qs('#join-contest-btn')?.addEventListener('click', async function() {
        try {
          await api.post('/contests/current/join');
          toast('Joined the contest!', 'success');
          location.reload();
        } catch (err) { toast(err.message, 'error'); }
      });
    } else {
      currentCard.append(el('p', { class: 'muted small', text: 'No active contest right now. Check back soon!' }));
    }
  } catch (err) {
    currentCard.innerHTML = '';
    currentCard.append(el('p', { class: 'muted small', text: 'Could not load current contest.' }));
  }

  var pastHeading = el('h2', { style: { marginTop: '32px' }, text: 'Past contests' });
  root.append(pastHeading);

  try {
    var past = await api.get('/contests');
    if (past.contests && past.contests.length) {
      var pastGrid = el('div', { class: 'grid grid-cards' });
      past.contests.forEach(function(c) {
        pastGrid.append(
          el('div', { class: 'card' },
            el('h3', { text: c.title }),
            el('p', { class: 'muted small', text: 'Contest results' }),
            el('div', { class: 'flex items-center gap-3 small', style: { marginTop: '8px' } },
              el('span', { class: 'tag', text: c.week_label }),
              el('span', { class: 'muted', text: timeAgo(c.ends_at) })))
        );
      });
      root.append(pastGrid);
    }
  } catch (err) {}
}

init().catch(function() {});