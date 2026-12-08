import { readdir, readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import pg from 'pg';
import { hashPassword } from './lib/password.js';

const DIR = path.join(path.dirname(fileURLToPath(import.meta.url)), 'migrations');

/** Applies numbered .sql migrations once each, then ensures the env-configured admin exists. */
export async function migrate(connectionString: string, admin?: { username: string; password: string; fullName: string }): Promise<string[]> {
  const client = new pg.Client({ connectionString });
  await client.connect();
  const applied: string[] = [];
  try {
    await client.query('create table if not exists schema_migrations (name text primary key, applied_at timestamptz not null default now())');
    const done = new Set((await client.query<{ name: string }>('select name from schema_migrations')).rows.map((r) => r.name));
    const files = (await readdir(DIR)).filter((f) => f.endsWith('.sql')).sort();
    for (const f of files) {
      if (done.has(f)) continue;
      const text = await readFile(path.join(DIR, f), 'utf8');
      await client.query('begin');
      try {
        await client.query(text);
        await client.query('insert into schema_migrations (name) values ($1)', [f]);
        await client.query('commit');
        applied.push(f);
      } catch (e) {
        await client.query('rollback');
        throw new Error(`Migration ${f} failed: ${(e as Error).message}`);
      }
    }
    if (admin) {
      const exists = await client.query('select 1 from users where username = $1', [admin.username]);
      if (exists.rowCount === 0) {
        const id = crypto.randomUUID();
        await client.query(
          `insert into users (id, username, password_hash, full_name, role) values ($1, $2, $3, $4, 'admin')`,
          [id, admin.username, await hashPassword(admin.password), admin.fullName],
        );
        await client.query(
          `insert into audit_log (table_name, row_id, action, changed, actor_id) values ('users', $1, 'insert', $2, $1)`,
          [id, JSON.stringify({ username: { old: null, new: admin.username }, role: { old: null, new: 'admin' } })],
        );
      }
    }
  } finally {
    await client.end();
  }
  return applied;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === path.resolve(process.argv[1])) {
  const { config } = await import('./config.js');
  const applied = await migrate(config.DATABASE_URL, {
    username: config.ADMIN_USERNAME,
    password: config.ADMIN_PASSWORD,
    fullName: config.ADMIN_FULL_NAME,
  });
  console.log(applied.length ? `Applied: ${applied.join(', ')}` : 'Database up to date');
}
