import type { FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import { z } from 'zod';
import { teamRepIds } from '../../lib/actor.js';
import { forbidden } from '../../lib/errors.js';
import { loadSettings } from '../settings/routes.js';
import { targetProgress } from '../targets/progress.js';

const DateStr = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
/** Business day boundaries are in Iraq local time (UTC+3, no DST). */
const TZ = 'Asia/Baghdad';

export async function locationsRoutes(app: FastifyInstance) {
  const managers = app.auth('supervisor', 'admin');

  async function assertRep(actorId: string, role: 'rep' | 'supervisor' | 'admin', repId: string) {
    const team = await teamRepIds(app.db, { id: actorId, role });
    if (team !== null && !team.includes(repId)) throw forbidden();
  }

  app.get('/reps/live', { preHandler: managers }, async (req) => {
    const team = await teamRepIds(app.db, req.actor);
    const s = await loadSettings(app.db);
    const lostMin = s['signal_lost_minutes'] ?? 10;
    const scope = team === null ? sql`true` : sql`u.id = any(${team}::uuid[])`;
    const res = await sql<{
      rep_id: string; full_name: string; lat: number | null; lng: number | null; recorded_at: Date | null;
      battery_pct: number | null; accuracy_m: number | null; shift_id: string | null; shift_started_at: Date | null;
      signal_lost: boolean; visits_today: number; stores_today: number; territory_name: string | null;
    }>`
      select u.id as rep_id, u.full_name,
        ST_Y(l.location::geometry) as lat, ST_X(l.location::geometry) as lng, l.recorded_at, l.battery_pct, l.accuracy_m,
        sh.id as shift_id, sh.started_at as shift_started_at,
        (sh.id is not null and (l.recorded_at is null or l.recorded_at < now() - make_interval(mins => ${lostMin}))) as signal_lost,
        (select count(*)::int from visits v where v.rep_id = u.id and v.deleted_at is null
           and v.check_in_at >= (date_trunc('day', now() at time zone ${TZ}) at time zone ${TZ})) as visits_today,
        (select count(*)::int from stores st where st.owner_rep_id = u.id and st.deleted_at is null
           and st.created_at >= (date_trunc('day', now() at time zone ${TZ}) at time zone ${TZ})) as stores_today,
        (select t.name_ar from user_territories ut join territories t on t.id = ut.territory_id where ut.user_id = u.id order by t.name_ar limit 1) as territory_name
      from users u
      left join rep_last_location l on l.rep_id = u.id
      left join lateral (select id, started_at from shifts where rep_id = u.id and ended_at is null order by started_at desc limit 1) sh on true
      where u.role = 'rep' and u.is_active and ${scope}
      order by u.full_name, u.id
      limit 5000`.execute(app.db);
    return { items: res.rows, signal_lost_minutes: lostMin };
  });

  app.get('/reps/:id/track', { preHandler: managers }, async (req) => {
    const { id } = z.object({ id: z.string().uuid() }).parse(req.params);
    const { date } = z.object({ date: DateStr }).parse(req.query);
    await assertRep(req.actor.id, req.actor.role, id);
    const from = sql`(${date}::date::timestamp at time zone ${TZ})`;
    const to = sql`((${date}::date + 1)::timestamp at time zone ${TZ})`;
    const [points, visits, shifts, events] = await Promise.all([
      // A day of tracking is bounded by the sampling rule (≤ 1 point / 60 s while moving) — max ~1440 rows.
      sql<{ lat: number; lng: number; recorded_at: Date; accuracy_m: number | null; is_mocked: boolean }>`
        select ST_Y(location::geometry) as lat, ST_X(location::geometry) as lng, recorded_at, accuracy_m, is_mocked
        from location_points where rep_id = ${id} and recorded_at >= ${from} and recorded_at < ${to}
        order by recorded_at limit 5000`.execute(app.db),
      sql<{ id: string; store_id: string; store_name: string; lat: number; lng: number; check_in_at: Date; check_out_at: Date | null; cooperation_level: number | null }>`
        select v.id, v.store_id, s.name as store_name, ST_Y(v.check_in_location::geometry) as lat, ST_X(v.check_in_location::geometry) as lng,
          v.check_in_at, v.check_out_at, v.cooperation_level
        from visits v join stores s on s.id = v.store_id
        where v.rep_id = ${id} and v.deleted_at is null and v.check_in_at >= ${from} and v.check_in_at < ${to}
        order by v.check_in_at limit 500`.execute(app.db),
      sql<{ id: string; started_at: Date; ended_at: Date | null }>`
        select id, started_at, ended_at from shifts where rep_id = ${id} and started_at < ${to} and coalesce(ended_at, now()) >= ${from}
        order by started_at limit 50`.execute(app.db),
      sql<{ kind: string; occurred_at: Date }>`
        select kind, occurred_at from tracking_events where rep_id = ${id} and occurred_at >= ${from} and occurred_at < ${to}
        order by occurred_at limit 500`.execute(app.db),
    ]);
    const distance = await sql<{ m: number | null }>`
      select ST_Length(ST_MakeLine(location::geometry order by recorded_at)::geography)::float8 as m
      from location_points where rep_id = ${id} and recorded_at >= ${from} and recorded_at < ${to}`.execute(app.db);
    return {
      points: points.rows, visits: visits.rows, shifts: shifts.rows, events: events.rows,
      distance_m: distance.rows[0]?.m ?? 0,
    };
  });

  app.get('/reps/:id/summary', { preHandler: managers }, async (req) => {
    const { id } = z.object({ id: z.string().uuid() }).parse(req.params);
    await assertRep(req.actor.id, req.actor.role, id);
    const dayStart = sql`(date_trunc('day', now() at time zone ${TZ}) at time zone ${TZ})`;
    const monthStart = sql`(date_trunc('month', now() at time zone ${TZ}) at time zone ${TZ})`;
    const counts = await sql<{
      visits_today: number; stores_today: number; visits_month: number; stores_month: number;
      avg_visit_min: number | null; avg_coop: number | null; tasks_open: number; tasks_done_month: number;
    }>`
      select
        (select count(*)::int from visits where rep_id = ${id} and deleted_at is null and check_in_at >= ${dayStart}) as visits_today,
        (select count(*)::int from stores where owner_rep_id = ${id} and deleted_at is null and created_at >= ${dayStart}) as stores_today,
        (select count(*)::int from visits where rep_id = ${id} and deleted_at is null and check_in_at >= ${monthStart}) as visits_month,
        (select count(*)::int from stores where owner_rep_id = ${id} and deleted_at is null and created_at >= ${monthStart}) as stores_month,
        (select avg(extract(epoch from (check_out_at - check_in_at)) / 60)::float8 from visits
           where rep_id = ${id} and deleted_at is null and check_out_at is not null and check_in_at >= ${monthStart}) as avg_visit_min,
        (select avg(cooperation_level)::float8 from visits where rep_id = ${id} and deleted_at is null and check_in_at >= ${monthStart}) as avg_coop,
        (select count(*)::int from tasks where assigned_to = ${id} and deleted_at is null and status = 'open') as tasks_open,
        (select count(*)::int from tasks where assigned_to = ${id} and deleted_at is null and status = 'done' and completed_at >= ${monthStart}) as tasks_done_month
    `.execute(app.db);
    const shift = await app.db.selectFrom('shifts').select(['id', 'started_at', 'ended_at'])
      .where('rep_id', '=', id).orderBy('started_at', 'desc').limit(1).executeTakeFirst();
    const visitsToday = await sql<{ id: string; store_id: string; store_name: string; territory_name: string; check_in_at: Date; check_out_at: Date | null; cooperation_level: number | null; auto_closed: boolean }>`
      select v.id, v.store_id, s.name as store_name, t.name_ar as territory_name, v.check_in_at, v.check_out_at, v.cooperation_level, v.auto_closed
      from visits v join stores s on s.id = v.store_id join territories t on t.id = s.territory_id
      where v.rep_id = ${id} and v.deleted_at is null and v.check_in_at >= ${dayStart}
      order by v.check_in_at desc limit 200`.execute(app.db);
    const tasks = await app.db.selectFrom('tasks').select(['id', 'title', 'type', 'priority', 'status', 'due_date', 'store_id'])
      .where('assigned_to', '=', id).where('deleted_at', 'is', null).where('status', '=', 'open')
      .orderBy('due_date').orderBy('id').limit(50).execute();
    return {
      ...counts.rows[0],
      shift: shift ?? null,
      visits_today: visitsToday.rows,
      visits_today_count: counts.rows[0]?.visits_today ?? 0,
      open_tasks: tasks,
      targets: await targetProgress(app.db, [id]),
    };
  });
}
