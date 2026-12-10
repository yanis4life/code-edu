const BASE = '/api/v1';
const TOKEN_KEY = 'code-edu-access';

export function getToken() {
  return localStorage.getItem(TOKEN_KEY);
}

export function setToken(token) {
  if (token) localStorage.setItem(TOKEN_KEY, token);
  else localStorage.removeItem(TOKEN_KEY);
}

function csrfToken() {
  const match = document.cookie.match(/(?:^|;\s*)csrf=([^;]+)/);
  return match ? decodeURIComponent(match[1]) : '';
}

async function ensureCsrfCookie() {
  if (csrfToken()) return;
  try {
    await fetch(`${BASE}/health`, { credentials: 'include' });
  } catch {}
}

let refreshPromise = null;

async function tryRefresh() {
  if (!refreshPromise) {
    refreshPromise = fetch(`${BASE}/auth/refresh`, {
      method: 'POST',
      credentials: 'include'
    })
      .then(async res => res.json())
      .then(json => {
        if (json.ok && json.data.access_token) {
          setToken(json.data.access_token);
          return json.data.access_token;
        }
        return null;
      })
      .catch(() => null)
      .finally(() => {
        setTimeout(() => { refreshPromise = null; }, 500);
      });
  }
  return refreshPromise;
}

export class ApiError extends Error {
  constructor(status, code, message) {
    super(message);
    this.status = status;
    this.code = code;
  }
}

export async function request(method, path, { body, rawBody, contentType, download = false } = {}) {
  await ensureCsrfCookie();
  const headers = {};
  const token = getToken();
  if (token) headers.Authorization = `Bearer ${token}`;
  if (body !== undefined && !rawBody) headers['Content-Type'] = 'application/json';
  if (rawBody) headers['Content-Type'] = contentType || 'application/octet-stream';
  if (!['GET', 'HEAD', 'OPTIONS'].includes(method)) headers['X-CSRF-Token'] = csrfToken();

  let res = await fetch(BASE + path, {
    method,
    headers,
    credentials: 'include',
    body: rawBody ? rawBody : body !== undefined ? JSON.stringify(body) : undefined
  });

  if (res.status === 401 && token && path !== '/auth/login') {
    const fresh = await tryRefresh();
    if (fresh) {
      headers.Authorization = `Bearer ${fresh}`;
      res = await fetch(BASE + path, {
        method,
        headers,
        credentials: 'include',
        body: rawBody ? rawBody : body !== undefined ? JSON.stringify(body) : undefined
      });
    }
  }

  if (!res.ok) {
    let payload = {};
    try {
      payload = await res.json();
    } catch {}
    throw new ApiError(res.status, payload.error?.code || 'error', payload.error?.message || `Request failed (${res.status})`);
  }
  if (download) return res.blob();
  if (res.status === 204) return null;
  const json = await res.json().catch(() => ({ ok: true, data: null }));
  return json.data;
}

export const api = {
  download: path => request('GET', path, { download: true }),
  get: (path, opts) => request('GET', path, opts),
  post: (path, body, opts) => request('POST', path, { ...opts, body }),
  put: (path, body) => request('PUT', path, { body }),
  del: (path, body) => request('DELETE', path, { body }),
  upload: (path, blobOrBuffer, filename, contentType) =>
    request('POST', path, {
      rawBody: blobOrBuffer,
      contentType,
      headers: undefined
    }).then(data => data, err => {
      throw err;
    }),
  login: async (loginValue, password) => {
    const data = await request('POST', '/auth/login', { body: { login: loginValue, password } });
    setToken(data.access_token);
    return data.user;
  },
  register: async (username, email, password) => {
    const data = await request('POST', '/auth/register', { body: { username, email, password } });
    setToken(data.access_token);
    return data.user;
  },
  logout: async () => {
    await request('POST', '/auth/logout').catch(() => {});
    setToken(null);
  }
};
