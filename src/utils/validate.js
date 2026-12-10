import { errors } from './http.js';

const EMAIL_RE = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
const USERNAME_RE = /^[a-zA-Z0-9_-]{3,24}$/;

export const v = {
  string: ({ min = 0, max = 10000, pattern, optional = false, default: dflt } = {}) => ({
    kind: 'string', min, max, pattern, optional, default: dflt
  }),
  number: ({ min = -Infinity, max = Infinity, int = false, optional = false, default: dflt } = {}) => ({
    kind: 'number', min, max, int, optional, default: dflt
  }),
  boolean: ({ optional = false, default: dflt } = {}) => ({ kind: 'boolean', optional, default: dflt }),
  email: ({ optional = false } = {}) => ({ kind: 'email', optional }),
  username: ({ optional = false } = {}) => ({ kind: 'username', optional }),
  enum: (values, { optional = false, default: dflt } = {}) => ({ kind: 'enum', values, optional, default: dflt })
};

export function validate(schema, input) {
  const clean = {};
  for (const [key, rule] of Object.entries(schema)) {
    let value = input?.[key];
    if (value === undefined || value === null || value === '') {
      if (rule.optional || rule.default !== undefined) {
        if (rule.default !== undefined) clean[key] = rule.default;
        continue;
      }
      throw errors.badRequest(`Missing field: ${key}`);
    }
    switch (rule.kind) {
      case 'string': {
        if (typeof value !== 'string') throw errors.badRequest(`${key} must be a string`);
        value = value.trim();
        if (value.length < rule.min) throw errors.badRequest(`${key} must be at least ${rule.min} characters`);
        if (value.length > rule.max) throw errors.badRequest(`${key} must be at most ${rule.max} characters`);
        if (rule.pattern && !rule.pattern.test(value)) throw errors.badRequest(`${key} has an invalid format`);
        break;
      }
      case 'number': {
        const n = typeof value === 'number' ? value : Number(value);
        if (!Number.isFinite(n)) throw errors.badRequest(`${key} must be a number`);
        if (n < rule.min || n > rule.max) throw errors.badRequest(`${key} must be between ${rule.min} and ${rule.max}`);
        if (rule.int && !Number.isInteger(n)) throw errors.badRequest(`${key} must be an integer`);
        value = n;
        break;
      }
      case 'boolean':
        if (typeof value !== 'boolean') throw errors.badRequest(`${key} must be a boolean`);
        break;
      case 'email':
        if (typeof value !== 'string' || !EMAIL_RE.test(value) || value.length > 254) {
          throw errors.badRequest(`${key} must be a valid email address`);
        }
        value = value.trim().toLowerCase();
        break;
      case 'username':
        if (typeof value !== 'string' || !USERNAME_RE.test(value)) {
          throw errors.badRequest('Username must be 3-24 characters: letters, numbers, dash or underscore');
        }
        break;
      case 'enum':
        if (!rule.values.includes(value)) throw errors.badRequest(`${key} must be one of: ${rule.values.join(', ')}`);
        break;
      default:
        throw new Error(`Unknown validator kind ${rule.kind}`);
    }
    clean[key] = value;
  }
  return clean;
}

export function validateFileUpload({ mime, size, allowedMimes, maxSize }) {
  if (!mime || !allowedMimes.includes(mime)) {
    throw errors.badRequest(`Unsupported file type. Allowed: ${allowedMimes.join(', ')}`);
  }
  if (size <= 0) throw errors.badRequest('Empty file');
  if (size > maxSize) throw errors.tooLarge(`File exceeds the ${Math.round(maxSize / 1024 / 1024)}MB limit`);
}
