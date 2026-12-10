import { requireLogin, renderShell } from '../shell.js';
import { api } from '../api.js';
import { icon, el, qs } from '../ui.js';

function download(blob, name) {
  const url = URL.createObjectURL(blob);
  const link = el('a', { href: url, download: name });
  document.body.append(link);
  link.click(); link.remove();
  setTimeout(() => URL.revokeObjectURL(url), 5000);
}

async function init() {
  await requireLogin();
  renderShell('/shop');
  const root = qs('#page-root');
  const balance = el('span', { class: 'xp-pill', id: 'shop-balance' });
  root.append(el('div', { class: 'page-head' }, el('div', {}, el('p', { class: 'eyebrow', text: 'LEARN. EARN. KEEP BUILDING.' }), el('h1', { class: 'page-title', text: 'Tools for your next breakthrough.' }), el('p', { class: 'page-sub', text: 'Reference packs, debugging guides, full project workshops and study tools. Earn 20 coins per completed level. Every purchase is yours to keep.' })), balance));
  const search = el('input', { id: 'shop-search', type: 'search', placeholder: 'Search by language or tool', 'aria-label': 'Search shop items' });
  const filters = el('div', { class: 'shop-filters', 'aria-label': 'Shop categories' });
  const categories = [['all', 'Everything'], ['tools', 'Study tools'], ['reference', 'References'], ['debugging', 'Debugging'], ['projects', 'Project workshops'], ['workspace', 'Workspace']];
  let category = 'all', data;
  const status = el('p', { class: 'muted small', role: 'status', id: 'shop-status' });
  const grid = el('div', { class: 'shop-grid', id: 'shop-grid' });
  categories.forEach(([id, label]) => filters.append(el('button', { class: 'btn btn-sm', type: 'button', 'aria-pressed': id === category ? 'true' : 'false', 'data-filter': id, text: label, onclick: () => { category = id; [...filters.children].forEach(b => b.setAttribute('aria-pressed', String(b.dataset.filter === id))); render(); } })));
  root.append(el('div', { class: 'shop-toolbar' }, search, el('a', { class: 'btn', href: '/tools', text: 'Open my study tools' })), filters, status, grid);
  search.addEventListener('input', () => render());
  function render() {
    if (!data) return;
    grid.replaceChildren();
    const items = [...data.items, { id: 'default', name: 'Original lime', description: 'The classic CodeEdu workspace.', category: 'workspace', accent: 'lime', price: 0, owned: true }].sort((a, b) => ((a.category === 'tools' ? '0' : a.category).localeCompare(b.category === 'tools' ? '0' : b.category)) || a.price - b.price || a.name.localeCompare(b.name));
    const visible = items.filter(item => (category === 'all' || item.category === category) && (item.name + ' ' + item.description).toLowerCase().includes(search.value.trim().toLowerCase()));
    if (!visible.length) grid.append(el('p', { class: 'muted', text: 'No items match your search.' }));
    visible.forEach(item => {
      const workspace = item.category === 'workspace';
      const equipped = workspace && data.accent === item.accent;
      const button = el('button', { class: item.owned ? 'btn' : 'btn btn-primary', disabled: equipped || (!item.owned && data.coins < item.price), text: equipped ? 'Equipped' : item.owned ? workspace ? 'Equip' : item.tool ? 'Open tool' : 'Download guide' : 'Buy · ' + item.price + ' coins' });
      button.addEventListener('click', async () => {
        button.disabled = true;
        try {
          if (!item.owned) {
            await api.post('/shop/purchase', { item_id: item.id });
            status.textContent = item.name + ' added to your library.';
          }
          if (workspace) {
            const result = await api.post('/shop/equip', { item_id: item.id });
            document.documentElement.dataset.accent = result.accent;
            status.textContent = item.name + ' equipped.';
          } else if (item.owned && item.tool) {
            location.href = '/tools?tool=' + item.tool;
            return;
          } else if (item.owned) {
            download(await api.download('/shop/resources/' + item.id), item.id + '.md');
            status.textContent = item.name + ' downloaded.';
          }
          await load();
        } catch (error) { status.textContent = error.message; button.disabled = false; }
      });
      const preview = workspace ? el('div', { class: 'shop-preview', 'data-accent': item.accent, 'aria-hidden': 'true' }, el('span', { class: 'small mono', text: 'WORKSPACE / ' + item.accent.toUpperCase() }), el('div', { class: 'shop-preview-line' }), el('div', { class: 'shop-preview-line short' }), el('span', { class: 'shop-preview-code', text: 'const future = build();' })) : el('div', { class: 'shop-resource-head' }, el('span', { class: 'mono small shop-item-label' }, icon({ reference: 'book-open', debugging: 'bug', projects: 'laptop-code', tools: 'toolbox' }[item.category] || 'code'), ' ' + (item.language ? item.language.toUpperCase() : 'STUDY TOOL')), el('span', { class: 'tag', text: item.owned ? 'Owned' : item.category === 'projects' ? '10 projects' : item.category === 'reference' ? '10 concepts' : item.category === 'debugging' ? '5 failure patterns' : 'Lifetime unlock' }));
      grid.append(el('article', { class: 'shop-item', 'data-item': item.id }, preview, el('div', { class: 'shop-item-body' }, el('h2', { text: item.name }), el('p', { class: 'muted small', text: item.description }), el('div', { class: 'shop-item-action' }, button, !item.owned && data.coins < item.price ? el('span', { class: 'muted small', text: 'Need ' + (item.price - data.coins) + ' more coins' }) : el('span', { class: 'small muted', text: workspace ? 'Profile and workspace' : item.tool ? 'Reusable tool' : 'Offline Markdown download' })))));
    });
  }
  async function load() {
    data = await api.get('/shop');
    balance.textContent = data.coins + ' coins available';
    qs('#coin-balance').textContent = data.coins + ' coins';
    render();
  }
  try { await load(); } catch (error) { status.textContent = error.message; }
}

init().catch(() => {});
