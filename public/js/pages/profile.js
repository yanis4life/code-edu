import { requireLogin, renderShell, App, fallbackAvatar } from '../shell.js';
import { api } from '../api.js';
import { el, qs, toast, timeAgo, openModal } from '../ui.js';

async function init() {
  await requireLogin();
  renderShell('/profile');
  var root = qs('#page-root');

  var params = new URLSearchParams(location.search);
  var username = params.get('u') || App.user.username;
  var isOwn = username === App.user.username;

  try {
    var data = await api.get('/users/' + encodeURIComponent(username));
    var user = data.user;

    var profileHead = el('div', { class: 'card', style: { marginBottom: '24px' } },
      el('div', { class: 'flex items-center gap-4', style: { flexWrap: 'wrap' } },
        el('div', {},
          el('img', { class: 'avatar avatar-lg', alt: user.username + ' avatar', src: user.avatar_url || fallbackAvatar(user.username) })),
        el('div', { style: { flex: 1, minWidth: '200px' } },
          el('h1', { class: 'page-title', style: { marginBottom: '4px' }, text: user.username }),
          el('p', { class: 'muted small', text: 'Member since ' + timeAgo(user.created_at) }),
          el('div', { class: 'flex items-center gap-2', style: { marginTop: '8px' } },
            el('span', { class: 'xp-pill', text: user.xp + ' XP' }),
            el('span', { class: 'tag tag-brand', text: 'Level ' + user.level }),
            el('span', { class: 'streak-flame', style: { fontFamily: 'var(--font-mono)', fontWeight: '700' }, text: user.streak + ' day streak' })))
      )
    );
    root.append(profileHead);

    var statsGrid = el('div', { class: 'grid stat-row' });
    var stats = [
      ['Total XP', user.xp],
      ['Level', user.level],
      ['Streak', user.streak + ' days'],
      ['Rank', data.rank ? '#' + data.rank : '-']
    ];
    stats.forEach(function(s) {
      statsGrid.append(
        el('div', { class: 'card stat-card' },
          el('div', { class: 'stat-value', text: String(s[1]) }),
          el('div', { class: 'stat-label', text: s[0] }))
      );
    });
    root.append(statsGrid);

    if (user.bio) {
      root.append(el('div', { class: 'card', style: { marginTop: '16px' } },
        el('h3', { text: 'Bio' }),
        el('p', { class: 'muted small', text: user.bio })));
    }

    if (user.badges && user.badges.length) {
      var badgeGrid = el('div', { class: 'grid', style: { gridTemplateColumns: 'repeat(auto-fill, minmax(120px, 1fr))', marginTop: '16px' } });
      user.badges.forEach(function(b) {
        badgeGrid.append(
          el('div', { class: 'badge-tile earned' },
            el('div', { class: 'badge-icon', text: b.icon || '[' + b.name[0] + ']' }),
            el('div', { class: 'badge-name small', text: b.name }))
        );
      });
      root.append(el('div', { style: { marginTop: '24px' } },
        el('h3', { text: 'Badges' }),
        badgeGrid));
    }

    if (isOwn) {
      root.append(el('div', { style: { marginTop: '24px' } },
        el('button', { class: 'btn btn-ghost', id: 'edit-profile-btn', text: 'Edit profile' }),
        el('button', { class: 'btn btn-ghost', style: { marginLeft: '8px' }, id: 'change-password-btn', text: 'Change password' })));
      qs('#edit-profile-btn').addEventListener('click', function() {
        openModal('Edit profile', function(inner, close) {
          inner.append(
            el('div', { class: 'field' },
              el('label', { class: 'field-label', text: 'Display name' }),
              el('input', { id: 'edit-name', type: 'text', value: user.display_name || user.username })),
            el('div', { class: 'field' },
              el('label', { class: 'field-label', text: 'Bio' }),
              el('textarea', { id: 'edit-bio', rows: 3, text: user.bio || '' })),
            el('button', { class: 'btn btn-primary', text: 'Save', onclick: async function() {
              try {
                await api.put('/users/me', { display_name: qs('#edit-name').value, bio: qs('#edit-bio').value });
                toast('Profile updated.', 'success');
                close();
                location.reload();
              } catch (err) { toast(err.message, 'error'); }
            }})
          );
        });
      });
      qs('#change-password-btn').addEventListener('click', function() {
        openModal('Change password', function(inner, close) {
          inner.append(
            el('div', { class: 'field' },
              el('label', { class: 'field-label', text: 'Current password' }),
              el('input', { id: 'pw-current', type: 'password' })),
            el('div', { class: 'field' },
              el('label', { class: 'field-label', text: 'New password' }),
              el('input', { id: 'pw-new', type: 'password', minlength: 8 })),
            el('button', { class: 'btn btn-primary', text: 'Save', onclick: async function() {
              try {
                await api.put('/users/me/password', { current_password: qs('#pw-current').value, new_password: qs('#pw-new').value });
                toast('Password changed.', 'success');
                close();
              } catch (err) { toast(err.message, 'error'); }
            }})
          );
        });
      });
    }
  } catch (err) {
    root.append(el('p', { class: 'muted', text: 'Could not load profile: ' + err.message }));
  }
}

init().catch(function() {});