export function query(env, sql, params = []) {
  return env.DB.prepare(sql).bind(...params).all();
}

export async function first(env, sql, params = []) {
  const res = await env.DB.prepare(sql).bind(...params).first();
  return res ?? null;
}

export async function run(env, sql, params = []) {
  const res = await env.DB.prepare(sql).bind(...params).run();
  return res;
}

export function batch(env, statements) {
  return env.DB.batch(statements);
}

export function stmt(env, sql, params = []) {
  return env.DB.prepare(sql).bind(...params);
}
