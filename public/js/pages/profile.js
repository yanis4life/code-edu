import { requireLogin, renderShell, App } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, confirmDialog, openModal } from '../ui.js';

const params = new URLSearchParams(location.search);
const viewUser = params.get('u');
const isOwn = !viewUser || viewUser === (App.user?.username);

async function init() {
  await requireLogin();
  renderShell('/profile');
  const root = qs('#page-root');

  const data = await api.get(`/users/${encodeURIComponent(viewUser || App.user.username)}`);
  const p = data.profile;

  root.append(el('div', { class: 'page-head' },
    el('div', {},
      el('h1', { class: 'page-title' }, p.username),
      el('p', { class: 'page-sub' }, `Level ${p.level} - joined ${new Date(p.created_at + 'Z').toLocaleDateString()}`)),
    isOwn ? el('button', { class: 'btn', id: 'export-btn', text: 'Export resume PDF' }) : friendButton(data.viewer_relation)
  ));

  root.append(buildHeaderCard(data));
  const grid = el('div', { class: 'grid', style: { gridTemplateColumns: 'minmax(0,1fr) minmax(280px,340px)', marginTop: '16px' } });
  if (window.innerWidth < 1000) grid.style.gridTemplateColumns = '1fr';
  grid.append(buildBadges(data.achievements), buildSideColumn());
  root.append(grid);
}

function friendButton(relation) {
  const btn = el('button', { class: 'btn btn-primary' });
  const username = params.get('u');
  async function refresh() {
    if (!relation) {
      btn.textContent = 'Add friend';
      btn.disabled = false;
      return;
    }
    if (relation.status === 'accepted') {
      btn.textContent = 'Remove friend';
      btn.disabled = false;
      return;
    }
    btn.textContent = relation.direction === 'incoming' ? 'Respond to request' : 'Request pending';
    btn.disabled = relation.direction === 'outgoing';
  }
  refresh();
  btn.addEventListener('click', async () => {
    try {
      if (relation && relation.status === 'accepted') {
        await api.del(`/friends/${username}`);
        toast('Friend removed', 'info');
        relation = null;
        refresh();
        return;
      }
      await api.post('/friends/requests', { username });
      toast('Friend request sent', 'success');
      location.reload();
    } catch (err) {
      toast(err.message, 'error');
    }
  });
  return btn;
}

function buildHeaderCard(data) {
  const p = data.profile;
  const card = el('div', { class: 'card' });
  const row = el('div', { style: { display: 'flex', gap: '20px', alignItems: 'center', flexWrap: 'wrap' } });

  const avatarWrap = el('div', { style: { position: 'relative', textAlign: 'center' } });
  const avatarImg = el('img', {
    class: 'avatar avatar-lg',
    alt: `${p.username} avatar`,
    src: p.avatar_url || fallback(p.username)
  });
  function fallback(name) {
    const initial = encodeURIComponent((name || '?')[0].toUpperCase());
    return `data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96"><rect width="96" height="96" rx="48" fill="%23232f52"/><text x="48" y="62" font-family="system-ui" font-size="40" fill="%239aa5c0" text-anchor="middle">${initial}</text></svg>`;
  }
  avatarWrap.append(avatarImg);
  if (isOwn) {
    const uploadBtn = el('button', { class: 'btn btn-sm btn-ghost', text: 'Change avatar', style: { marginTop: '8px' } });
    uploadBtn.addEventListener('click', openAvatarCropper);
    const removeBtn = el('button', { class: 'btn btn-sm btn-ghost', text: 'Delete' });
    removeBtn.addEventListener('click', async () => {
      const go = await confirmDialog('Delete avatar', 'Remove your current avatar?', 'Delete');
      if (!go) return;
      await api.del('/avatar').catch(err => toast(err.message, 'error'));
      location.reload();
    });
    avatarWrap.append(el('div', {}, uploadBtn, removeBtn));
  }

  row.append(avatarWrap);

  const info = el('div', { style: { flex: 1, minWidth: '240px' } });
  info.append(el('div', { class: 'progress', style: { marginBottom: '6px' } }, el('span', { style: { width: `${Math.round((p.xpIntoLevel / Math.max(1, p.xpForNextLevel)) * 100)}%` } })));
  info.append(el('div', { class: 'muted small progress-label', text: `${p.xpIntoLevel} / ${p.xpForNextLevel} XP to level ${p.level + 1}` }));
  const statsRow = el('div', { class: 'grid stat-row', style: { marginTop: '12px' } });
  for (const [label, value] of [['Total XP', p.xp], ['Level', p.level], ['Streak', `${p.streak}d`], ['Best streak', `${p.longest_streak}d`], ['Friends', data.friends], ['Snippets', data.public_snippets]]) {
    statsRow.append(el('div', { class: 'stat-card' }, el('div', { class: 'stat-value', style: { fontSize: '20px' }, text: String(value) }), el('div', { class: 'stat-label', text: label })));
  }
  info.append(statsRow);
  row.append(info);
  card.append(row);

  const bioBlock = el('div', { style: { marginTop: '14px' } });
  bioBlock.append(el('h3', { text: 'Bio' }));
  if (isOwn) {
    const bioInput = el('textarea', { rows: 2, maxlength: '500', placeholder: 'Tell the world about your coding journey...' });
    bioInput.value = p.bio || '';
    const saveBtn = el('button', { class: 'btn btn-primary btn-sm', style: { marginTop: '8px' }, text: 'Save bio' });
    saveBtn.addEventListener('click', async () => {
      try {
        await api.put('/users/me', { bio: bioInput.value });
        toast('Bio saved', 'success');
      } catch (err) {
        toast(err.message, 'error');
      }
    });
    bioBlock.append(bioInput, saveBtn);
  } else {
    bioBlock.append(el('p', { class: 'muted', text: p.bio || 'This player keeps their secrets.' }));
  }
  card.append(bioBlock);

  if (isOwn) card.append(buildAccountTools());
  return card;
}

function buildAccountTools() {
  const wrap = el('div', {});
  const details = el('details', { style: { marginTop: '18px' } },
    el('summary', { class: 'small muted', style: { cursor: 'pointer' }, text: 'Account settings' }));
  const inner = el('div', { class: 'grid', style: { gridTemplateColumns: 'repeat(auto-fit,minmax(220px,1fr))', marginTop: '14px' } });

  const themeBox = el('div', { class: 'field' },
    el('label', { class: 'field-label', text: 'Theme' }));
  const themeSel = el('select');
  themeSel.append(
    el('option', { value: 'dark', text: 'Dark' }),
    el('option', { value: 'light', text: 'Light' })
  );
  themeSel.value = document.documentElement.dataset.theme;
  themeSel.addEventListener('change', async () => {
    document.documentElement.dataset.theme = themeSel.value;
    localStorage.setItem('code-edu-theme', themeSel.value);
    await api.put('/users/me', { theme: themeSel.value }).catch(() => {});
  });
  themeBox.append(themeSel);
  inner.append(themeBox);

  const passBox = el('div', { class: 'field' },
    el('label', { class: 'field-label', text: 'Change password' }));
  const curPass = el('input', { type: 'password', placeholder: 'Current password' });
  const newPass = el('input', { type: 'password', placeholder: 'New password (min 8)' });
  const changeBtn = el('button', { class: 'btn btn-sm', text: 'Update password', style: { marginTop: '8px' } });
  changeBtn.addEventListener('click', async () => {
    try {
      await api.put('/users/me/password', { current_password: curPass.value, new_password: newPass.value });
      toast('Password updated. Other sessions signed out.', 'success');
      curPass.value = '';
      newPass.value = '';
    } catch (err) {
      toast(err.message, 'error');
    }
  });
  passBox.append(curPass, newPass, changeBtn);
  inner.append(passBox);
  details.append(inner);
  wrap.append(details);
  return wrap;
}

function buildBadges(achievements) {
  const ALL_BADGES = [
    ['FIRST_CODE', 'code'], ['CHALLENGER_10', 'target'], ['POLYGLOT', 'globe'],
    ['LANGUAGE_MASTER', 'crown'], ['STREAK_7', 'flame'], ['SOCIAL_5', 'users'],
    ['DUEL_WIN_1', 'swords'], ['SNIPPET_5', 'bookmark'], ['CONTEST_TOP3', 'medal'], ['LEVEL_10', 'star']
  ];
  const earnedMap = Object.fromEntries(achievements.map(a => [a.code, a]));
  const grid = el('div', { class: 'card' },
    el('h3', { text: `Achievements (${achievements.length}/10)` }));
  const tileGrid = el('div', { class: 'grid', style: { gridTemplateColumns: 'repeat(auto-fill,minmax(130px,1fr))' } });
  for (const [code] of ALL_BADGES) {
    const earned = earnedMap[code];
    tileGrid.append(
      el('div', { class: `badge-tile${earned ? ' earned' : ''}`, title: earned?.earned_at ? `Earned ${earned.earned_at}` : '' },
        el('span', { class: 'badge-icon', text: badgeGlyph(code) }),
        el('span', { class: 'badge-name', text: code.split('_').map(w => w[0] + w.slice(1).toLowerCase()).join(' ') }))
    );
  }
  grid.append(tileGrid);
  return grid;
}

function badgeGlyph(code) {
  const glyphs = {
    FIRST_CODE: '{ }', CHALLENGER_10: '\u25CE', POLYGLOT: '\u2609', LANGUAGE_MASTER: '\u265A',
    STREAK_7: '\u2665', SOCIAL_5: '\u263B', DUEL_WIN_1: '\u2694', SNIPPET_5: '\u2733',
    CONTEST_TOP3: '\u25B2', LEVEL_10: '\u2605'
  };
  return glyphs[code] || '\u2726';
}

function buildSideColumn() {
  const side = el('div');
  side.append(buildSkillSummary(), buildRecentActivity());
  return side;
}

async function buildSkillSummary() {
  const card = el('div', { class: 'card' }, el('h3', { text: 'Mastery' }));
  try {
    const tree = await api.get('/skilltree');
    for (const m of tree.languages.sort((a, b) => b.percent - a.percent)) {
      const langMeta = App.languages.find(l => l.slug === m.language);
      const row = el('div', { style: { marginBottom: '10px' } });
      row.append(
        el('div', { style: { display: 'flex', justifyContent: 'space-between', fontSize: '13px' } },
          el('span', {}, el('span', { class: 'lang-dot', style: { background: langMeta?.color, display: 'inline-block', marginRight: '6px' } }), langMeta?.name),
          el('span', { class: 'muted', text: `${m.passed}/${m.total}` })),
        el('div', { class: 'progress' }, el('span', { style: { width: `${m.percent}%` } }))
      );
      card.append(row);
    }
  } catch {}
  return card;
}

async function buildRecentActivity() {
  const card = el('div', { class: 'card' }, el('h3', { text: 'Duel history' }));
  try {
    const history = await api.get('/duels/history');
    if (!history.duels.length) {
      card.append(el('p', { class: 'muted small', text: 'No duels yet. Challenge a rival!' }));
    }
    for (const d of history.duels.slice(0, 6)) {
      const won = d.winner === 'user';
      card.append(
        el('div', { style: { display: 'flex', justifyContent: 'space-between', padding: '8px 0', borderBottom: '1px solid var(--border)', fontSize: '13.5px' } },
          el('span', {}, el('strong', { text: d.opponent }), el('span', { class: 'muted small', text: ` (${d.language})` })),
          el('span', { class: `tag ${won ? 'tag-success' : d.winner === 'tie' ? '' : 'tag-danger'}`, text: `${d.user_score}-${d.bot_score}` }))
      );
    }
  } catch {}
  return card;
}

function openAvatarCropper() {
  openModal('Upload and crop avatar', (inner, close) => {
    const stage = el('div', { class: 'crop-stage' });
    const canvas = el('canvas', { width: '560', height: '560' });
    stage.append(canvas);
    const ctx2d = canvas.getContext('2d');

    let img = null;
    let scale = 1;
    let offsetX = 0;
    let offsetY = 0;
    let dragStart = null;

    const fileInput = el('input', { type: 'file', accept: 'image/png,image/jpeg,image/webp', style: { marginBottom: '10px' } });
    const zoomRange = el('input', { type: 'range', min: '50', max: '300', value: '100' });
    zoomRange.addEventListener('input', () => {
      scale = Number(zoomRange.value) / 100;
      draw();
    });

    canvas.addEventListener('pointerdown', e => {
      dragStart = { x: e.clientX, y: e.clientY, ox: offsetX, oy: offsetY };
      canvas.setPointerCapture(e.pointerId);
    });
    canvas.addEventListener('pointermove', e => {
      if (!dragStart) return;
      offsetX = dragStart.ox + (e.clientX - dragStart.x);
      offsetY = dragStart.oy + (e.clientY - dragStart.y);
      draw();
    });
    canvas.addEventListener('pointerup', () => { dragStart = null; });

    function draw() {
      ctx2d.clearRect(0, 0, 560, 560);
      ctx2d.fillStyle = getComputedStyle(document.documentElement).getPropertyValue('--bg-hover');
      ctx2d.fillRect(0, 0, 560, 560);
      if (img) {
        const w = img.width * scale;
        const h = img.height * scale;
        ctx2d.drawImage(img, 280 - w / 2 + offsetX, 280 - h / 2 + offsetY, w, h);
      }
    }

    fileInput.addEventListener('change', () => {
      const file = fileInput.files[0];
      if (!file) return;
      if (file.size > 15 * 1024 * 1024) {
        toast('Pick an image under 15MB.', 'error');
        return;
      }
      const reader = new FileReader();
      reader.onload = () => {
        img = new Image();
        img.onload = () => {
          scale = Math.min(1, Math.max(560 / img.width, 560 / img.height)) * (Number(zoomRange.value) / 100);
          offsetX = 0;
          offsetY = 0;
          draw();
        };
        img.src = reader.result;
      };
      reader.readAsDataURL(file);
    });

    const saveBtn = el('button', { class: 'btn btn-primary', style: { width: '100%' }, text: 'Save avatar' });
    saveBtn.addEventListener('click', () => {
      if (!img) {
        toast('Choose an image first.', 'warning');
        return;
      }
      const out = document.createElement('canvas');
      out.width = 256;
      out.height = 256;
      const outCtx = out.getContext('2d');
      outCtx.fillStyle = '#ffffff';
      outCtx.fillRect(0, 0, 256, 256);
      const w = img.width * scale * (256 / 560);
      const h = img.height * scale * (256 / 560);
      outCtx.drawImage(img, 128 - w / 2 + offsetX * (256 / 560), 128 - h / 2 + offsetY * (256 / 560), w, h);
      out.toBlob(async blob => {
        try {
          saveBtn.disabled = true;
          saveBtn.textContent = 'Uploading...';
          await api.upload('/avatar', blob, 'avatar.png', blob.type || 'image/png');
          toast('Avatar updated', 'success');
          close();
          setTimeout(() => location.reload(), 600);
        } catch (err) {
          saveBtn.disabled = false;
          saveBtn.textContent = 'Save avatar';
          toast(err.message, 'error');
        }
      }, 'image/png', 0.85);
    });

    const hint = el('p', { class: 'muted small', style: { textAlign: 'center' }, text: 'Drag to reposition, slide to zoom.' });
    inner.append(fileInput, stage, hint, zoomRange, saveBtn);
  }, { large: false });
}

init().catch(() => {});
