import { sql } from 'kysely';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { ADMIN, api, contact, login, PASSWORD, setup, store, token, visit, world, type TestCtx } from './helpers.js';

let ctx: TestCtx;
let w: Awaited<ReturnType<typeof world>>;

beforeAll(async () => {
  ctx = await setup();
  w = await world(ctx.app);
});

afterAll(async () => {
  await ctx.close();
});

const KARRADA = { lat: 33.3,  lng: 44.42 };
const near = (p: { lat: number; lng: number }, metres: number) => ({ lat: p.lat + metres / 111_320, lng: p.lng });

describe('auth', () => {
  it('logs in and returns the profile', async () => {
    const r = await login(ctx.app, ADMIN.username, ADMIN.password);
    expect(r.status).toBe(200);
    expect(r.body.user.role).toBe('admin');
    const me = await api(ctx.app, r.body.access_token).get('/auth/me');
    expect(me.status).toBe(200);
  });

  it('rejects a wrong password', async () => {
    expect((await login(ctx.app, ADMIN.username, 'wrong-password')).status).toBe(401);
  });

  it('rejects requests without a token', async () => {
    expect((await ctx.app.inject({ method: 'GET', url: '/api/v1/stores' })).statusCode).toBe(401);
  });

  it('rotates refresh tokens and refuses reuse', async () => {
    const r = await login(ctx.app, ADMIN.username, ADMIN.password);
    const first = await ctx.app.inject({ method: 'POST', url: '/api/v1/auth/refresh', payload: { refresh_token: r.body.refresh_token, device_id: 'test-device' } });
    expect(first.statusCode).toBe(200);
    const again = await ctx.app.inject({ method: 'POST', url: '/api/v1/auth/refresh', payload: { refresh_token: r.body.refresh_token, device_id: 'test-device' } });
    expect(again.statusCode).toBe(401);
  });

  it('binds a rep to the first device and refuses another', async () => {
    expect((await login(ctx.app, 'repb', PASSWORD, 'device-1')).status).toBe(200);
    expect((await login(ctx.app, 'repb', PASSWORD, 'device-2')).status).toBe(403);
    await w.admin.post(`/users/${w.repB}/unbind-device`);
    expect((await login(ctx.app, 'repb', PASSWORD, 'device-2')).status).toBe(200);
  });

  it('ends sessions of a deactivated user', async () => {
    const tmp = (await w.admin.post('/users', { username: 'tmp', password: PASSWORD, full_name: 'Temp', role: 'supervisor' })).body as { id: string };
    const t = await token(ctx.app, 'tmp');
    expect((await api(ctx.app, t).get('/auth/me')).status).toBe(200);
    await w.admin.post(`/users/${tmp.id}/deactivate`);
    expect((await api(ctx.app, t).get('/auth/me')).status).toBe(401);
    const res = await login(ctx.app, 'tmp');
    expect(res.status).toBe(403);
    expect((res.body as unknown as { error: { code: string } }).error.code).toBe('account_disabled');
  });
});

describe('permissions', () => {
  it('keeps reps out of the admin API', async () => {
    const rep = api(ctx.app, await token(ctx.app, 'repa'));
    expect((await rep.get('/stores')).status).toBe(403);
    expect((await rep.get('/reports/dashboard?from=2026-01-01&to=2026-01-07')).status).toBe(403);
    expect((await rep.post('/users', { username: 'x1', password: PASSWORD, full_name: 'X', role: 'rep' })).status).toBe(403);
  });

  it('keeps supervisors out of admin-only settings', async () => {
    const sup = api(ctx.app, await token(ctx.app, 'sup1'));
    expect((await sup.post('/territories', { name_ar: 'x', governorate: 'y' })).status).toBe(403);
    expect((await sup.put('/settings/checkin_radius_m', { value: 50 })).status).toBe(403);
    expect((await sup.post('/users', { username: 'x2', password: PASSWORD, full_name: 'X', role: 'rep' })).status).toBe(403);
  });

  it('scopes a supervisor to their team territories', async () => {
    const own = await store(ctx.db, w.repA, w.t1, 'متجر الفريق', KARRADA);
    const other = await store(ctx.db, w.repB, w.t2, 'متجر خارج الفريق', { lat: 33.32, lng: 44.33 });
    const sup = api(ctx.app, await token(ctx.app, 'sup1'));
    expect((await sup.get(`/stores/${own}`)).status).toBe(200);
    expect((await sup.get(`/stores/${other}`)).status).toBe(403);
    expect((await sup.post(`/stores/${other}/approve`)).status).toBe(403);
    const list = (await sup.get('/stores?limit=500')).body as { items: { id: string }[] };
    expect(list.items.map((s) => s.id)).toContain(own);
    expect(list.items.map((s) => s.id)).not.toContain(other);
  });

  it('ignores manager-only fields written by a rep', async () => {
    const id = crypto.randomUUID();
    const { writeRow } = await import('../src/modules/sync/applyOp.js');
    await writeRow(ctx.db, { id: w.repA, role: 'rep' }, 'stores', id, {
      name: 'محاولة اعتماد ذاتي', territory_id: w.t1, location: KARRADA, size_code: 'small', category_code: 'category_b', status: 'approved',
    });
    const row = await ctx.db.selectFrom('stores').select(['status', 'owner_rep_id']).where('id', '=', id).executeTakeFirstOrThrow();
    expect(row.status).toBe('pending');
    expect(row.owner_rep_id).toBe(w.repA);
  });

  it('audits every change', async () => {
    const id = await store(ctx.db, w.repA, w.t1, 'متجر للتدقيق', near(KARRADA, 500));
    await w.admin.patch(`/stores/${id}`, { name: 'متجر للتدقيق ٢' });
    await w.admin.post(`/stores/${id}/approve`);
    const actions = await ctx.db.selectFrom('audit_log').select('action').where('row_id', '=', id).orderBy('id').execute();
    expect(actions.map((a) => a.action)).toEqual(['insert', 'update', 'approve']);
  });
});

describe('duplicates and merge', () => {
  it('flags stores sharing a phone and stores close by with a similar name', async () => {
    const a = await store(ctx.db, w.repA, w.t1, 'أسواق النخيل', near(KARRADA, 2000));
    const b = await store(ctx.db, w.repA, w.t1, 'اسواق النخيل', near(KARRADA, 2010));
    const c = await store(ctx.db, w.repA, w.t1, 'بقالة البركة', near(KARRADA, 4000));
    const d = await store(ctx.db, w.repA, w.t1, 'مخبز الفرات', near(KARRADA, 6000));
    await contact(ctx.db, w.repA, c, '07801112233');
    await contact(ctx.db, w.repA, d, '+9647801112233');
    const far = await store(ctx.db, w.repA, w.t1, 'أسواق النخيل', near(KARRADA, 9000));

    const res = (await w.admin.get('/stores/duplicates?limit=500')).body as { items: { a_id: string; b_id: string; reason: string }[] };
    const pairs = res.items.map((p) => [p.a_id, p.b_id].sort().join() + ':' + p.reason);
    expect(pairs).toContain([a, b].sort().join() + ':proximity');
    expect(pairs).toContain([c, d].sort().join() + ':phone');
    expect(res.items.some((p) => p.a_id === far || p.b_id === far)).toBe(false);
  });

  it('merges a duplicate: children move, source is soft-deleted, chosen values win', async () => {
    const keep = await store(ctx.db, w.repA, w.t1, 'ماركت الرافدين', near(KARRADA, 12000));
    const dup = await store(ctx.db, w.repA, w.t1, 'ماركت الرافدين ٢', near(KARRADA, 12005), { address: 'شارع ٦٢' });
    const ph = await contact(ctx.db, w.repA, dup, '07901234567');
    const v = await visit(ctx.db, w.repA, dup, near(KARRADA, 12005), new Date(), 12);

    const r = await w.admin.post(`/stores/${dup}/merge`, { into: keep, fields: { address: 'شارع ٦٢' } });
    expect(r.status).toBe(200);

    const src = await ctx.db.selectFrom('stores').select(['deleted_at', 'merged_into']).where('id', '=', dup).executeTakeFirstOrThrow();
    expect(src.deleted_at).not.toBeNull();
    expect(src.merged_into).toBe(keep);
    const target = await ctx.db.selectFrom('stores').select(['address']).where('id', '=', keep).executeTakeFirstOrThrow();
    expect(target.address).toBe('شارع ٦٢');
    expect((await ctx.db.selectFrom('store_contacts').select('store_id').where('id', '=', ph).executeTakeFirstOrThrow()).store_id).toBe(keep);
    expect((await ctx.db.selectFrom('visits').select('store_id').where('id', '=', v).executeTakeFirstOrThrow()).store_id).toBe(keep);
    const merged = await ctx.db.selectFrom('audit_log').select('row_id').where('action', '=', 'merge').execute();
    expect(merged.length).toBeGreaterThanOrEqual(4);
    // The merged-away store disappears from the registry.
    const list = (await w.admin.get(`/stores?q=${encodeURIComponent('الرافدين')}`)).body as { items: { id: string }[] };
    expect(list.items.map((s) => s.id)).toEqual([keep]);
  });

  it('refuses merging a store into itself', async () => {
    const s = await store(ctx.db, w.repA, w.t1, 'متجر وحيد', near(KARRADA, 15000));
    expect((await w.admin.post(`/stores/${s}/merge`, { into: s })).status).toBe(400);
  });
});

describe('report queries', () => {
  it('counts visits, new stores and durations per rep', async () => {
    const day = new Date();
    const s1 = await store(ctx.db, w.repB, w.t2, 'متجر تقرير ١', { lat: 33.33, lng: 44.34 });
    await visit(ctx.db, w.repB, s1, { lat: 33.33, lng: 44.34 }, new Date(day.getTime() - 3 * 3600_000), 10);
    await visit(ctx.db, w.repB, s1, { lat: 33.33, lng: 44.34 }, new Date(day.getTime() - 2 * 3600_000), 20);
    const today = await sql<{ d: string }>`select to_char(now() at time zone 'Asia/Baghdad', 'YYYY-MM-DD') as d`.execute(ctx.db);
    const d = today.rows[0]!.d;

    const perf = (await w.admin.get(`/reports/rep-performance?from=${d}&to=${d}&rep_id=${w.repB}`)).body as {
      items: { rep_id: string; visits: number; stores_added: number; avg_visit_min: number }[];
    };
    const row = perf.items.find((r) => r.rep_id === w.repB)!;
    expect(row.visits).toBe(2);
    expect(row.stores_added).toBeGreaterThanOrEqual(1);
    expect(row.avg_visit_min).toBeCloseTo(15, 0);

    const dur = (await w.admin.get(`/reports/visit-durations?from=${d}&to=${d}&rep_id=${w.repB}`)).body as {
      items: { visits: number; m5_15: number; m15_30: number }[];
    };
    expect(dur.items[0]).toMatchObject({ visits: 2, m5_15: 1, m15_30: 1 });
  });

  it('computes territory coverage as visited / stores', async () => {
    const cov = (await w.admin.get('/reports/territory-coverage?days=30')).body as { items: { territory_id: string; stores: number; visited: number; pct: number }[] };
    for (const r of cov.items) expect(r.pct).toBeCloseTo(r.stores ? (r.visited / r.stores) * 100 : 0, 0);
    expect(cov.items.find((r) => r.territory_id === w.t2)!.visited).toBeGreaterThanOrEqual(1);
  });

  it('classifies stores by size and category', async () => {
    const cls = (await w.admin.get('/reports/classification')).body as { items: { size_code: string; stores: number }[] };
    const total = cls.items.reduce((a, r) => a + r.stores, 0);
    const actual = await ctx.db.selectFrom('stores').select((e) => e.fn.countAll<number>().as('n')).where('deleted_at', 'is', null).executeTakeFirstOrThrow();
    expect(total).toBe(Number(actual.n));
  });

  it('exports a report as xlsx', async () => {
    const res = await ctx.app.inject({
      method: 'GET',
      url: '/api/v1/reports/classification?format=xlsx',
      headers: { authorization: `Bearer ${await token(ctx.app, ADMIN.username, ADMIN.password)}` },
    });
    expect(res.statusCode).toBe(200);
    expect(res.headers['content-type']).toContain('spreadsheetml');
    expect(res.rawPayload.subarray(0, 2).toString()).toBe('PK');
  });

  it('tracks target progress', async () => {
    const today = await sql<{ d: string }>`select to_char(now() at time zone 'Asia/Baghdad', 'YYYY-MM-DD') as d`.execute(ctx.db);
    await w.admin.post('/targets', { user_ids: [w.repB], metric: 'visits', period: 'daily', target_value: 4, starts_on: today.rows[0]!.d });
    const t = (await w.admin.get(`/targets?user_id=${w.repB}`)).body as { items: { achieved: number; pct: number }[] };
    expect(t.items[0]).toMatchObject({ achieved: 2, pct: 50 });
  });
});

describe('app version check (plan 14)', () => {
  it('answers every platform before sign-in, and only an admin changes it', async () => {
    for (const platform of ['windows', 'ios', 'android']) {
      const r = await ctx.app.inject({ method: 'GET', url: `/api/v1/app/version?platform=${platform}` });
      expect(r.statusCode).toBe(200);
      expect(r.json().platform).toBe(platform);
    }
    expect((await ctx.app.inject({ method: 'GET', url: '/api/v1/app/version?platform=web' })).statusCode).toBe(400);

    const body = { latest: '1.2.0', min_supported: '1.1.0', download_url: 'https://example.com/downloads/MRJ.apk' };
    const admin = api(ctx.app, (await login(ctx.app, ADMIN.username, ADMIN.password)).body.access_token);
    const set = await admin.put('/app/version/android', body);
    expect(set.status).toBe(200);
    expect(set.body).toMatchObject(body);
    expect((await api(ctx.app, await token(ctx.app, 'repa')).put('/app/version/android', body)).status).toBe(403);
  });
});
