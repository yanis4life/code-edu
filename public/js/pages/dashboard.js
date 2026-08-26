import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo, openModal } from '../ui.js';
import { playCorrect, playWrong } from '../audio.js';
import { highlight } from '../highlight.js';

const LANG_COLORS = Object.fromEntries(App.languages.map(l => [l.slug, l.color]));

async function init() {
  await requireLogin();
  renderShell('/dashboard');
  const root = qs('#page-root');
  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title' }, `Welcome back, ${App.user.username}`),
        el('p', { class: 'page-sub', text: 'Your quests are waiting.' })),
      el('button', { class: 'btn btn-primary', id: 'resume-btn', text: 'Export resume PDF' }))
  );

  const statsGrid = el('div', { class: 'grid stat-row', id: 'stats' });
  const main = el('div', {
    class: 'grid',
    style: { gridTemplateColumns: 'minmax(0, 2fr) minmax(280px, 1fr)', marginTop: '20px' }
  });
  if (window.innerWidth < 980) main.style.gridTemplateColumns = '1fr';

  main.append(el('div', {}, el('h3', {}, 'Your courses'), buildCourses()), buildSideColumn());
  root.append(statsGrid, main);

  loadDashboard();
  setupResumeButton();
}

function buildCourses() {
  const grid = el('div', { class: 'grid grid-cards', id: 'courses-grid' });
  App.languages.forEach(lang => {
    const card = el('a', { class: 'card hoverable', href: `/languages#${lang.slug}`, style: { textDecoration: 'none', color: 'inherit' } });
    card.dataset.lang = lang.slug;
    card.append(
      el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'center' } },
        el('strong', {},
          el('span', { class: 'lang-dot', style: { background: lang.color, marginRight: '8px', display: 'inline-block' } }),
          lang.name),
        el('span', { class: 'tag brand-tag muted', text: '' })),
      el('div', { class: 'progress', style: { margin: '12px 0 6px' } }, el('span', { style: { width: '0%' } })),
      el('div', { class: 'muted small progress-label', text: 'Loading...' })
    );
    grid.append(card);
  });
  return grid;
}

function buildSideColumn() {
  const side = el('div', {});
  side.append(buildDailyCard(), el('div', { style: { height: '16px' } }), buildRecommendedCard());
  return side;
}

function buildDailyCard() {
  const card = el('div', { class: 'card', id: 'daily-card' },
    el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'center' } },
      el('h3', { text: 'Daily challenge' }),
      el('span', { class: 'streak-flame', id: 'daily-streak', text: `${App.user.streak} day streak` })),
    el('p', { class: 'muted small', text: 'Solve today to keep your streak alive.' })
  );
  return card;
}

function buildRecommendedCard() {
  return el('div', { class: 'card', id: 'recommended-card' },
    el('h3', { text: 'Up next' }),
    el('p', { class: 'muted small', text: 'Your recommended next lesson appears here.' })
  );
}

async function loadDashboard() {
  try {
    const data = await api.get('/dashboard');

    const stats = [
      ['Total XP', data.stats.xp],
      ['Level', data.stats.level],
      ['Lessons done', data.courses.reduce((n, c) => n + c.passed, 0)],
      ['Streak days', data.stats.streak],
      ['Global rank', data.rank ? `#${data.rank}` : '-']
    ];
    const statsRow = qs('#stats');
    for (const [label, value] of stats) {
      statsRow.append(
        el('div', { class: 'card stat-card hoverable' },
          el('div', { class: 'stat-value', text: String(value) }),
          el('div', { class: 'stat-label', text: label }))
      );
    }

    for (const course of data.courses) {
      const card = qs(`#courses-grid .card[data-lang="${course.language}"]`);
      if (!card) continue;
      card.querySelector('.progress > span').style.width = `${course.percent}%`;
      card.querySelector('.progress-label').textContent = `${course.passed}/${course.total_levels} levels complete`;
      const tagEl = card.querySelector('.brand-tag');
      tagEl.textContent = `${course.percent}%`;
      tagEl.className = `tag ${course.percent === 100 ? 'tag-warning' : 'tag-brand'}`;
    }

    renderDaily(data);
    renderRecommended(data.recommended_lesson);
  } catch (err) {
    toast(err.message, 'error');
  }
}

let dailyData = null;

function renderDaily(data) {
  const card = qs('#daily-card');
  qs('#daily-streak').textContent = `${data.stats.streak || App.user.streak} day streak`;
  if (data.daily_challenge_completed) {
    card.append(el('p', { class: 'tag tag-success', style: { marginTop: '8px', display: 'inline-block' }, text: 'Completed today - streak secured' }));
    return;
  }
  api.get('/daily').then(daily => {
    dailyData = daily;
    const ch = daily.challenge;
    if (ch.code) {
      card.append(el('div', { class: 'code-sample small', style: { margin: '10px 0' } }));
      card.lastChild.innerHTML = highlight(ch.code || '', ch.type === 'mcq' ? '' : daily.lesson?.language);
      if (ch.question_hint) {
        card.append(el('p', { class: 'muted small', text: ch.question_hint }));
      }
    }

    let collect;
    if (ch.type === 'mcq') {
      let selected = null;
      const list = el('div');
      (ch.options || []).forEach((opt, i) => {
        const row = el('div', { class: 'option-row' },
          el('span', { class: 'tag', text: String.fromCharCode(65 + i) }),
          el('span', { class: 'small code-sample', style: { background: 'transparent', padding: '0' }, text: opt }));
        row.addEventListener('click', () => {
          [...list.children].forEach(r => r.classList.remove('selected'));
          row.classList.add('selected');
          selected = i;
        });
        list.append(row);
      });
      card.append(list);
      collect = () => selected === null ? null : String(selected);
    } else if (['complete', 'fix', 'order'].includes(ch.type)) {
      card.append(el('p', { class: 'muted small', text: 'This challenge needs the editor.' }));
      card.append(el('a', { class: 'btn btn-primary btn-sm', href: `/lesson?id=${daily.lesson.id}`, text: 'Open in editor' }));
      return;
    } else {
      const answerInput = el('textarea', { rows: 2, placeholder: 'Type your answer...', style: { marginBottom: '10px' } });
      card.append(answerInput);
      collect = () => answerInput.value.trim() || null;
    }

    const submitBtn = el('button', { class: 'btn btn-primary btn-sm', text: 'Submit answer' });
    submitBtn.addEventListener('click', async () => {
      const answer = collect();
      if (answer === null) {
        toast('Pick or type an answer first.', 'warning');
        return;
      }
      submitBtn.disabled = true;
      try {
        const res = await api.post(`/challenges/${ch.id}/submit`, { answer });
        if (res.passed) {
          playCorrect();
          toast(`Streak secured! +${res.xp_awarded} XP`, 'success');
          location.reload();
        } else {
          playWrong();
          toast('Not quite. Try again!', 'error');
          submitBtn.disabled = false;
        }
      } catch (err) {
        submitBtn.disabled = false;
        toast(err.message, 'error');
      }
    });
    card.append(submitBtn);
  }).catch(() => {});
}

function renderRecommended(lesson) {
  const card = qs('#recommended-card');
  if (!lesson) {
    card.append(el('p', { class: 'small', text: 'All lessons complete. You are a true polyglot!' }));
    return;
  }
  const langMeta = App.languages.find(l => l.slug === lesson.language);
  card.innerHTML = '';
  card.append(
    el('h3', { text: 'Up next' }),
    el('p', { class: 'small' },
      el('span', { class: 'lang-dot', style: { background: langMeta?.color, display: 'inline-block', marginRight: '8px' } }),
      el('strong', { text: `Level ${lesson.level_num}: ${lesson.title}` })),
    el('a', { class: 'btn btn-primary btn-sm', href: `/lesson?id=${lesson.id}`, text: 'Continue learning' })
  );
}

function setupResumeButton() {
  qs('#resume-btn').addEventListener('click', async () => {
    openModal('Progress resume', (inner, close) => {
      inner.append(el('p', { class: 'muted small', text: 'Generating your PDF resume. This usually takes a few seconds.' }));
      const statusLine = el('p', { class: 'small', text: 'Queued...' });
      inner.append(statusLine);
      api.post('/export/resume')
        .then(({ job_id }) => pollJob(job_id, statusLine))
        .catch(err => {
          statusLine.textContent = err.message;
        });
      function pollJob(jobId, line) {
        const tick = async () => {
          try {
            const st = await api.get(`/export/${jobId}`);
            if (st.status === 'done' && st.download_url) {
              line.innerHTML = '';
              line.append(el('a', { class: 'btn btn-primary btn-sm', href: st.download_url, target: '_blank', rel: 'noopener', text: 'Download PDF' }));
              return;
            }
            if (st.status === 'error') {
              line.textContent = 'Generation failed. Please try again later.';
              return;
            }
            setTimeout(tick, 2500);
          } catch (err) {
            line.textContent = err.message;
          }
        };
        setTimeout(tick, 2000);
      }
    });
  });
}

init().catch(() => {});
