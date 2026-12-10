import { fail, errors } from './utils/http.js';
import { logger } from './utils/logger.js';

function compile(pattern) {
  const keys = [];
  const regexStr = pattern
    .split('/')
    .filter(Boolean)
    .map(seg => {
      if (seg.startsWith(':')) {
        keys.push(seg.slice(1));
        return '([^/]+)';
      }
      if (seg === '*') {
        keys.push('wild');
        return '(.+)';
      }
      return seg.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    })
    .join('/');
  return { regex: new RegExp(`^/${regexStr}/?$`), keys };
}

export class Router {
  constructor() {
    this.routes = [];
  }

  add(method, pattern, ...handlers) {
    this.routes.push({ method, pattern, handlers, ...compile(pattern) });
    return this;
  }

  get(p, ...h) { return this.add('GET', p, ...h); }
  post(p, ...h) { return this.add('POST', p, ...h); }
  put(p, ...h) { return this.add('PUT', p, ...h); }
  patch(p, ...h) { return this.add('PATCH', p, ...h); }
  delete(p, ...h) { return this.add('DELETE', p, ...h); }

  match(method, pathname) {
    for (const route of this.routes) {
      if (route.method !== method && !(method === 'HEAD' && route.method === 'GET')) continue;
      const m = route.regex.exec(pathname);
      if (!m) continue;
      const params = {};
      try {
        route.keys.forEach((k, i) => { params[k] = decodeURIComponent(m[i + 1]); });
      } catch { throw errors.badRequest('Invalid route encoding'); }
      return { route, params };
    }
    return null;
  }

  async dispatch(c) {
    const found = this.match(c.req.method, c.url.pathname);
    if (!found) throw errors.notFound();
    c.params = found.params;
    for (const handler of found.route.handlers) {
      const result = await handler(c);
      if (result instanceof Response) return result;
    }
    return Response.json({ ok: true, data: null });
  }
}

export function withErrors(handler) {
  return async (c) => {
    try {
      return await handler(c);
    } catch (err) {
      if (!err.status || err.status >= 500) {
        logger.error('unhandled_error', {
          method: c.req.method,
          path: c.url.pathname,
          message: err.message,
          stack: (err.stack || '').split('\n')[1]
        });
      }
      return fail(err);
    }
  };
}
