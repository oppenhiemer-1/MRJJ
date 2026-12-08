import { sql, type RawBuilder } from 'kysely';
import type { Database } from '../../db/index.js';
import { encodeCursor, type Cursor } from '../../lib/paging.js';
import { SORTS, storeWhere, type SortKey, type StoreFilters } from './filters.js';

export interface StoreListRow {
  id: string;
  name: string;
  status: 'pending' | 'approved' | 'rejected';
  size_code: string;
  category_code: string;
  is_benchmark: boolean;
  has_warehouse: boolean;
  business_rating: number | null;
  address: string | null;
  created_at: Date;
  territory_id: string;
  territory_name_ar: string;
  territory_name_en: string | null;
  owner_rep_id: string;
  rep_name: string;
  lat: number;
  lng: number;
  last_visit_at: Date | null;
  phone: string | null;
  sort_v: string | number | Date | null;
}

const CURSOR_CAST: Record<SortKey, string> = {
  name: 'text', created_at: 'timestamptz', updated_at: 'timestamptz', status: 'text', size_code: 'text',
  category_code: 'text', business_rating: 'int', territory: 'text', rep: 'text',
};

export const STORE_COLUMNS = sql`
  s.id, s.name, s.status, s.size_code, s.category_code, s.is_benchmark, s.has_warehouse, s.business_rating,
  s.address, s.created_at, s.territory_id, t.name_ar as territory_name_ar, t.name_en as territory_name_en,
  s.owner_rep_id, u.full_name as rep_name,
  ST_Y(s.location::geometry) as lat, ST_X(s.location::geometry) as lng,
  (select max(v.check_in_at) from visits v where v.store_id = s.id and v.deleted_at is null) as last_visit_at,
  (select c.phone from store_contacts c where c.store_id = s.id and c.deleted_at is null
     order by c.is_primary desc, c.created_at limit 1) as phone`;

export const STORE_FROM = sql`stores s join territories t on t.id = s.territory_id join users u on u.id = s.owner_rep_id`;

export async function listStores(
  db: Database,
  f: StoreFilters,
  visible: string[] | null,
  sort: SortKey,
  dir: 'asc' | 'desc',
  limit: number,
  cursor: Cursor | null,
): Promise<{ items: StoreListRow[]; next_cursor: string | null }> {
  const expr = SORTS[sort];
  const conds: RawBuilder<unknown>[] = [storeWhere(f, visible)];
  if (cursor) {
    const cast = sql.raw(CURSOR_CAST[sort]);
    const op = sql.raw(dir === 'asc' ? '>' : '<');
    conds.push(sql`(${expr}, s.id) ${op} (${cursor.v}::${cast}, ${cursor.id}::uuid)`);
  }
  const d = sql.raw(dir);
  const res = await sql<StoreListRow>`
    select ${STORE_COLUMNS}, ${expr} as sort_v
    from ${STORE_FROM}
    where ${sql.join(conds, sql` and `)}
    order by ${expr} ${d}, s.id ${d}
    limit ${limit + 1}`.execute(db);
  const rows = res.rows;
  const items = rows.slice(0, limit);
  const last = items[items.length - 1];
  const v = last?.sort_v;
  const next_cursor =
    rows.length > limit && last
      ? encodeCursor({ v: v instanceof Date ? v.toISOString() : (v ?? null), id: last.id })
      : null;
  return { items, next_cursor };
}

export async function countStores(db: Database, f: StoreFilters, visible: string[] | null): Promise<number> {
  const res = await sql<{ n: number }>`select count(*)::int as n from stores s where ${storeWhere(f, visible)}`.execute(db);
  return res.rows[0]?.n ?? 0;
}

export interface DuplicatePair {
  a_id: string;
  b_id: string;
  reason: 'phone' | 'proximity';
  a_name: string;
  b_name: string;
  distance_m: number;
  similarity: number;
}

/**
 * Suspected duplicate pairs (plan 12): same normalized phone, or within radius with
 * name similarity above threshold. Keyset-paged on (a_id, b_id).
 */
export async function findDuplicates(
  db: Database,
  visible: string[] | null,
  radiusM: number,
  minSimilarity: number,
  limit: number,
  after: { a: string; b: string } | null,
): Promise<DuplicatePair[]> {
  const ids = visible === null ? null : visible.length ? visible : ['00000000-0000-0000-0000-000000000000'];
  // Joins stores directly (not through a CTE) so the proximity self-join can use the GiST index on location.
  const live = (alias: 'a' | 'b') =>
    ids === null
      ? sql`${sql.ref(`${alias}.deleted_at`)} is null and ${sql.ref(`${alias}.merged_into`)} is null`
      : sql`${sql.ref(`${alias}.deleted_at`)} is null and ${sql.ref(`${alias}.merged_into`)} is null and ${sql.ref(`${alias}.territory_id`)} = any(${ids}::uuid[])`;
  const afterCond = after ? sql`(p.a_id, p.b_id) > (${after.a}::uuid, ${after.b}::uuid)` : sql`true`;
  const res = await sql<DuplicatePair>`
    with by_phone as (
      select distinct least(ca.store_id, cb.store_id) as a_id, greatest(ca.store_id, cb.store_id) as b_id, 'phone'::text as reason
      from store_contacts ca
      join store_contacts cb on cb.phone = ca.phone and cb.store_id <> ca.store_id and cb.deleted_at is null
      join stores a on a.id = ca.store_id
      join stores b on b.id = cb.store_id
      where ca.deleted_at is null and ${live('a')} and ${live('b')}
    ),
    by_place as (
      select a.id as a_id, b.id as b_id, 'proximity'::text as reason
      from stores a
      join stores b on b.id > a.id and ST_DWithin(a.location, b.location, ${radiusM})
      where ${live('a')} and ${live('b')} and similarity(a.name, b.name) > ${minSimilarity}
    ),
    pairs as (
      select a_id, b_id, min(reason) as reason from (select * from by_phone union all select * from by_place) x group by a_id, b_id
    )
    select p.a_id, p.b_id, p.reason, sa.name as a_name, sb.name as b_name,
      ST_Distance(sa.location, sb.location)::float8 as distance_m,
      similarity(sa.name, sb.name)::float8 as similarity
    from pairs p join stores sa on sa.id = p.a_id join stores sb on sb.id = p.b_id
    where ${afterCond}
    order by p.a_id, p.b_id
    limit ${limit + 1}`.execute(db);
  return res.rows;
}

export interface MapPoint {
  kind: 'store' | 'cluster';
  id: string | null;
  lat: number;
  lng: number;
  count: number;
  size_code: string | null;
  is_benchmark: boolean | null;
  status: string | null;
  name: string | null;
}

/** Stores inside a viewport. Below the cluster zoom the server returns grid clusters. */
export async function mapPoints(
  db: Database,
  f: StoreFilters,
  visible: string[] | null,
  bbox: [number, number, number, number],
  zoom: number,
): Promise<MapPoint[]> {
  const [w, s, e, n] = bbox;
  const inBox = sql`s.location && ST_MakeEnvelope(${w}, ${s}, ${e}, ${n}, 4326)::geography`;
  const where = sql`${storeWhere(f, visible)} and ${inBox}`;
  if (zoom >= 14) {
    const res = await sql<MapPoint>`
      select 'store' as kind, s.id, ST_Y(s.location::geometry) as lat, ST_X(s.location::geometry) as lng, 1 as count,
        s.size_code, s.is_benchmark, s.status, s.name
      from stores s where ${where} order by s.id limit 3000`.execute(db);
    return res.rows;
  }
  const cell = 360 / 2 ** zoom / 4; // ~64px cells at 256px tiles
  const res = await sql<MapPoint>`
    select case when count(*) = 1 then 'store' else 'cluster' end as kind,
      case when count(*) = 1 then (array_agg(s.id))[1] end as id,
      avg(ST_Y(s.location::geometry)) as lat, avg(ST_X(s.location::geometry)) as lng, count(*)::int as count,
      case when count(*) = 1 then (array_agg(s.size_code))[1] end as size_code,
      case when count(*) = 1 then (array_agg(s.is_benchmark))[1] end as is_benchmark,
      case when count(*) = 1 then (array_agg(s.status))[1] end as status,
      case when count(*) = 1 then (array_agg(s.name))[1] end as name
    from stores s where ${where}
    group by ST_SnapToGrid(s.location::geometry, ${cell})
    limit 3000`.execute(db);
  return res.rows;
}
