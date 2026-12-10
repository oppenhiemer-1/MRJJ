import { sql } from 'kysely';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { autoEndShifts } from '../src/modules/tracking/routes.js';
import { api, setup, token, world, type TestCtx } from './helpers.js';

let ctx: TestCtx;
let w: Awaited<ReturnType<typeof world>>;
let repA: ReturnType<typeof api>;
let repB: ReturnType<typeof api>;
let sup: ReturnType<typeof api>;

beforeAll(async () => {
  ctx = await setup();
  w = await world(ctx.app);
  repA = api(ctx.app, await token(ctx.app, 'repa'));
  repB = api(ctx.app, await token(ctx.app, 'repb'));
  sup = api(ctx.app, await token(ctx.app, 'sup1'));
});
afterAll(async () => ctx.close());

const id = () => crypto.randomUUID();
const ago = (ms: number) => new Date(Date.now() - ms).toISOString();
const point = (over: Record<string, unknown> = {}) => ({
  id: id(), recorded_at: ago(60_000), lat: 33.3, lng: 44.42, accuracy_m: 8, speed_mps: 1.2, battery_pct: 80, is_mocked: false, ...over,
});

describe('shifts', () => {
  it('starts idempotently, ends, and only the owner can end it', async () => {
    const shift = id();
    const start = await repA.post('/shifts/start', { id: shift, started_at: ago(3_600_000) });
    expect(start.status).toBe(200);
    expect((await repA.post('/shifts/start', { id: shift, started_at: ago(10) })).status).toBe(200);
    expect(await ctx.db.selectFrom('shifts').select('id').where('rep_id', '=', w.repA).execute()).toHaveLength(1);

    expect((await repB.post(`/shifts/${shift}/end`, { ended_at: ago(0) })).status).toBe(403);
    expect((await repB.post('/shifts/start', { id: shift, started_at: ago(0) })).status).toBe(403);
    expect((await sup.post('/shifts/start', { id: id(), started_at: ago(0) })).status).toBe(403);

    const end = await repA.post(`/shifts/${shift}/end`, { ended_at: ago(60_000) });
    expect(end.status).toBe(200);
    expect((end.body as { ended_at: string }).ended_at).not.toBeNull();
    const audits = await ctx.db.selectFrom('audit_log').select('action').where('row_id', '=', shift).execute();
    expect(audits.map((a) => a.action).sort()).toEqual(['insert', 'update']);
  });

  it('keeps the earlier end time and closes an older open shift on a new start', async () => {
    const first = id();
    await repB.post('/shifts/start', { id: first, started_at: ago(7_200_000) });
    const second = id();
    await repB.post('/shifts/start', { id: second, started_at: ago(3_600_000) });
    const rows = await ctx.db.selectFrom('shifts').select(['id', 'ended_at']).where('rep_id', '=', w.repB).execute();
    expect(rows.find((r) => r.id === first)?.ended_at).not.toBeNull();
    expect(rows.find((r) => r.id === second)?.ended_at).toBeNull();

    const late = await repB.post(`/shifts/${second}/end`, { ended_at: ago(60_000) });
    const early = await repB.post(`/shifts/${second}/end`, { ended_at: ago(120_000) });
    const again = await repB.post(`/shifts/${second}/end`, { ended_at: ago(0) });
    expect(Date.parse((early.body as { ended_at: string }).ended_at)).toBeLessThan(Date.parse((late.body as { ended_at: string }).ended_at));
    expect((again.body as { ended_at: string }).ended_at).toBe((early.body as { ended_at: string }).ended_at);
  });

  it('auto-ends a shift still open after 23:59 local time', async () => {
    const shift = id();
    // 08:00 Baghdad two days ago; Baghdad is UTC+3 all year.
    const day = new Date(Date.now() - 2 * 86_400_000).toISOString().slice(0, 10);
    const r = await repB.post('/shifts/start', { id: shift, started_at: `${day}T08:00:00+03:00` });
    expect(Date.parse((r.body as { ended_at: string }).ended_at)).toBe(Date.parse(`${day}T23:59:00+03:00`));

    await ctx.db.insertInto('shifts').values({ id: id(), rep_id: w.repB, started_at: new Date(`${day}T09:00:00+03:00`) }).execute();
    await ctx.db.insertInto('shifts').values({ id: id(), rep_id: w.repA, started_at: new Date(Date.now() - 1_800_000) }).execute();
    expect(await autoEndShifts(ctx.db)).toBe(1);
    const open = await ctx.db.selectFrom('shifts').select('rep_id').where('ended_at', 'is', null).execute();
    expect(open.map((o) => o.rep_id)).toEqual([w.repA]);
  });
});

describe('location batches', () => {
  it('validates the batch size and fields', async () => {
    expect((await repA.post('/locations/batch', { points: Array.from({ length: 501 }, () => point()) })).status).toBe(400);
    expect((await repA.post('/locations/batch', { points: [point({ lat: 91 })] })).status).toBe(400);
    expect((await repA.post('/locations/batch', { points: [] })).status).toBe(400);
    expect((await sup.post('/locations/batch', { points: [point()] })).status).toBe(403);
  });

  it('stores the rep\'s own points once, skips bad ones and moves the live position forward only', async () => {
    const shift = id();
    await repA.post('/shifts/start', { id: shift, started_at: ago(600_000) });
    const pts = Array.from({ length: 500 }, (_, i) => point({ shift_id: shift, recorded_at: ago(500_000 - i * 1000), lat: 33.3 + i / 100_000 }));
    const bad = [point({ accuracy_m: 150 }), point({ recorded_at: new Date(Date.now() + 3_600_000).toISOString() }), point({ recorded_at: ago(40 * 86_400_000) })];
    const r = await repA.post('/locations/batch', { points: [...pts.slice(0, 497), ...bad] });
    expect(r.status).toBe(200);
    expect(r.body).toEqual({ received: 500, stored: 497, skipped: 3 });

    const replay = await repA.post('/locations/batch', { points: pts });
    expect(replay.body).toEqual({ received: 500, stored: 3, skipped: 0 });

    const stored = await ctx.db.selectFrom('location_points').select(['rep_id', 'shift_id']).where('rep_id', '=', w.repA).execute();
    expect(stored).toHaveLength(500);
    expect(new Set(stored.map((s) => s.shift_id))).toEqual(new Set([shift]));

    const last = await sql<{ lat: number; recorded_at: Date }>`select ST_Y(location::geometry) as lat, recorded_at from rep_last_location where rep_id = ${w.repA}`.execute(ctx.db);
    expect(last.rows[0]?.lat).toBeCloseTo(33.3 + 499 / 100_000, 6);

    // An older batch arriving late (offline phone) does not move the live position back.
    await repA.post('/locations/batch', { points: [point({ recorded_at: ago(3_600_000), lat: 33.0 })] });
    const still = await sql<{ lat: number }>`select ST_Y(location::geometry) as lat from rep_last_location where rep_id = ${w.repA}`.execute(ctx.db);
    expect(still.rows[0]?.lat).toBeCloseTo(33.3 + 499 / 100_000, 6);

    // The supervisor's live map and the day's track see the rep.
    const live = await sup.get('/reps/live');
    const rep = (live.body as { items: { rep_id: string; lat: number; shift_id: string; signal_lost: boolean }[] }).items.find((i) => i.rep_id === w.repA);
    expect(rep?.shift_id).toBe(shift);
    expect(rep?.signal_lost).toBe(false);
    const date = new Date(Date.now() + 3 * 3_600_000).toISOString().slice(0, 10); // today in Baghdad
    const track = await sup.get(`/reps/${w.repA}/track?date=${date}`);
    expect((track.body as { points: unknown[] }).points.length).toBeGreaterThanOrEqual(490);
  });

  it('never links a point to another rep\'s shift', async () => {
    const other = (await ctx.db.selectFrom('shifts').select('id').where('rep_id', '=', w.repA).executeTakeFirstOrThrow()).id;
    const p = point({ shift_id: other });
    await repB.post('/locations/batch', { points: [p] });
    const row = await ctx.db.selectFrom('location_points').select(['rep_id', 'shift_id']).where('id', '=', p.id).executeTakeFirstOrThrow();
    expect(row).toEqual({ rep_id: w.repB, shift_id: null });
  });
});

describe('tracking events', () => {
  it('stores events idempotently and rejects unknown kinds', async () => {
    const events = [
      { id: id(), kind: 'location_off', occurred_at: ago(1000) },
      { id: id(), kind: 'mock_location', occurred_at: ago(500), detail: { lat: 33.3, lng: 44.4 } },
    ];
    expect((await repA.post('/tracking-events', { events })).body).toEqual({ received: 2, stored: 2 });
    expect((await repA.post('/tracking-events', { events })).body).toEqual({ received: 2, stored: 0 });
    expect((await repA.post('/tracking-events', { events: [{ id: id(), kind: 'nope', occurred_at: ago(0) }] })).status).toBe(400);
    const rows = await ctx.db.selectFrom('tracking_events').select(['rep_id', 'kind']).execute();
    expect(rows.every((r) => r.rep_id === w.repA)).toBe(true);
    const date = new Date(Date.now() + 3 * 3_600_000).toISOString().slice(0, 10);
    const track = await sup.get(`/reps/${w.repA}/track?date=${date}`);
    expect((track.body as { events: { kind: string }[] }).events.map((e) => e.kind)).toEqual(['location_off', 'mock_location']);
  });
});
