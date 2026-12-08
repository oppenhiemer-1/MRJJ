import 'dotenv/config';
import { sql } from 'kysely';
import type { FastifyInstance } from 'fastify';
import { buildApp } from '../src/app.js';
import type { Config } from '../src/config.js';
import { createDb, type Database } from '../src/db/index.js';
import type { Actor } from '../src/lib/actor.js';
import { createStorage } from '../src/lib/storage.js';
import { migrate } from '../src/migrate.js';
import { writeRow } from '../src/modules/sync/applyOp.js';

/** Tables wiped between suites; reference data seeded by the migration (lookups, settings, versions) is kept. */
const DATA_TABLES = [
  'audit_log', 'processed_ops', 'tracking_events', 'rep_last_location', 'location_points', 'shifts', 'targets', 'tasks',
  'photos', 'visits', 'store_contacts', 'stores', 'user_territories', 'refresh_tokens', 'territories', 'users',
];

export const ADMIN = { username: 'admin', password: 'test-admin-password', fullName: 'Test Admin' };
export const PASSWORD = 'test-password-1';

export interface TestCtx {
  app: FastifyInstance;
  db: Database;
  close: () => Promise<void>;
}

export async function setup(): Promise<TestCtx> {
  const url = process.env['TEST_DATABASE_URL'];
  if (!url) throw new Error('TEST_DATABASE_URL is required for API tests (see server/.env.example)');
  await migrate(url);
  const db = createDb(url);
  await sql.raw(`truncate ${DATA_TABLES.join(', ')} restart identity cascade`).execute(db);
  await migrate(url, ADMIN);
  const cfg: Config = {
    PORT: 0,
    DATABASE_URL: url,
    JWT_SECRET: 'x'.repeat(48),
    ADMIN_USERNAME: ADMIN.username,
    ADMIN_PASSWORD: ADMIN.password,
    ADMIN_FULL_NAME: ADMIN.fullName,
    STORAGE_DRIVER: 'local',
    STORAGE_LOCAL_DIR: './storage-test',
    S3_REGION: 'us-east-1',
    S3_BUCKET: 'mrj',
    CORS_ORIGIN: '*',
    LOGIN_RATE_LIMIT: 1000,
  };
  const app = await buildApp({ db, cfg, storage: createStorage(cfg), logger: false });
  await app.ready();
  return { app, db, close: async () => { await app.close(); await db.destroy(); } };
}

export async function login(app: FastifyInstance, username: string, password = PASSWORD, deviceId = 'test-device') {
  const res = await app.inject({ method: 'POST', url: '/api/v1/auth/login', payload: { username, password, device_id: deviceId } });
  return { status: res.statusCode, body: res.json() as { access_token: string; refresh_token: string; user: { id: string; role: string } } };
}

export async function token(app: FastifyInstance, username: string, password = PASSWORD): Promise<string> {
  const r = await login(app, username, password);
  if (r.status !== 200) throw new Error(`login ${username} failed: ${r.status}`);
  return r.body.access_token;
}

/** Authenticated inject helper. */
export function api(app: FastifyInstance, bearer: string) {
  const call = async (method: 'GET' | 'POST' | 'PATCH' | 'PUT' | 'DELETE', url: string, payload?: unknown) => {
    const res = await app.inject({ method, url: `/api/v1${url}`, headers: { authorization: `Bearer ${bearer}` }, ...(payload === undefined ? {} : { payload: payload as object }) });
    return { status: res.statusCode, body: res.body ? (res.headers['content-type']?.includes('json') ? res.json() : res.body) : null };
  };
  return {
    get: (u: string) => call('GET', u),
    post: (u: string, p?: unknown) => call('POST', u, p ?? {}),
    patch: (u: string, p: unknown) => call('PATCH', u, p),
    put: (u: string, p: unknown) => call('PUT', u, p),
    del: (u: string) => call('DELETE', u),
  };
}

/**
 * Fixture world: two territories, a supervisor with rep A (territory 1), an unsupervised rep B
 * (territory 2). Created through the admin API so every row passes applyOp and is audited.
 */
export async function world(app: FastifyInstance) {
  const admin = api(app, await token(app, ADMIN.username, ADMIN.password));
  const t1 = (await admin.post('/territories', { name_ar: 'الكرادة', name_en: 'Karrada', governorate: 'بغداد' })).body as { id: string };
  const t2 = (await admin.post('/territories', { name_ar: 'المنصور', name_en: 'Mansour', governorate: 'بغداد' })).body as { id: string };
  const sup = (await admin.post('/users', { username: 'sup1', password: PASSWORD, full_name: 'Supervisor One', role: 'supervisor', territory_ids: [t1.id] })).body as { id: string };
  const repA = (await admin.post('/users', {
    username: 'repa', password: PASSWORD, full_name: 'Rep A', role: 'rep', supervisor_id: sup.id, territory_ids: [t1.id], phone: '07701234567',
  })).body as { id: string };
  const repB = (await admin.post('/users', { username: 'repb', password: PASSWORD, full_name: 'Rep B', role: 'rep', territory_ids: [t2.id] })).body as { id: string };
  return { admin, t1: t1.id, t2: t2.id, sup: sup.id, repA: repA.id, repB: repB.id };
}

/** A store created by a rep through the single write path. */
export async function store(db: Database, rep: string, territory: string, name: string, at: { lat: number; lng: number }, extra: Record<string, unknown> = {}) {
  const id = crypto.randomUUID();
  const actor: Actor = { id: rep, role: 'rep' };
  await writeRow(db, actor, 'stores', id, {
    name, territory_id: territory, location: at, size_code: 'medium', category_code: 'category_a', gps_accuracy_m: 8, ...extra,
  });
  return id;
}

export async function contact(db: Database, rep: string, storeId: string, phone: string) {
  const id = crypto.randomUUID();
  await writeRow(db, { id: rep, role: 'rep' }, 'store_contacts', id, { store_id: storeId, full_name: 'Owner', phone, role_code: 'owner', is_primary: true });
  return id;
}

export async function visit(db: Database, rep: string, storeId: string, at: { lat: number; lng: number }, checkIn: Date, minutes: number) {
  const id = crypto.randomUUID();
  await writeRow(db, { id: rep, role: 'rep' }, 'visits', id, {
    store_id: storeId, check_in_at: checkIn.toISOString(), check_in_location: at, check_in_accuracy_m: 10,
    check_out_at: new Date(checkIn.getTime() + minutes * 60000).toISOString(), check_out_location: at, cooperation_level: 4,
  });
  return id;
}
