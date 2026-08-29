import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/languages');
  var root = qs('#page-root');

  root.append(
    el('div', { class: 'page-head' },
      el('div', {},
        el('h1', { class: 'page-title', text: 'Courses' }),
        el('p', { class: 'page-sub', text: 'Nine languages. Each level unlocks the next.' })))
  );

  var langData = await api.get('/dashboard');
  var treeData = await api.get('/skilltree').catch(function() { return { languages: [] }; });

  var byLang = Object.fromEntries(langData.courses.map(function(c) { return [c.language, c]; }));
  var grid = el('div', { class: 'grid grid-cards' });

  App.languages.forEach(function(lang) {
    var course = byLang[lang.slug] || { total_levels: 0, passed: 0, percent: 0 };
    var card = el('a', {
      class: 'card hoverable',
      href: '/lesson?lang=' + lang.slug,
      style: { textDecoration: 'none', color: 'inherit' },
      id: lang.slug
    });
    card.append(
      el('div', { style: { display: 'flex', justifyContent: 'space-between', alignItems: 'center' } },
        el('strong', {},
          el('span', { class: 'lang-dot', style: { background: lang.color, display: 'inline-block', marginRight: '8px' } }),
          lang.name),
        el('span', { class: 'tag ' + (course.percent === 100 ? 'tag-warning' : 'tag-brand'), text: course.percent + '%' })),
      el('div', { class: 'progress', style: { margin: '12px 0 6px' } }, el('span', { style: { width: course.percent + '%' } })),
      el('div', { class: 'muted small progress-label', text: course.passed + ' / ' + course.total_levels + ' levels' })
    );
    grid.append(card);
  });
  root.append(grid);

  var treeSection = el('div', { style: { marginTop: '36px' } },
    el('h2', {}, 'Skill tree'),
    el('p', { class: 'muted small', text: 'Mastery tiers: Novice, Apprentice at 20%, Adept at 50%, Master at 100%.' }));
  treeSection.append(buildSkillTree(treeData.languages));
  root.append(treeSection);
}

function buildSkillTree(mastery) {
  var langs = App.languages;
  var cols = Math.min(3, Math.ceil(langs.length / 3));
  var cellW = 170;
  var rowH = 110;
  var rows = Math.ceil(langs.length / cols);
  var width = cols * cellW + 60;
  var height = rows * rowH + 40;

  var svgNS = 'http://www.w3.org/2000/svg';
  var svg = document.createElementNS(svgNS, 'svg');
  svg.setAttribute('viewBox', '0 0 ' + width + ' ' + height);
  svg.setAttribute('width', '100%');
  svg.style.maxWidth = width + 'px';

  var positions = {};
  langs.forEach(function(lang, i) {
    var col = i % cols;
    var row = Math.floor(i / cols);
    var x = 50 + col * cellW + (row % 2 === 1 ? 40 : 0);
    var y = 45 + row * rowH;
    positions[lang.slug] = { x: x, y: y };
  });

  var masteryMap = Object.fromEntries((mastery || []).map(function(m) { return [m.language, m]; }));
  for (var i = 0; i < langs.length - 1; i++) {
    if ((i + 1) % cols !== 0) {
      var from = positions[langs[i].slug];
      var to = positions[langs[i + 1].slug];
      var path = document.createElementNS(svgNS, 'path');
      path.setAttribute('d', 'M' + from.x + ' ' + from.y + ' C ' + ((from.x + to.x) / 2) + ' ' + from.y + ', ' + ((from.x + to.x) / 2) + ' ' + to.y + ', ' + to.x + ' ' + to.y);
      path.setAttribute('class', 'skill-edge');
      svg.append(path);
    }
  }

  langs.forEach(function(lang) {
    var m = masteryMap[lang.slug] || { percent: 0 };
    var tierClass = m.percent >= 100 ? 'master' : m.percent >= 50 ? 'adept' : '';
    var pos = positions[lang.slug];

    var circle = document.createElementNS(svgNS, 'circle');
    circle.setAttribute('cx', pos.x);
    circle.setAttribute('cy', pos.y);
    circle.setAttribute('r', 26);
    circle.setAttribute('class', 'skill-node ' + tierClass);

    var label = document.createElementNS(svgNS, 'text');
    label.setAttribute('x', pos.x);
    label.setAttribute('y', pos.y - 34);
    label.setAttribute('class', 'skill-label');
    label.textContent = lang.name;

    var pct = document.createElementNS(svgNS, 'text');
    pct.setAttribute('x', pos.x);
    pct.setAttribute('y', pos.y + 5);
    pct.setAttribute('class', 'skill-label');
    pct.style.fontWeight = '700';
    pct.textContent = m.percent + '%';

    svg.append(circle, label, pct);
  });

  return el('div', { style: { overflowX: 'auto' } }, svg);
}

init().catch(function() {});