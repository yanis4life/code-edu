import { api, getToken } from './api.js';
import { el, qs, qsa, applyStoredTheme, toggleTheme, timeAgo, toast, debounce } from './ui.js';
import { playClick } from './audio.js';

applyStoredTheme();

const LANGUAGES = [
  { slug: 'javascript', name: 'JavaScript', color: '#f0db4f' },
  { slug: 'python', name: 'Python', color: '#4b8bbe' },
  { slug: 'html', name: 'HTML', color: '#e34c26' },
  { slug: 'css', name: 'CSS', color: '#264de4' },
  { slug: 'sql', name: 'SQL', color: '#00758f' },
  { slug: 'php', name: 'PHP', color: '#777bb3' },
  { slug: 'java', name: 'Java', color: '#f89820' },
  { slug: 'kotlin', name: 'Kotlin', color: '#7f52ff' },
  { slug: 'xml', name: 'XML', color: '#ff6600' }
];

const NAV = [
  { href: '/dashboard', label: 'Dashboard' },
  { href: '/languages', label: 'Courses' },
  { href: '/leaderboard', label: 'Leaderboard' },
  { href: '/duel', label: 'Duels' },
  { href: '/contests', label: 'Contests' },
  { href: '/snippets', label: 'Snippets' },
  { href: '/messages', label: 'Messages' },
  { href: '/friends', label: 'Friends' },
  { href: '/projects', label: 'Projects' }
];

function svgIcon(name) {
  const paths = {
    menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
    search: '<circle cx="11" cy="11" r="7"/><path d="m20 20-3.5-3.5"/>',
    moon: '<path d="M21 13A8.5 8.5 0 0 1 11 3a7.5 7.5 0 1 0 10 10Z"/>',
    bell: '<path d="M6 9a6 6 0 1 1 12 0c0 5 2 6 2 6H4s2-1 2-6Z"/><path d="M10 19a2 2 0 0 0 4 0"/>',
    close: '<path d="m6 6 12 12M18 6 6 18"/>'
  };
  const wrap = document.createElement('span');
  wrap.innerHTML = `<svg class="icon-svg" viewBox="0 0 24 24" aria-hidden="true">${paths[name]}</svg>`;
  return wrap;
}

export const App = {
  user: null,
  unread: 0,
  languages: LANGUAGES
};

export async function requireLogin() {
  if (!getToken()) {
    location.href = '/login';
    throw new Error('redirecting');
  }
  try {
    const me = await api.get('/auth/me');
    App.user = me.user;
    App.unread = me.unread_notifications;
    return me;
  } catch (err) {
    location.href = '/login';
    throw new Error('redirecting');
  }
}

export function renderShell(activePath) {
  const skip = el('a', { class: 'skip-link', href: '#page-root', text: 'Skip to content' });
  document.body.prepend(skip);

  const layout = el('div', { class: 'app-layout' });

  const backdrop = el('div', { class: 'sidebar-backdrop' });
  const sidebar = buildSidebar(activePath);
  const mqNav = matchMedia('(max-width: 900px)');
  if (mqNav.matches) sidebar.classList.add('collapsed');
  const mainWrap = el('div', { class: 'main-wrap' });
  const topbar = buildTopbar();
  const content = qs('main.content') || (() => {
    const m = el('main', { class: 'content', id: 'page-root' });
    document.body.append(m);
    return m;
  })();

  mainWrap.append(topbar, content);
  layout.append(sidebar, mainWrap);
  document.body.append(backdrop);
  document.body.prepend(layout);

  const closeMobileNav = () => {
    sidebar.classList.add('collapsed');
    backdrop.classList.remove('open');
  };
  const menuBtn = qs('.menu-toggle');
  if (menuBtn) {
    menuBtn.addEventListener('click', () => {
      const open = !sidebar.classList.contains('collapsed');
      sidebar.classList.toggle('collapsed', open);
      backdrop.classList.toggle('open', !open);
    });
  }
  backdrop.addEventListener('click', closeMobileNav);
  document.addEventListener('keydown', e => {
    if (e.key === 'Escape') closeMobileNav();
  });
  mqNav.addEventListener('change', e => {
    if (e.matches) closeMobileNav();
    else {
      sidebar.classList.remove('collapsed');
      backdrop.classList.remove('open');
    }
  });
  qsa('a.side-link', sidebar).forEach(a => a.addEventListener('click', closeMobileNav));

  startNotificationPolling();
}

function buildSidebar(activePath) {
  const sidebar = el('aside', { class: 'sidebar' });
  sidebar.append(
    el('a', { class: 'sidebar-logo', href: '/dashboard' },
      el('span', { class: 'logo-mark', text: '</>' }),
      el('span', { text: 'CodeQuest' })
    )
  );

  for (const item of NAV) {
    sidebar.append(
      el('a', {
        class: `side-link${activePath === item.href ? ' active' : ''}`,
        href: item.href
      }, item.label)
    );
  }

  const langSection = el('div', { class: 'side-section' }, el('span', { text: 'Languages' }));
  const collapseBtn = el('button', { class: 'icon-btn', style: { width: '24px', height: '24px', fontSize: '13px' }, text: '\u2212' });
  const langBox = el('div', { class: 'side-langs' });
  collapseBtn.addEventListener('click', () => {
    langBox.classList.toggle('collapsed');
    collapseBtn.textContent = langBox.classList.contains('collapsed') ? '+' : '\u2212';
  });
  langSection.append(collapseBtn);
  sidebar.append(langSection);

  for (const lang of LANGUAGES) {
    langBox.append(
      el('a', { class: 'side-link', href: `/languages#${lang.slug}` },
        el('span', { class: 'lang-dot', style: { background: lang.color } }),
        el('span', { text: lang.name })
      )
    );
  }
  sidebar.append(langBox);

  const footer = el('div', { class: 'sidebar-footer' });
  footer.append(
    el('a', { class: 'side-link', href: '/profile' },
      el('span', { text: 'Profile & Settings' })),
    el('a', { class: 'side-link', href: '/', onclick: async e => { e.preventDefault(); await api.logout(); location.href = '/'; } },
      el('span', { text: 'Sign out' }))
  );
  sidebar.append(footer);
  return sidebar;
}

function buildTopbar() {
  const topbar = el('div', { class: 'topbar' });

  const menuBtn = el('button', { class: 'icon-btn menu-toggle mobile-only', title: 'Menu', 'aria-label': 'Menu' });
  menuBtn.append(svgIcon('menu'));
  topbar.append(menuBtn);

  const searchWrap = buildSearch();
  topbar.append(searchWrap);

  const actions = el('div', { class: 'topbar-actions' });
  const streak = el('span', { class: 'xp-pill streak-flame topbar-stat', title: 'Day streak' });
  streak.textContent = `${App.user?.streak ?? 0}d streak`;
  const xpPill = el('span', { class: 'xp-pill topbar-stat' });
  xpPill.textContent = `${App.user?.xp ?? 0} XP`;
  actions.append(streak, xpPill);

  const themeBtn = el('button', { class: 'icon-btn', title: 'Toggle theme', 'aria-label': 'Toggle theme' });
  themeBtn.append(svgIcon('moon'));
  themeBtn.addEventListener('click', () => toggleTheme());
  const bell = el('button', { class: 'icon-btn', title: 'Notifications', 'aria-label': 'Notifications' });
  bell.append(svgIcon('bell'));
  const badgeDot = el('span', { class: 'badge-dot', text: String(App.unread || ''), style: { display: App.unread ? 'grid' : 'none' } });
  bell.append(badgeDot);

  const notifPanel = el('div', { class: 'notifications-panel' });
  bell.addEventListener('click', async () => {
    notifPanel.classList.toggle('open');
    if (notifPanel.classList.contains('open')) {
      notifPanel.innerHTML = '';
      notifPanel.append(el('div', { class: 'muted small', style: { padding: '12px 16px' }, text: 'Loading...' }));
      try {
        const data = await api.get('/notifications');
        notifPanel.innerHTML = '';
        if (!data.notifications.length) {
          notifPanel.append(el('div', { class: 'muted small', style: { padding: '16px' }, text: 'No notifications yet.' }));
        }
        for (const n of data.notifications) {
          notifPanel.append(
            el('div', { class: `notif-item${n.read_at ? '' : ' unread'}` },
              el('div', { class: 'notif-title', text: n.title }),
              n.body ? el('div', { class: 'notif-body', text: n.body }) : null,
              el('div', { class: 'notif-time', text: timeAgo(n.created_at) })
            )
          );
        }
        await api.post('/notifications/read').catch(() => {});
        badgeDot.style.display = 'none';
        App.unread = 0;
      } catch {
        notifPanel.innerHTML = '';
        notifPanel.append(el('div', { class: 'muted small', style: { padding: '16px' }, text: 'Could not load notifications.' }));
      }
    }
  });

  document.addEventListener('click', e => {
    if (!notifPanel.contains(e.target) && e.target !== bell) notifPanel.classList.remove('open');
  });

  const avatarImg = el('img', { class: 'avatar', alt: 'Your avatar', src: App.user?.avatar_url || fallbackAvatar(App.user?.username) });
  avatarImg.style.cursor = 'pointer';
  avatarImg.addEventListener('click', () => { location.href = '/profile'; });
  actions.append(themeBtn, bell, avatarImg);
  topbar.append(actions);
  topbar.append(notifPanel);
  return topbar;
}

export function fallbackAvatar(username) {
  const initial = encodeURIComponent((username || '?')[0].toUpperCase());
  const svg = '<svg xmlns="http://www.w3.org/2000/svg" width="72" height="72"><rect width="72" height="72" rx="36" fill="#241d16"/><text x="36" y="47" font-family="system-ui" font-size="30" font-weight="700" fill="#b3a894" text-anchor="middle">' + initial + '</text></svg>';
  return 'data:image/svg+xml;utf8,' + svg;
}

function buildSearch() {
  const wrap = el('div', { class: 'search-box' });
  const input = el('input', { type: 'search', placeholder: 'Search lessons, users, snippets...', autocomplete: 'off' });
  const icon = el('span', { class: 'search-icon' });
  icon.append(svgIcon('search'));
  const results = el('div', { class: 'search-results' });
  wrap.append(icon, input, results);

  const runSearch = debounce(async () => {
    const q = input.value.trim();
    if (q.length < 2) {
      results.classList.remove('open');
      return;
    }
    try {
      const data = await api.get(`/search?q=${encodeURIComponent(q)}`);
      results.innerHTML = '';
      const groups = [
        ['Lessons', data.lessons.map(l => ({ label: `${l.title}`, sub: l.language, href: `/lesson?id=${l.id}` }))],
        ['Users', data.users.map(u => ({ label: u.username, sub: `${u.xp} XP`, href: `/profile?u=${encodeURIComponent(u.username)}` }))],
        ['Snippets', data.snippets.map(s => ({ label: s.title, sub: s.language, href: `/snippets#snippet-${s.id}` }))],
        ['Challenges', data.challenges.map(ch => ({ label: ch.prompt.slice(0, 70), sub: ch.language, href: `/lesson?id=${ch.lesson_id ?? ''}` }))]
      ];
      let any = false;
      for (const [title, items] of groups) {
        if (!items.length) continue;
        any = true;
        results.append(el('div', { class: 'search-group', text: title }));
        for (const item of items) {
          results.append(
            el('a', { class: 'search-item', href: item.href },
              el('div', {}, el('strong', { text: item.label }), el('span', { class: 'tag', style: { marginLeft: '8px' }, text: item.sub })))
          );
        }
      }
      if (!any) results.append(el('div', { class: 'muted small', style: { padding: '14px' }, text: 'No matches.' }));
      results.classList.add('open');
    } catch {}
  }, 280);

  input.addEventListener('input', runSearch);
  document.addEventListener('click', e => {
    if (!wrap.contains(e.target)) results.classList.remove('open');
  });
  return wrap;
}

function startNotificationPolling() {
  if (!window.EventSource || !getToken()) return;
  try {
    const es = new EventSource('/api/v1/events');
    es.addEventListener('notification', e => {
      try {
        const n = JSON.parse(e.data);
        toast(`${n.title}`, 'info');
      } catch {}
    });
    es.onerror = () => {
      es.close();
      setTimeout(startNotificationPolling, 15000);
    };
  } catch {}
}

export function initLandingPage() {
  const chips = qs('.lang-chips');
  if (!chips) return;
  LANGUAGES.forEach((lang, i) => {
    chips.append(
      el('span', {
        class: 'lang-chip',
        style: { animationDelay: `${i * 60}ms` }
      }, el('span', { class: 'lang-dot', style: { background: lang.color, marginRight: '8px' } }), lang.name)
    );
  });
}
