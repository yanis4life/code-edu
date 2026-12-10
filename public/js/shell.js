import { api, getToken } from './api.js';
import { icon, userName, el, qs, qsa, applyStoredTheme, toggleTheme, timeAgo, toast, debounce } from './ui.js';

applyStoredTheme();

var LANGUAGES = [
  { slug: 'javascript', name: 'JavaScript', color: '#f0db4f', icon: 'fab fa-js' },
  { slug: 'python', name: 'Python', color: '#4b8bbe', icon: 'fab fa-python' },
  { slug: 'html', name: 'HTML', color: '#e34c26', icon: 'fab fa-html5' },
  { slug: 'css', name: 'CSS', color: '#264de4', icon: 'fab fa-css3-alt' },
  { slug: 'sql', name: 'SQL', color: '#00758f', icon: 'fas fa-database' },
  { slug: 'php', name: 'PHP', color: '#777bb3', icon: 'fab fa-php' },
  { slug: 'java', name: 'Java', color: '#f89820', icon: 'fab fa-java' },
  { slug: 'kotlin', name: 'Kotlin', color: '#7f52ff', icon: 'fas fa-code' },
  { slug: 'xml', name: 'XML', color: '#ff6600', icon: 'fas fa-tag' }
];

var NAV = [
  { href: '/dashboard', label: 'Dashboard', icon: 'chart-line' },
  { href: '/languages', label: 'Courses', icon: 'book-open' },
  { href: '/leaderboard', label: 'Leaderboard', icon: 'ranking-star' },
  { href: '/duel', label: 'Duels', icon: 'bolt' },
  { href: '/contests', label: 'Contests', icon: 'trophy' },
  { href: '/snippets', label: 'Snippets', icon: 'code' },
  { href: '/messages', label: 'Messages', icon: 'comments' },
  { href: '/friends', label: 'Friends', icon: 'user-group' },
  { href: '/projects', label: 'Projects', icon: 'folder-open' },
  { href: '/ai', label: 'AI tutor', icon: 'robot' },
  { href: '/shop', label: 'Shop', icon: 'bag-shopping' },
  { href: '/tools', label: 'Study tools', icon: 'toolbox' }
];

function faIcon(name) {
  var map = {
    menu: 'bars',
    search: 'search',
    moon: 'moon',
    bell: 'bell',
    close: 'times'
  };
  var i = document.createElement('i');
  i.className = 'fas fa-' + (map[name] || name);
  return i;
}

export var App = {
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
    var me = await api.get('/auth/me');
    App.user = me.user;
    document.documentElement.dataset.accent = me.user.accent || 'lime';
    App.unread = me.unread_notifications;
    return me;
  } catch (err) {
    location.href = '/login';
    throw new Error('redirecting');
  }
}

export function renderShell(activePath) {
  var skip = el('a', { class: 'skip-link', href: '#page-root', text: 'Skip to content' });
  document.body.prepend(skip);

  applyStoredTheme();
  var layout = el('div', { class: 'app-layout' });
  var backdrop = el('div', { class: 'sidebar-backdrop' });
  var sidebar = buildSidebar(activePath);
  var mqNav = matchMedia('(max-width: 900px)');
  var mainWrap = el('div', { class: 'main-wrap' });
  var topbar = buildTopbar();
  var content = qs('main.content') || (function() {
    var m = el('main', { class: 'content', id: 'page-root' });
    document.body.append(m);
    return m;
  })();

  content.replaceChildren();
  mainWrap.append(topbar, content);
  layout.append(sidebar, mainWrap);
  document.body.append(backdrop);
  document.body.prepend(layout);

  var menuBtn = qs('.menu-toggle');
  if (menuBtn) {
    menuBtn.addEventListener('click', function() {
      var opened = sidebar.classList.toggle('open');
      backdrop.classList.toggle('open', opened);
      menuBtn.setAttribute('aria-expanded', String(opened));
      if (opened) sidebar.querySelector('a').focus();
    });
  }
  var closeMobileNav = function() {
    sidebar.classList.remove('open');
    backdrop.classList.remove('open');
    menuBtn?.setAttribute('aria-expanded', 'false');
  };
  backdrop.addEventListener('click', closeMobileNav);
  document.addEventListener('keydown', function(e) {
    if (e.key === 'Escape') closeMobileNav();
  });
  mqNav.addEventListener('change', function(e) {
    if (e.matches) closeMobileNav();
    else {
      sidebar.classList.remove('open');
      backdrop.classList.remove('open');
    }
  });
  qsa('a.side-link', sidebar).forEach(function(a) { a.addEventListener('click', closeMobileNav); });

  startNotificationPolling();
}

function buildSidebar(activePath) {
  var sidebar = el('aside', { class: 'sidebar', id: 'sidebar', 'aria-label': 'Main navigation' });
  sidebar.append(
    el('a', { class: 'sidebar-logo', href: '/dashboard' },
      el('img', { class: 'brand-logo-mark', src: '/images/codeedu-mark.svg', alt: '', width: 36, height: 36 }),
      el('span', { text: 'CodeEdu' })
    )
  );

  var navItems = NAV.slice();
  if (['admin', 'owner'].includes(App.user?.role)) navItems.push({ href: '/admin', label: 'Admin', icon: 'shield-halved' });
  navItems.forEach(function(item) {
    sidebar.append(
      el('a', {
        class: 'side-link' + (activePath === item.href ? ' active' : ''),
        href: item.href,
        'aria-current': activePath === item.href ? 'page' : null
      }, icon(item.icon), el('span', { text: item.label }))
    );
  });

  var langSection = el('div', { class: 'side-section' }, el('span', { text: 'Languages' }));
  var collapseBtn = el('button', { 'aria-label': 'Toggle language navigation', 'aria-expanded': 'true', class: 'icon-btn', style: { width: '24px', height: '24px', fontSize: '13px' }, text: '\u2212' });
  var langBox = el('div', { class: 'side-langs' });
  collapseBtn.addEventListener('click', function() {
    langBox.classList.toggle('collapsed');
    collapseBtn.setAttribute('aria-expanded', String(!langBox.classList.contains('collapsed')));
    collapseBtn.textContent = langBox.classList.contains('collapsed') ? '+' : '\u2212';
  });
  langSection.append(collapseBtn);
  sidebar.append(langSection);

  LANGUAGES.forEach(function(lang) {
    langBox.append(
      el('a', { class: 'side-link', href: '/languages#' + lang.slug },
        el('span', { class: 'lang-dot', style: { background: lang.color } }),
        el('span', { text: lang.name })
      )
    );
  });
  sidebar.append(langBox);

  var footer = el('div', { class: 'sidebar-footer' });
  footer.append(
    el('div', { class: 'sidebar-identity' }, userName(App.user)),
    el('a', { class: 'side-link', href: '/profile' },
      el('span', { text: 'Profile & Settings' })),
    el('a', { class: 'side-link', href: '/', onclick: async function(e) { e.preventDefault(); await api.logout(); location.href = '/'; } },
      el('span', { text: 'Sign out' }))
  );
  sidebar.append(footer);
  return sidebar;
}

function buildTopbar() {
  var topbar = el('div', { class: 'topbar' });
  var menuBtn = el('button', { class: 'icon-btn menu-toggle', title: 'Menu', 'aria-label': 'Open navigation', 'aria-expanded': 'false', 'aria-controls': 'sidebar' });
  menuBtn.append(faIcon('menu'));
  topbar.append(menuBtn);

  var searchWrap = buildSearch();
  topbar.append(searchWrap);

  var actions = el('div', { class: 'topbar-actions' });
  var streak = el('span', { class: 'xp-pill streak-flame topbar-stat', title: 'Day streak' });
  streak.textContent = (App.user ? App.user.streak : 0) + 'd streak';
  var xpPill = el('span', { class: 'xp-pill topbar-stat' });
  xpPill.textContent = (App.user ? App.user.xp : 0) + ' XP';
  var coins = el('a', { class: 'xp-pill', id: 'coin-balance', href: '/shop', text: (App.user?.coins || 0) + ' coins' });
  actions.append(streak, xpPill, coins);

  var themeBtn = el('button', { class: 'icon-btn', title: 'Toggle theme', 'aria-label': 'Toggle theme' });
  themeBtn.append(faIcon('moon'));
  themeBtn.addEventListener('click', function() { toggleTheme(); });
  var bell = el('button', { class: 'icon-btn', title: 'Notifications', 'aria-label': 'Notifications' });
  bell.append(faIcon('bell'));
  var badgeDot = el('span', { class: 'badge-dot', text: String(App.unread || ''), style: { display: App.unread ? 'grid' : 'none' } });
  bell.append(badgeDot);

  var notifPanel = el('div', { class: 'notifications-panel' });
  bell.addEventListener('click', async function() {
    notifPanel.classList.toggle('open');
    if (notifPanel.classList.contains('open')) {
      notifPanel.innerHTML = '';
      notifPanel.append(el('div', { class: 'muted small', style: { padding: '12px 16px' }, text: 'Loading...' }));
      try {
        var data = await api.get('/notifications');
        notifPanel.innerHTML = '';
        if (!data.notifications.length) {
          notifPanel.append(el('div', { class: 'muted small', style: { padding: '16px' }, text: 'No notifications yet.' }));
        }
        data.notifications.forEach(function(n) {
          notifPanel.append(
            el('div', { class: 'notif-item' + (n.read_at ? '' : ' unread') },
              el('div', { class: 'notif-title', text: n.title }),
              n.body ? el('div', { class: 'notif-body', text: n.body }) : null,
              el('div', { class: 'notif-time', text: timeAgo(n.created_at) })
            )
          );
        });
        await api.post('/notifications/read').catch(function() {});
        badgeDot.style.display = 'none';
        App.unread = 0;
      } catch (err) {
        notifPanel.innerHTML = '';
        notifPanel.append(el('div', { class: 'muted small', style: { padding: '16px' }, text: 'Could not load notifications.' }));
      }
    }
  });

  document.addEventListener('click', function(e) {
    if (!notifPanel.contains(e.target) && !bell.contains(e.target)) notifPanel.classList.remove('open');
  });

  var avatarImg = el('img', { class: 'avatar', alt: 'Your avatar', src: App.user ? App.user.avatar_url || fallbackAvatar(App.user.username) : fallbackAvatar() });
  avatarImg.style.cursor = 'pointer';
  avatarImg.addEventListener('click', function() { location.href = '/profile'; });
  actions.append(themeBtn, bell, el('a', { href: '/profile', 'aria-label': 'Your profile', class: 'profile-link' }, avatarImg));
  topbar.append(actions);
  topbar.append(notifPanel);
  return topbar;
}

export function fallbackAvatar(username) {
  var initial = (username || '?')[0].toUpperCase().replace(/[<>&]/g, '');
  var svg = '<svg xmlns="http://www.w3.org/2000/svg" width="72" height="72"><rect width="72" height="72" rx="36" fill="#241d16"/><text x="36" y="47" font-family="system-ui" font-size="30" font-weight="700" fill="#b3a894" text-anchor="middle">' + initial + '</text></svg>';
  return 'data:image/svg+xml;charset=utf-8,' + encodeURIComponent(svg);
}

function buildSearch() {
  var wrap = el('div', { class: 'search-box' });
  var input = el('input', { type: 'search', 'aria-label': 'Search lessons, users and snippets', placeholder: 'Search your next lesson', autocomplete: 'off' });
  var icon = el('span', { class: 'search-icon' });
  icon.append(faIcon('search'));
  var results = el('div', { class: 'search-results' });
  wrap.append(icon, input, results);

  var runSearch = debounce(async function() {
    var q = input.value.trim();
    if (q.length < 2) {
      results.classList.remove('open');
      return;
    }
    try {
      var data = await api.get('/search?q=' + encodeURIComponent(q));
      results.innerHTML = '';
      var groups = [
        ['Lessons', data.lessons.map(function(l) { return { label: l.title, sub: l.language, href: '/lesson?id=' + l.id }; })],
        ['Users', data.users.map(function(u) { return { label: u.username, role: u.role, sub: u.xp + ' XP', href: '/profile?u=' + encodeURIComponent(u.username) }; })],
        ['Snippets', data.snippets.map(function(s) { return { label: s.title, sub: s.language, href: '/snippets#snippet-' + s.id }; })],
        ['Challenges', data.challenges.map(function(ch) { return { label: ch.prompt.slice(0, 70), sub: ch.language, href: '/lesson?id=' + (ch.lesson_id || '') }; })]
      ];
      var any = false;
      groups.forEach(function(group) {
        var title = group[0], items = group[1];
        if (!items.length) return;
        any = true;
        results.append(el('div', { class: 'search-group', text: title }));
        items.forEach(function(item) {
          results.append(
            el('a', { class: 'search-item', href: item.href },
              el('div', {}, el('strong', {}, userName({ username: item.label, role: item.role })), el('span', { class: 'tag', style: { marginLeft: '8px' }, text: item.sub })))
          );
        });
      });
      if (!any) results.append(el('div', { class: 'muted small', style: { padding: '14px' }, text: 'No matches.' }));
      results.classList.add('open');
    } catch (err) {}
  }, 280);

  input.addEventListener('input', runSearch);
  document.addEventListener('click', function(e) {
    if (!wrap.contains(e.target)) results.classList.remove('open');
  });
  return wrap;
}

function startNotificationPolling() {
  if (!getToken()) return;
  var lastId = null;
  var poll = async function() {
    if (document.hidden || !getToken()) return;
    try {
      var data = await api.get('/notifications' + (lastId === null ? '' : '?since_id=' + lastId));
      var notifications = data.notifications || [];
      if (lastId !== null) notifications.forEach(function(n) { toast(n.title, 'info'); });
      lastId = Math.max(lastId || 0, ...notifications.map(function(n) { return n.id; }));
    } catch {}
  };
  poll();
  setInterval(poll, 60000);
}
