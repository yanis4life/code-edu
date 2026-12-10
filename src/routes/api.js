import { Router } from '../router.js';
import { requireAuth, requireAdmin, optionalAuth } from '../middleware/auth.js';
import * as auth from '../controllers/auth.controller.js';
import * as users from '../controllers/users.controller.js';
import * as learn from '../controllers/learn.controller.js';
import * as duels from '../controllers/duels.controller.js';
import * as social from '../controllers/social.controller.js';
import * as messages from '../controllers/messages.controller.js';
import * as snippets from '../controllers/snippets.controller.js';
import * as contests from '../controllers/contests.controller.js';
import * as search from '../controllers/search.controller.js';
import * as notifications from '../controllers/notifications.controller.js';
import * as files from '../controllers/files.controller.js';
import * as projects from '../controllers/projects.controller.js';
import * as admin from '../controllers/admin.controller.js';
import * as tools from '../controllers/tools.controller.js';
import * as ai from '../controllers/ai.controller.js';
import * as economy from '../controllers/economy.controller.js';

const authed = [requireAuth()];
const adminOnly = [requireAdmin()];
const open = [optionalAuth];

export function buildApiRouter() {
  const r = new Router();

  r.get('/api/v1/health', c => c.json({ status: 'ok', service: 'code-edu-api', version: c.env.API_VERSION || 'v1' }));

  r.post('/api/v1/auth/register', auth.register);
  r.post('/api/v1/auth/login', auth.login);
  r.post('/api/v1/auth/refresh', auth.refresh);
  r.post('/api/v1/auth/logout', auth.logout);
  r.get('/api/v1/auth/me', ...authed, auth.me);

  r.get('/api/v1/languages', ...authed, learn.listLanguages);
  r.get('/api/v1/languages/:slug/levels', ...open, learn.listLevels);
  r.get('/api/v1/lessons/:id', ...authed, learn.getLesson);
  r.get('/api/v1/daily', ...open, learn.dailyChallenge);
  r.post('/api/v1/challenges/:id/hint', ...authed, learn.revealHint);
  r.post('/api/v1/challenges/:challengeId/submit', ...authed, learn.submitChallenge);

  r.get('/api/v1/ai', ...authed, ai.history);
  r.post('/api/v1/ai', ...authed, ai.message);
  r.get('/api/v1/shop', ...authed, economy.shop);
  r.post('/api/v1/shop/purchase', ...authed, economy.buy);
  r.post('/api/v1/shop/equip', ...authed, economy.equip);
  r.get('/api/v1/shop/resources/:id', ...authed, economy.resource);
  r.get('/api/v1/tools', ...authed, tools.list);
  r.get('/api/v1/tools/flashcards', ...authed, tools.flashcards);
  r.get('/api/v1/tools/notebook', ...authed, tools.notes);
  r.post('/api/v1/tools/notebook', ...authed, tools.saveNote);
  r.delete('/api/v1/tools/notebook/:id', ...authed, tools.deleteNote);

  r.get('/api/v1/dashboard', ...authed, users.dashboard);
  r.get('/api/v1/skilltree', ...authed, users.skillTree);
  r.get('/api/v1/leaderboard', ...open, users.leaderboard);
  r.get('/api/v1/users/:username', ...open, users.getProfile);
  r.put('/api/v1/users/me', ...authed, users.updateMe);
  r.put('/api/v1/users/me/password', ...authed, users.changePassword);
  r.post('/api/v1/avatar', ...authed, users.uploadAvatar);
  r.delete('/api/v1/avatar', ...authed, users.deleteAvatar);

  r.post('/api/v1/duels', ...authed, duels.createDuel);
  r.get('/api/v1/duels/history', ...authed, duels.duelHistory);
  r.get('/api/v1/duels/:id', ...authed, duels.getDuel);
  r.post('/api/v1/duels/:id/answer', ...authed, duels.answerRound);

  r.post('/api/v1/friends/requests', ...authed, social.sendFriendRequest);
  r.get('/api/v1/friends/requests', ...authed, social.listFriendRequests);
  r.post('/api/v1/friends/requests/:id/:action', ...authed, social.respondToRequest);
  r.get('/api/v1/friends', ...authed, social.listFriends);
  r.delete('/api/v1/friends/:username', ...authed, social.removeFriend);

  r.get('/api/v1/messages/threads', ...authed, messages.listThreads);
  r.get('/api/v1/messages/thread/:username', ...authed, messages.getThread);
  r.post('/api/v1/messages', ...authed, messages.sendMessage);

  r.get('/api/v1/snippets', ...open, snippets.listSnippets);
  r.post('/api/v1/snippets', ...authed, snippets.createSnippet);
  r.get('/api/v1/snippets/:id', ...open, snippets.getSnippet);
  r.put('/api/v1/snippets/:id', ...authed, snippets.updateSnippet);
  r.delete('/api/v1/snippets/:id', ...authed, snippets.deleteSnippet);
  r.post('/api/v1/snippets/:id/rate', ...authed, social.rateSnippet);
  r.get('/api/v1/snippets/:id/comments', social.listSnippetComments);
  r.post('/api/v1/snippets/:id/comments', ...authed, social.commentOnSnippet);

  r.get('/api/v1/contests', contests.listPastContests);
  r.get('/api/v1/contests/current', ...open, contests.getCurrentContest);
  r.post('/api/v1/contests/current/join', ...authed, contests.joinContest);
  r.post('/api/v1/contests/current/submit', ...authed, contests.submitContestAnswer);
  r.get('/api/v1/contests/:id/leaderboard', contests.contestLeaderboard);

  r.get('/api/v1/search', search.search);

  r.get('/api/v1/notifications', ...authed, notifications.listNotifications);
  r.post('/api/v1/notifications/read', ...authed, notifications.markRead);
  r.get('/api/v1/events', ...authed, notifications.eventStream);

  r.post('/api/v1/uploads', ...authed, files.createUpload);
  r.post('/api/v1/export/resume', ...authed, files.requestResumeExport);
  r.get('/api/v1/export/:jobId', ...authed, files.getExportStatus);

  r.get('/files/*', files.serveFile);


  r.get('/api/v1/projects', projects.listProjects);
  r.post('/api/v1/projects', ...authed, projects.createProject);
  r.get('/api/v1/projects/:id', projects.getProject);
  r.put('/api/v1/projects/:id', ...authed, projects.updateProject);
  r.delete('/api/v1/projects/:id', ...authed, projects.deleteProject);
  r.post('/api/v1/projects/:id/upload', ...authed, projects.uploadProjectFile);
  r.post('/api/v1/projects/:id/star', ...authed, projects.starProject);
  r.get('/api/v1/projects/:id/download', projects.serveProjectFile);

  return r;
}
