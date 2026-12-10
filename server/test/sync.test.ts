import sharp from 'sharp';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { api, PASSWORD, setup, token, world, type TestCtx } from './helpers.js';

let ctx: TestCtx;
let w: Awaited<ReturnType<typeof world>>;

beforeAll(async () => {
  ctx = await setup();
  w = await world(ctx.app);
});
afterAll(async () => ctx.close());

type Fields = Record<string, unknown>;
interface Op { op_id: string; table: string; row_id: string; action: 'upsert' | 'delete'; fields: Fields; client_updated_at: string }
type Pulled = { changes: Record<string, Fields[]>; next_seq: number; has_more: boolean };

/**
 * A minimal device: rows it knows, an outbox and a cursor. Pull skips fields that still have
 * a pending op, the same rule as the app's sync engine (plan section 8).
 */
class Device {
  rows = new Map<string, Fields>();
  outbox: Op[] = [];
  since = 0;
  constructor(private client: ReturnType<typeof api>) {}

  write(table: string, rowId: string, fields: Fields, at: Date) {
    this.rows.set(`${table}:${rowId}`, { ...(this.rows.get(`${table}:${rowId}`) ?? {}), ...fields });
    this.outbox.push({ op_id: crypto.randomUUID(), table, row_id: rowId, action: 'upsert', fields, client_updated_at: at.toISOString() });
  }

  async push() {
    while (this.outbox.length > 0) {
      const batch = this.outbox.slice(0, 100);
      const r = await this.client.post('/sync/push', { ops: batch });
      expect(r.status).toBe(200);
      for (const res of (r.body as { results: { status: string; reason?: unknown }[] }).results) expect(res.status, JSON.stringify(res.reason)).toBe('applied');
      this.outbox = this.outbox.slice(batch.length);
    }
  }

  async pull() {
    for (;;) {
      const r = await this.client.get(`/sync/pull?since=${this.since}&limit=150`);
      expect(r.status).toBe(200);
      const body = r.body as Pulled;
      for (const [table, rows] of Object.entries(body.changes)) {
        for (const row of rows) {
          const key = `${table}:${String(row['id'] ?? row['key'])}`;
          const pending = new Set(this.outbox.filter((o) => `${o.table}:${o.row_id}` === key).flatMap((o) => Object.keys(o.fields)));
          const kept = Object.fromEntries(Object.entries(row).filter(([k]) => !pending.has(k)));
          this.rows.set(key, { ...(this.rows.get(key) ?? {}), ...kept });
        }
      }
      this.since = body.next_seq;
      if (!body.has_more) return;
    }
  }

  stores() {
    return [...this.rows.entries()].filter(([k]) => k.startsWith('stores:')).map(([k, v]) => [k, v['name'], v['notes']] as const).sort();
  }
}

const AT = { lat: 33.3, lng: 44.42 };
const storeFields = (name: string, territory: string, i: number) => ({
  name, territory_id: territory, location: { lat: AT.lat + i / 10000, lng: AT.lng }, size_code: 'medium', category_code: 'category_a',
});

describe('sync', () => {
  it('converges two offline devices that edit the same store, whichever pushes first', async () => {
    const repA = api(ctx.app, await token(ctx.app, 'repa'));
    const sup = api(ctx.app, await token(ctx.app, 'sup1', PASSWORD));
    const phone = new Device(repA);
    const tablet = new Device(sup);
    const t0 = Date.now();

    // 100 stores on each device while offline.
    for (let i = 0; i < 100; i++) phone.write('stores', crypto.randomUUID(), storeFields(`A${i}`, w.t1, i), new Date(t0 + i));
    for (let i = 0; i < 100; i++) tablet.write('stores', crypto.randomUUID(), { ...storeFields(`B${i}`, w.t1, i + 100), owner_rep_id: w.repA }, new Date(t0 + i));
    await phone.push();
    await tablet.pull();

    // Both edit the same store offline: different fields merge, the later timestamp wins on the shared one.
    const shared = [...phone.rows.keys()].find((k) => k.startsWith('stores:'))!.split(':')[1]!;
    phone.write('stores', shared, { name: 'phone name', notes: 'phone note' }, new Date(t0 + 10_000));
    tablet.write('stores', shared, { name: 'tablet name' }, new Date(t0 + 20_000));

    await tablet.push();
    await phone.push();
    await phone.pull();
    await tablet.pull();

    expect(phone.stores()).toHaveLength(200);
    expect(phone.stores()).toEqual(tablet.stores());
    const row = phone.rows.get(`stores:${shared}`)!;
    expect(row['name']).toBe('tablet name');
    expect(row['notes']).toBe('phone note');

    const server = await ctx.db.selectFrom('stores').select(({ fn }) => fn.countAll<string>().as('n')).where('territory_id', '=', w.t1).executeTakeFirstOrThrow();
    expect(Number(server.n)).toBe(200);
  });

  it('replaying the same push three times creates nothing twice', async () => {
    const repA = api(ctx.app, await token(ctx.app, 'repa'));
    const id = crypto.randomUUID();
    const ops = [{ op_id: crypto.randomUUID(), table: 'stores', row_id: id, action: 'upsert', fields: storeFields('Replay', w.t1, 999), client_updated_at: new Date().toISOString() }];
    const seqs: number[] = [];
    for (let i = 0; i < 3; i++) {
      const r = await repA.post('/sync/push', { ops });
      seqs.push((r.body as { results: { server_seq: number }[] }).results[0]!.server_seq);
    }
    expect(new Set(seqs).size).toBe(1);
    const n = await ctx.db.selectFrom('stores').select(({ fn }) => fn.countAll<string>().as('n')).where('name', '=', 'Replay').executeTakeFirstOrThrow();
    expect(Number(n.n)).toBe(1);
    const audits = await ctx.db.selectFrom('audit_log').select(({ fn }) => fn.countAll<string>().as('n')).where('row_id', '=', id).executeTakeFirstOrThrow();
    expect(Number(audits.n)).toBe(1);
  });

  it('pulls only rows in the rep territories, with locations as lat/lng and reference data', async () => {
    const repB = new Device(api(ctx.app, await token(ctx.app, 'repb')));
    await repB.pull();
    expect(repB.stores()).toHaveLength(0);
    expect([...repB.rows.keys()].some((k) => k.startsWith('lookup_options:'))).toBe(true);
    expect([...repB.rows.keys()].filter((k) => k.startsWith('territories:'))).toEqual([`territories:${w.t2}`]);

    const repA = new Device(api(ctx.app, await token(ctx.app, 'repa')));
    await repA.pull();
    const anyStore = [...repA.rows.entries()].find(([k]) => k.startsWith('stores:'))![1];
    expect(anyStore['location']).toMatchObject({ lat: expect.any(Number), lng: expect.any(Number) });
    expect(anyStore).not.toHaveProperty('field_ts');
  });

  it('delivers the app lock time to reps and passes on an admin change (plan 10.1)', async () => {
    const repB = new Device(api(ctx.app, await token(ctx.app, 'repb')));
    await repB.pull();
    expect(Number(repB.rows.get('settings:app_lock_minutes')?.['value'])).toBe(5);
    try {
      expect((await w.admin.put('/settings/app_lock_minutes', { value: 2 })).status).toBe(200);
      await repB.pull();
      expect(Number(repB.rows.get('settings:app_lock_minutes')?.['value'])).toBe(2);
    } finally {
      await w.admin.put('/settings/app_lock_minutes', { value: 5 });
    }
  });

  it('rejects a bad op with a reason and still applies the ones behind it', async () => {
    const repA = api(ctx.app, await token(ctx.app, 'repa'));
    const bad = { op_id: crypto.randomUUID(), table: 'stores', row_id: crypto.randomUUID(), action: 'upsert', fields: storeFields('Elsewhere', w.t2, 1), client_updated_at: new Date().toISOString() };
    const good = { op_id: crypto.randomUUID(), table: 'stores', row_id: crypto.randomUUID(), action: 'upsert', fields: storeFields('Mine', w.t1, 2), client_updated_at: new Date().toISOString() };
    const r = await repA.post('/sync/push', { ops: [bad, good] });
    const results = (r.body as { results: { status: string; reason?: { code: string } }[] }).results;
    expect(results[0]!.status).toBe('rejected');
    expect(results[0]!.reason?.code).toBe('forbidden');
    expect(results[1]!.status).toBe('applied');
  });
});

describe('photo upload', () => {
  it('stores the binary for a synced photo row, records its key and serves it full and as a thumbnail', async () => {
    const repA = api(ctx.app, await token(ctx.app, 'repa'));
    const storeId = crypto.randomUUID();
    const photoId = crypto.randomUUID();
    const at = new Date().toISOString();
    await repA.post('/sync/push', { ops: [
      { op_id: crypto.randomUUID(), table: 'stores', row_id: storeId, action: 'upsert', fields: storeFields('Photo store', w.t1, 3), client_updated_at: at },
      { op_id: crypto.randomUUID(), table: 'photos', row_id: photoId, action: 'upsert', fields: { store_id: storeId, kind: 'storefront', taken_at: at }, client_updated_at: at },
    ] });
    const jpeg = await sharp({ create: { width: 1600, height: 1200, channels: 3, background: '#808080' } }).jpeg({ quality: 75 }).toBuffer();
    const boundary = '----mrj';
    const payload = Buffer.concat([
      Buffer.from(`--${boundary}\r\nContent-Disposition: form-data; name="file"; filename="p.jpg"\r\nContent-Type: image/jpeg\r\n\r\n`),
      jpeg,
      Buffer.from(`\r\n--${boundary}--\r\n`),
    ]);
    const t = await token(ctx.app, 'repa');
    const send = () => ctx.app.inject({ method: 'POST', url: `/api/v1/photos/${photoId}/upload`, headers: { authorization: `Bearer ${t}`, 'content-type': `multipart/form-data; boundary=${boundary}` }, payload });
    expect((await send()).statusCode).toBe(200);
    expect((await send()).statusCode).toBe(200);
    const row = await ctx.db.selectFrom('photos').select(['storage_key', 'bytes']).where('id', '=', photoId).executeTakeFirstOrThrow();
    expect(row.storage_key).toBe(`photos/${photoId}.jpg`);
    expect(row.bytes).toBe(jpeg.length);

    const get = (query: string) => ctx.app.inject({ method: 'GET', url: `/api/v1/photos/${photoId}${query}`, headers: { authorization: `Bearer ${t}` } });
    const full = await get('');
    expect(full.statusCode).toBe(200);
    expect(full.rawPayload.equals(jpeg)).toBe(true);
    for (let i = 0; i < 2; i++) { // the first request makes the thumbnail, the second serves the kept copy
      const thumb = await get('?size=thumb');
      expect(thumb.statusCode).toBe(200);
      const meta = await sharp(thumb.rawPayload).metadata();
      expect([meta.format, meta.width, meta.height]).toEqual(['jpeg', 400, 300]);
    }
    expect((await get('?size=huge')).statusCode).toBe(400);

    const repB = await token(ctx.app, 'repb');
    const other = await ctx.app.inject({ method: 'POST', url: `/api/v1/photos/${photoId}/upload`, headers: { authorization: `Bearer ${repB}`, 'content-type': `multipart/form-data; boundary=${boundary}` }, payload });
    expect(other.statusCode).toBe(403);
  });
});
