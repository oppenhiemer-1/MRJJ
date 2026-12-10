import type { FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import { z } from 'zod';
import type { Database } from '../../db/index.js';
import { forbidden, notFound } from '../../lib/errors.js';
import { loadSettings } from '../settings/routes.js';

/**
 * Shifts, location batches and tracking events from the rep's phone (plan sections 7 and 9).
 * These tables are append-only tracking data outside pull sync, so they are written here, not through applyOp.
 */

const TZ = 'Asia/Baghdad';
const Ts = z.string().datetime({ offset: true });
const Id = z.string().uuid();

const ShiftStart = z.object({ id: Id, started_at: Ts });
const ShiftEnd = z.object({ ended_at: Ts });

const Point = z.object({
  id: Id,
  shift_id: Id.nullable().optional(),
  recorded_at: Ts,
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
  accuracy_m: z.number().min(0).max(100000).nullable().optional(),
  speed_mps: z.number().min(0).max(1000).nullable().optional(),
  battery_pct: z.number().int().min(0).max(100).nullable().optional(),
  is_mocked: z.boolean().default(false),
});
const Batch = z.object({ points: z.array(Point).min(1).max(500) });

export const TRACKING_EVENT_KINDS = ['location_off', 'permission_downgraded', 'mock_location'] as const;
const Event = z.object({
  id: Id,
  kind: z.enum(TRACKING_EVENT_KINDS),
  occurred_at: Ts,
  detail: z.record(z.string().max(40), z.union([z.string().max(200), z.number(), z.boolean(), z.null()])).nullable().optional(),
});
const Events = z.object({ events: z.array(Event).min(1).max(100) });

/** Points older than this, or stamped in the future by a wrong phone clock, are acknowledged but not stored. */
const MAX_POINT_AGE_DAYS = 31;
const MAX_CLOCK_SKEW_MS = 10 * 60_000;

type Shift = { id: string; rep_id: string; started_at: Date; ended_at: Date | null };

async function audit(db: Database, rowId: string, action: string, changed: Record<string, { old: unknown; new: unknown }>, actorId: string) {
  await db.insertInto('audit_log').values({ table_name: 'shifts', row_id: rowId, action, changed: JSON.stringify(changed), actor_id: actorId }).execute();
}

/**
 * Ends every shift still open after 23:59 local time of the day it started (plan section 9).
 * Runs periodically from index.ts and after each shift start.
 */
export async function autoEndShifts(db: Database): Promise<number> {
  const end = sql`((s.started_at at time zone ${TZ})::date + time '23:59') at time zone ${TZ}`;
  const res = await sql<{ id: string; rep_id: string; ended_at: Date }>`
    update shifts s set ended_at = ${end}
    where s.ended_at is null and now() >= ${end}
    returning s.id, s.rep_id, s.ended_at`.execute(db);
  for (const r of res.rows) await audit(db, r.id, 'auto_end', { ended_at: { old: null, new: r.ended_at } }, r.rep_id);
  return res.rows.length;
}

export async function trackingRoutes(app: FastifyInstance) {
  const rep = app.auth('rep');

  /** Idempotent by id: the phone creates the id and retries until it gets an answer. */
  app.post('/shifts/start', { preHandler: rep }, async (req) => {
    const body = ShiftStart.parse(req.body);
    const repId = req.actor.id;
    return app.db.transaction().execute(async (tx) => {
      const existing = await tx.selectFrom('shifts').selectAll().where('id', '=', body.id).executeTakeFirst();
      if (existing) {
        if (existing.rep_id !== repId) throw forbidden();
        return existing;
      }
      const startedAt = new Date(Math.min(Date.parse(body.started_at), Date.now()));
      // One open shift per rep: a new start closes any earlier one still open.
      const closed = await tx.updateTable('shifts').set({ ended_at: startedAt })
        .where('rep_id', '=', repId).where('ended_at', 'is', null).where('started_at', '<=', startedAt)
        .returning('id').execute();
      for (const c of closed) await audit(tx, c.id, 'update', { ended_at: { old: null, new: startedAt } }, repId);
      await tx.insertInto('shifts').values({ id: body.id, rep_id: repId, started_at: startedAt }).execute();
      await audit(tx, body.id, 'insert', { started_at: { old: null, new: startedAt } }, repId);
      await autoEndShifts(tx);
      return tx.selectFrom('shifts').selectAll().where('id', '=', body.id).executeTakeFirstOrThrow();
    });
  });

  /** Keeps the earliest end: a late upload of the real end time corrects a server auto-end, never the reverse. */
  app.post('/shifts/:id/end', { preHandler: rep }, async (req) => {
    const { id } = z.object({ id: Id }).parse(req.params);
    const body = ShiftEnd.parse(req.body);
    return app.db.transaction().execute(async (tx) => {
      const shift = await sql<Shift>`select id, rep_id, started_at, ended_at from shifts where id = ${id} for update`.execute(tx);
      const s = shift.rows[0];
      if (!s) throw notFound('Shift not found');
      if (s.rep_id !== req.actor.id) throw forbidden();
      const sent = Math.max(s.started_at.getTime(), Math.min(Date.parse(body.ended_at), Date.now()));
      const next = new Date(s.ended_at ? Math.min(s.ended_at.getTime(), sent) : sent);
      if (s.ended_at?.getTime() !== next.getTime()) {
        await tx.updateTable('shifts').set({ ended_at: next }).where('id', '=', id).execute();
        await audit(tx, id, 'update', { ended_at: { old: s.ended_at, new: next } }, req.actor.id);
      }
      return { ...s, ended_at: next };
    });
  });

  /** Up to 500 points of the signed-in rep. Replays are ignored; the newest point moves the live position. */
  app.post('/locations/batch', { preHandler: rep, bodyLimit: 1024 * 1024 }, async (req) => {
    const { points } = Batch.parse(req.body);
    const repId = req.actor.id;
    const maxAccuracy = (await loadSettings(app.db))['tracking_min_accuracy_m'] ?? 100;
    const now = Date.now();
    const keep = points.filter((p) => {
      const t = Date.parse(p.recorded_at);
      return t <= now + MAX_CLOCK_SKEW_MS && t >= now - MAX_POINT_AGE_DAYS * 86_400_000 && (p.accuracy_m ?? 0) <= maxAccuracy;
    });
    if (keep.length === 0) return { received: points.length, stored: 0, skipped: points.length };

    const rows = JSON.stringify(keep.map((p) => ({ ...p, shift_id: p.shift_id ?? null })));
    // Partition bounds are dates in the server's time zone: cover the UTC month of each point ± a day.
    const months = [...new Set(keep.flatMap((p) => [-1, 1].map((d) => new Date(Date.parse(p.recorded_at) + d * 86_400_000).toISOString().slice(0, 7))))];
    const newest = keep.reduce((a, b) => (Date.parse(b.recorded_at) > Date.parse(a.recorded_at) ? b : a));
    const stored = await app.db.transaction().execute(async (tx) => {
      for (const m of months) await sql`select ensure_location_partition(${`${m}-01`}::date)`.execute(tx);
      const ins = await sql`
        insert into location_points (id, rep_id, shift_id, recorded_at, location, accuracy_m, speed_mps, battery_pct, is_mocked)
        select p.id, ${repId}::uuid,
          case when exists (select 1 from shifts s where s.id = p.shift_id and s.rep_id <> ${repId}::uuid) then null else p.shift_id end,
          p.recorded_at, ST_SetSRID(ST_MakePoint(p.lng, p.lat), 4326)::geography, p.accuracy_m, p.speed_mps, p.battery_pct, p.is_mocked
        from jsonb_to_recordset(${rows}::jsonb) as p(id uuid, shift_id uuid, recorded_at timestamptz, lat float8, lng float8,
          accuracy_m real, speed_mps real, battery_pct smallint, is_mocked boolean)
        on conflict do nothing`.execute(tx);
      await sql`
        insert into rep_last_location (rep_id, recorded_at, location, accuracy_m, battery_pct)
        values (${repId}, ${newest.recorded_at}, ST_SetSRID(ST_MakePoint(${newest.lng}, ${newest.lat}), 4326)::geography,
          ${newest.accuracy_m ?? null}, ${newest.battery_pct ?? null})
        on conflict (rep_id) do update set recorded_at = excluded.recorded_at, location = excluded.location,
          accuracy_m = excluded.accuracy_m, battery_pct = excluded.battery_pct
        where rep_last_location.recorded_at < excluded.recorded_at`.execute(tx);
      return Number(ins.numAffectedRows ?? 0);
    });
    return { received: points.length, stored, skipped: points.length - keep.length };
  });

  /** Location services off, permission downgraded, mocked location (plan section 9). Idempotent by id. */
  app.post('/tracking-events', { preHandler: rep }, async (req) => {
    const { events } = Events.parse(req.body);
    const rows = events.map((e) => ({ id: e.id, rep_id: req.actor.id, kind: e.kind, occurred_at: e.occurred_at, detail: e.detail ? JSON.stringify(e.detail) : null }));
    const res = await app.db.insertInto('tracking_events').values(rows).onConflict((oc) => oc.column('id').doNothing()).executeTakeFirst();
    return { received: events.length, stored: Number(res.numInsertedOrUpdatedRows ?? 0) };
  });
}

