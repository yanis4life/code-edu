export function config(env) {
  const num = (v, d) => (v === undefined || v === '' ? d : Number(v));
  return {
    env: env.APP_ENV || 'production',
    apiVersion: env.API_VERSION || 'v1',
    issuer: env.JWT_ISSUER || 'code-edu',
    accessTtl: num(env.ACCESS_TOKEN_TTL, 900),
    refreshTtlDays: num(env.REFRESH_TOKEN_TTL_DAYS, 7),
    pbkdf2Iterations: Math.min(num(env.PBKDF2_ITERATIONS, 100000), 100000),
    rateAuth: num(env.RATE_LIMIT_AUTH, 30),
    rateRead: num(env.RATE_LIMIT_READ, 600),
    rateWrite: num(env.RATE_LIMIT_WRITE, 200),
    maxAvatarBytes: num(env.MAX_AVATAR_BYTES, 5 * 1024 * 1024),
    maxSnippetBytes: num(env.MAX_SNIPPET_BYTES, 10 * 1024 * 1024),
    maxAttachmentBytes: num(env.MAX_ATTACHMENT_BYTES, 20 * 1024 * 1024),
    publicOrigin: env.PUBLIC_ORIGIN || '',
    jwtSecret: env.JWT_SECRET,
    adminEmails: (env.ADMIN_EMAILS || '').split(',').map(s => s.trim().toLowerCase()).filter(Boolean)
  };
}
