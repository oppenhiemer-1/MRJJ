import { sql, type RawBuilder } from 'kysely';
import type { Database } from '../../db/index.js';

export const TZ = 'Asia/Baghdad';

export interface Range {
  from: string; // YYYY-MM-DD inclusive, Iraq local
  to: string; // YYYY-MM-DD inclusive
}

export interface Scope {
  reps: string[] | null; // null = all
  territories: string[] | null;
  territoryId?: string;
  repId?: string;
}

const start = (r: Range) => sql`(${r.from}::date::timestamp at time zone ${TZ})`;
const end = (r: Range) => sql`((${r.to}::date + 1)::timestamp at time zone ${TZ})`;

function repScope(s: Scope, col: RawBuilder<unknown>): RawBuilder<unknown> {
  const c: RawBuilder<unknown>[] = [sql`true`];
  if (s.reps !== null) c.push(sql`${col} = any(${s.reps}::uuid[])`);
  if (s.repId) c.push(sql`${col} = ${s.repId}`);
  if (s.territoryId) c.push(sql`exists (select 1 from user_territories ut where ut.user_id = ${col} and ut.territory_id = ${s.territoryId})`);
  return sql.join(c, sql` and `);
}

function terrScope(s: Scope, col: RawBuilder<unknown>): RawBuilder<unknown> {
  const c: RawBuilder<unknown>[] = [sql`true`];
  if (s.territories !== null) c.push(sql`${col} = any(${s.territories.length ? s.territories : ['00000000-0000-0000-0000-000000000000']}::uuid[])`);
  if (s.territoryId) c.push(sql`${col} = ${s.territoryId}`);
  return sql.join(c, sql` and `);
}

export interface RepPerformanceRow {
  rep_id: string; rep_name: string; territory_name: string | null; stores_added: number; visits: number;
  avg_visit_min: number | null; avg_coop: number | null; shift_hours: number; distance_km: number;
  tasks_done: number; target_pct: number | null;
}

export async function repPerformance(db: Database, r: Range, s: Scope): Promise<RepPerformanceRow[]> {
  const res = await sql<RepPerformanceRow>`
    with reps as (
      select u.id, u.full_name from users u where u.role = 'rep' and ${repScope(s, sql`u.id`)}
    ),
    v as (
      select rep_id, count(*)::int as visits,
        avg(extract(epoch from (check_out_at - check_in_at)) / 60) filter (where check_out_at is not null)::float8 as avg_visit_min,
        avg(cooperation_level)::float8 as avg_coop
      from visits where deleted_at is null and check_in_at >= ${start(r)} and check_in_at < ${end(r)}
        and rep_id in (select id from reps)
      group by rep_id
    ),
    st as (
      select owner_rep_id as rep_id, count(*)::int as n from stores
      where deleted_at is null and created_at >= ${start(r)} and created_at < ${end(r)} and owner_rep_id in (select id from reps)
      group by owner_rep_id
    ),
    sh as (
      select rep_id, sum(extract(epoch from (least(coalesce(ended_at, now()), ${end(r)}) - greatest(started_at, ${start(r)}))) / 3600)::float8 as hours
      from shifts where started_at < ${end(r)} and coalesce(ended_at, now()) > ${start(r)} and rep_id in (select id from reps)
      group by rep_id
    ),
    d as (
      select rep_id, sum(m)::float8 / 1000 as km from (
        select rep_id, ST_Length(ST_MakeLine(location::geometry order by recorded_at)::geography) as m
        from location_points
        where recorded_at >= ${start(r)} and recorded_at < ${end(r)} and rep_id in (select id from reps) and not is_mocked
        group by rep_id, shift_id
      ) x group by rep_id
    ),
    tk as (
      select assigned_to as rep_id, count(*)::int as n from tasks
      where deleted_at is null and status = 'done' and completed_at >= ${start(r)} and completed_at < ${end(r)}
      group by assigned_to
    )
    select reps.id as rep_id, reps.full_name as rep_name,
      (select t.name_ar from user_territories ut join territories t on t.id = ut.territory_id where ut.user_id = reps.id order by t.name_ar limit 1) as territory_name,
      coalesce(st.n, 0) as stores_added, coalesce(v.visits, 0) as visits, v.avg_visit_min, v.avg_coop,
      coalesce(sh.hours, 0) as shift_hours, coalesce(d.km, 0) as distance_km, coalesce(tk.n, 0) as tasks_done,
      null::float8 as target_pct
    from reps
    left join v on v.rep_id = reps.id left join st on st.rep_id = reps.id left join sh on sh.rep_id = reps.id
    left join d on d.rep_id = reps.id left join tk on tk.rep_id = reps.id
    order by coalesce(v.visits, 0) desc, reps.full_name
    limit 5000`.execute(db);
  return res.rows;
}

export interface DailyPoint { day: string; visits: number; target: number; stores: number }

/** Visits per day with the summed daily-equivalent visit target of the reps in scope. */
export async function dailySeries(db: Database, r: Range, s: Scope): Promise<DailyPoint[]> {
  const res = await sql<DailyPoint>`
    with days as (select generate_series(${r.from}::date, ${r.to}::date, interval '1 day')::date as day),
    reps as (select u.id from users u where u.role = 'rep' and ${repScope(s, sql`u.id`)})
    select to_char(days.day, 'YYYY-MM-DD') as day,
      (select count(*)::int from visits v where v.deleted_at is null and v.rep_id in (select id from reps)
         and v.check_in_at >= (days.day::timestamp at time zone ${TZ}) and v.check_in_at < ((days.day + 1)::timestamp at time zone ${TZ})) as visits,
      (select count(*)::int from stores st where st.deleted_at is null and st.owner_rep_id in (select id from reps)
         and st.created_at >= (days.day::timestamp at time zone ${TZ}) and st.created_at < ((days.day + 1)::timestamp at time zone ${TZ})) as stores,
      coalesce((select round(sum(tg.target_value::numeric / case tg.period when 'daily' then 1 when 'weekly' then 7 else 30 end))::int
         from targets tg where tg.deleted_at is null and tg.metric = 'visits' and tg.user_id in (select id from reps)
           and tg.starts_on <= days.day and (tg.ends_on is null or tg.ends_on >= days.day)), 0) as target
    from days order by days.day
    limit 400`.execute(db);
  return res.rows;
}

export interface CoverageRow { territory_id: string; territory_name: string; governorate: string; stores: number; visited: number; pct: number }

export async function territoryCoverage(db: Database, days: number, s: Scope): Promise<CoverageRow[]> {
  const res = await sql<CoverageRow>`
    select t.id as territory_id, t.name_ar as territory_name, t.governorate,
      count(st.id)::int as stores,
      count(st.id) filter (where exists (select 1 from visits v where v.store_id = st.id and v.deleted_at is null
        and v.check_in_at >= now() - make_interval(days => ${days})))::int as visited,
      0::float8 as pct
    from territories t
    left join stores st on st.territory_id = t.id and st.deleted_at is null and st.merged_into is null
    where t.deleted_at is null and ${terrScope(s, sql`t.id`)}
    group by t.id
    order by t.name_ar
    limit 5000`.execute(db);
  return res.rows.map((x) => ({ ...x, pct: x.stores ? Math.round((x.visited / x.stores) * 1000) / 10 : 0 }));
}

export interface ClassificationRow { size_code: string; category_code: string; stores: number; benchmark: number; with_warehouse: number }

export async function classification(db: Database, r: Range | null, s: Scope): Promise<ClassificationRow[]> {
  const range = r ? sql`st.created_at >= ${start(r)} and st.created_at < ${end(r)}` : sql`true`;
  const res = await sql<ClassificationRow>`
    select st.size_code, st.category_code, count(*)::int as stores,
      count(*) filter (where st.is_benchmark)::int as benchmark,
      count(*) filter (where st.has_warehouse)::int as with_warehouse
    from stores st
    where st.deleted_at is null and st.merged_into is null and ${range} and ${terrScope(s, sql`st.territory_id`)}
      and ${s.repId ? sql`st.owner_rep_id = ${s.repId}` : sql`true`}
    group by st.size_code, st.category_code
    order by st.size_code, st.category_code
    limit 1000`.execute(db);
  return res.rows;
}

export interface DurationRow { rep_id: string; rep_name: string; visits: number; avg_min: number | null; median_min: number | null; under_5: number; m5_15: number; m15_30: number; m30_60: number; over_60: number; auto_closed: number }

export async function visitDurations(db: Database, r: Range, s: Scope): Promise<DurationRow[]> {
  const res = await sql<DurationRow>`
    with v as (
      select v.rep_id, v.auto_closed, extract(epoch from (v.check_out_at - v.check_in_at)) / 60 as m
      from visits v where v.deleted_at is null and v.check_in_at >= ${start(r)} and v.check_in_at < ${end(r)}
        and ${repScope(s, sql`v.rep_id`)}
    )
    select u.id as rep_id, u.full_name as rep_name, count(*)::int as visits,
      avg(m)::float8 as avg_min,
      percentile_cont(0.5) within group (order by m)::float8 as median_min,
      count(*) filter (where m < 5)::int as under_5,
      count(*) filter (where m >= 5 and m < 15)::int as m5_15,
      count(*) filter (where m >= 15 and m < 30)::int as m15_30,
      count(*) filter (where m >= 30 and m < 60)::int as m30_60,
      count(*) filter (where m >= 60)::int as over_60,
      count(*) filter (where auto_closed)::int as auto_closed
    from v join users u on u.id = v.rep_id
    group by u.id
    order by u.full_name
    limit 5000`.execute(db);
  return res.rows;
}

export interface StaleRow { id: string; name: string; territory_name: string; rep_name: string; size_code: string; last_visit_at: Date | null; days_since: number | null }

export async function staleStores(db: Database, days: number, s: Scope, limit: number, after: { v: number; id: string } | null): Promise<(StaleRow & { k: number })[]> {
  // Ordered by days since last visit (never visited first), keyset on (days_key, id).
  const res = await sql<StaleRow & { k: number }>`
    select * from (
      select st.id, st.name, t.name_ar as territory_name, u.full_name as rep_name, st.size_code, lv.last_visit_at,
        floor(extract(epoch from (now() - lv.last_visit_at)) / 86400)::int as days_since,
        coalesce(floor(extract(epoch from (now() - lv.last_visit_at)) / 86400)::int, 1000000) as k
      from stores st join territories t on t.id = st.territory_id join users u on u.id = st.owner_rep_id
      left join lateral (select max(check_in_at) as last_visit_at from visits v where v.store_id = st.id and v.deleted_at is null) lv on true
      where st.deleted_at is null and st.merged_into is null and ${terrScope(s, sql`st.territory_id`)}
        and ${s.repId ? sql`st.owner_rep_id = ${s.repId}` : sql`true`}
        and (lv.last_visit_at is null or lv.last_visit_at < now() - make_interval(days => ${days}))
    ) x
    where ${after ? sql`(x.k, x.id) < (${after.v}, ${after.id}::uuid)` : sql`true`}
    order by x.k desc, x.id desc
    limit ${limit + 1}`.execute(db);
  return res.rows;
}

export interface DashboardKpis { new_stores: number; visits: number; active_reps: number; pending: number; prev_new_stores: number; prev_visits: number; total_reps: number; new_pending: number }

export async function dashboardKpis(db: Database, r: Range, prev: Range, s: Scope): Promise<DashboardKpis> {
  const res = await sql<DashboardKpis>`
    select
      (select count(*)::int from stores st where st.deleted_at is null and st.created_at >= ${start(r)} and st.created_at < ${end(r)} and ${terrScope(s, sql`st.territory_id`)}) as new_stores,
      (select count(*)::int from stores st where st.deleted_at is null and st.created_at >= ${start(prev)} and st.created_at < ${end(prev)} and ${terrScope(s, sql`st.territory_id`)}) as prev_new_stores,
      (select count(*)::int from visits v where v.deleted_at is null and v.check_in_at >= ${start(r)} and v.check_in_at < ${end(r)} and ${repScope(s, sql`v.rep_id`)}) as visits,
      (select count(*)::int from visits v where v.deleted_at is null and v.check_in_at >= ${start(prev)} and v.check_in_at < ${end(prev)} and ${repScope(s, sql`v.rep_id`)}) as prev_visits,
      (select count(distinct v.rep_id)::int from visits v where v.deleted_at is null and v.check_in_at >= ${start(r)} and v.check_in_at < ${end(r)} and ${repScope(s, sql`v.rep_id`)}) as active_reps,
      (select count(*)::int from users u where u.role = 'rep' and u.is_active and ${repScope(s, sql`u.id`)}) as total_reps,
      (select count(*)::int from stores st where st.deleted_at is null and st.merged_into is null and st.status = 'pending' and ${terrScope(s, sql`st.territory_id`)}) as pending,
      (select count(*)::int from stores st where st.deleted_at is null and st.merged_into is null and st.status = 'pending'
         and st.created_at >= ${start(r)} and st.created_at < ${end(r)} and ${terrScope(s, sql`st.territory_id`)}) as new_pending
  `.execute(db);
  const row = res.rows[0];
  if (!row) throw new Error('kpi query returned no row');
  return row;
}
