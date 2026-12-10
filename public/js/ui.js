export function qs(sel, root = document) {
  return root.querySelector(sel);
}

export function qsa(sel, root = document) {
  return [...root.querySelectorAll(sel)];
}

export function el(tag, attrs = {}, ...children) {
  const node = document.createElement(tag);
  for (const [key, value] of Object.entries(attrs)) {
    if (value === null || value === undefined || value === false) continue;
    if (key === 'class') node.className = value;
    else if (key === 'text') node.textContent = value;
    else if (key === 'html') node.textContent = value;
    else if (key === 'style' && typeof value === 'object') Object.assign(node.style, value);
    else if (key.startsWith('on') && typeof value === 'function') {
      node.addEventListener(key.slice(2).toLowerCase(), value);
    } else if (['href', 'src'].includes(key) && /^\s*(?:javascript|vbscript):/i.test(String(value))) {
      continue;
    } else if (key === 'dataset') {
      Object.assign(node.dataset, value);
    } else if (key in node) {
      try {
        node[key] = value;
      } catch {
        node.setAttribute(key, value);
      }
    } else {
      node.setAttribute(key, String(value));
    }
  }
  for (const child of children.flat()) {
    if (child === null || child === undefined || child === false) continue;
    node.append(child.nodeType ? child : document.createTextNode(String(child)));
  }
  return node;
}

export function toast(message, type = 'info', duration = 3200) {
  let stack = qs('.toast-stack');
  if (!stack) {
    stack = el('div', { class: 'toast-stack' });
    document.body.append(stack);
  }
  const item = el('div', { class: `toast ${type}`, role: 'status', text: message });
  stack.append(item);
  setTimeout(() => {
    item.style.opacity = '0';
    item.style.transition = 'opacity 300ms ease';
    setTimeout(() => item.remove(), 320);
  }, duration);
}

export function confirmDialog(title, message, confirmLabel = 'Confirm') {
  return new Promise(resolve => {
    openModal(title, (inner, close) => {
      inner.append(el('p', { text: message }));
      const row = el('div', { style: { display: 'flex', gap: '10px', justifyContent: 'flex-end' } });
      row.append(
        el('button', { class: 'btn btn-ghost', text: 'Cancel', onclick: () => { close(); resolve(false); } }),
        el('button', { class: 'btn btn-danger', text: confirmLabel, onclick: () => { close(); resolve(true); } })
      );
      inner.append(row);
    });
  });
}

export function openModal(title, build, { large = false } = {}) {
  const backdrop = el('div', { class: 'modal-backdrop' });
  const modal = el('div', { class: large ? 'modal modal-lg' : 'modal', role: 'dialog', 'aria-modal': 'true', 'aria-label': title, tabindex: '-1' });
  const head = el('div', { class: 'modal-head' });
  head.append(el('h3', { text: title }));
  const closeBtn = el('button', { class: 'icon-btn', 'aria-label': 'Close dialog', onclick: () => close() });
  closeBtn.innerHTML = '<i class="fas fa-times"></i>';
  head.append(closeBtn);
  const inner = el('div');
  modal.append(head, inner);
  backdrop.append(modal);
  backdrop.addEventListener('click', e => {
    if (e.target === backdrop) close();
  });
  document.body.append(backdrop);
  requestAnimationFrame(() => {
    backdrop.classList.add('open');
    const first = modal.querySelector('input, textarea, select, button:not(.icon-btn)');
    if (first) first.focus();
  });
  let lastFocus = document.activeElement;
  const onKey = event => {
    if (event.key === 'Escape') close();
    if (event.key !== 'Tab') return;
    const controls = [...modal.querySelectorAll('button, a[href], input, select, textarea, [tabindex="0"]')].filter(node => !node.disabled && node.getClientRects().length);
    const first = controls[0], last = controls.at(-1);
    if (event.shiftKey && (document.activeElement === first || document.activeElement === modal)) { event.preventDefault(); last?.focus(); }
    else if (!event.shiftKey && document.activeElement === last) { event.preventDefault(); first?.focus(); }
  };
  document.addEventListener('keydown', onKey);
  function close() {
    document.removeEventListener('keydown', onKey);
    backdrop.classList.remove('open');
    setTimeout(() => backdrop.remove(), 180);
    if (lastFocus && lastFocus.focus) lastFocus.focus();
  }
  build(inner, close);
  return { close };
}

export function timeAgo(iso) {
  const seconds = Math.max(1, Math.floor((Date.now() - new Date(/(?:Z|[+-]\d\d:\d\d)$/.test(iso) ? iso : iso + 'Z').getTime()) / 1000));
  const steps = [
    [31536000, 'y'], [2592000, 'mo'], [604800, 'w'], [86400, 'd'], [3600, 'h'], [60, 'm']
  ];
  for (const [secs, label] of steps) {
    if (seconds >= secs) return `${Math.floor(seconds / secs)}${label} ago`;
  }
  return 'just now';
}

export function debounce(fn, ms = 250) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), ms);
  };
}

export function spinner(text = 'Loading...') {
  return el('div', { class: 'skeleton', style: { minHeight: '120px' } }, el('span', { class: 'muted small', text }));
}

export function applyStoredTheme() {
  const theme = localStorage.getItem('code-edu-theme');
  const resolved =
    theme ||
    (window.matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark');
  document.documentElement.dataset.theme = resolved;
}

export function toggleTheme() {
  const current = document.documentElement.dataset.theme === 'dark' ? 'light' : 'dark';
  document.documentElement.dataset.theme = current;
  localStorage.setItem('code-edu-theme', current);
  window.dispatchEvent(new CustomEvent('themechange', { detail: current }));
  return current;
}

export function userName(user) {
  const name = el('span', { class: 'user-name' });
  if (['admin', 'owner'].includes(user?.role)) name.append(el('span', { class: 'role-badge role-' + user.role, text: user.role.toUpperCase() }));
  name.append(document.createTextNode(user?.username || 'Unknown'));
  return name;
}

export function icon(name) {
  return el('i', { class: 'fa-solid fa-' + name, 'aria-hidden': 'true' });
}
