import { sql, type RawBuilder, type SqlBool } from 'kysely';
import { z } from 'zod';
import { normalizePhone } from '../../lib/phone.js';

export const StoreFilters = z.object({
  q: z.string().trim().max(100).optional(),
  status: z.enum(['pending', 'approved', 'rejected']).optional(),
  size_code: z.string().max(40).optional(),
  category_code: z.string().max(40).optional(),
  territory_id: z.string().uuid().optional(),
  owner_rep_id: z.string().uuid().optional(),
  is_benchmark: z.enum(['true', 'false']).optional(),
  has_warehouse: z.enum(['true', 'false']).optional(),
  created_from: z.string().datetime({ offset: true }).optional(),
  created_to: z.string().datetime({ offset: true }).optional(),
  /** Not visited for at least N days (includes never visited). */
  stale_days: z.coerce.number().int().min(1).max(3650).optional(),
});
export type StoreFilters = z.infer<typeof StoreFilters>;

const NONE = '00000000-0000-0000-0000-000000000000';

/** Filter + visibility condition for a query whose stores table is aliased `s`. */
export function storeWhere(f: StoreFilters, visibleTerritories: string[] | null): RawBuilder<SqlBool> {
  const c: RawBuilder<unknown>[] = [sql`s.deleted_at is null`, sql`s.merged_into is null`];
  if (visibleTerritories !== null) {
    const ids = visibleTerritories.length ? visibleTerritories : [NONE];
    c.push(sql`s.territory_id = any(${ids}::uuid[])`);
  }
  if (f.status) c.push(sql`s.status = ${f.status}`);
  if (f.size_code) c.push(sql`s.size_code = ${f.size_code}`);
  if (f.category_code) c.push(sql`s.category_code = ${f.category_code}`);
  if (f.territory_id) c.push(sql`s.territory_id = ${f.territory_id}`);
  if (f.owner_rep_id) c.push(sql`s.owner_rep_id = ${f.owner_rep_id}`);
  if (f.is_benchmark) c.push(sql`s.is_benchmark = ${f.is_benchmark === 'true'}`);
  if (f.has_warehouse) c.push(sql`s.has_warehouse = ${f.has_warehouse === 'true'}`);
  if (f.created_from) c.push(sql`s.created_at >= ${f.created_from}`);
  if (f.created_to) c.push(sql`s.created_at < ${f.created_to}`);
  if (f.stale_days) {
    c.push(sql`not exists (select 1 from visits v where v.store_id = s.id and v.deleted_at is null
      and v.check_in_at >= now() - make_interval(days => ${f.stale_days}))`);
  }
  if (f.q) {
    const text = f.q;
    const phone = normalizePhone(text);
    const digits = text.replace(/\D/g, '');
    const alts: RawBuilder<unknown>[] = [sql`s.name ilike ${'%' + text + '%'}`];
    if (phone) {
      alts.push(sql`exists (select 1 from store_contacts c where c.store_id = s.id and c.deleted_at is null and c.phone = ${phone})`);
    } else if (digits.length >= 4 && /^[+\d\s-]+$/.test(text)) {
      alts.push(sql`exists (select 1 from store_contacts c where c.store_id = s.id and c.deleted_at is null and c.phone like ${'%' + digits.slice(-9) + '%'})`);
    }
    c.push(sql`(${sql.join(alts, sql` or `)})`);
  }
  return sql<SqlBool>`(${sql.join(c, sql` and `)})`;
}

export const SORTS = {
  name: sql.raw('s.name'),
  created_at: sql.raw('s.created_at'),
  updated_at: sql.raw('s.updated_at'),
  status: sql.raw('s.status'),
  size_code: sql.raw('s.size_code'),
  category_code: sql.raw('s.category_code'),
  business_rating: sql.raw('coalesce(s.business_rating, 0)'),
  territory: sql.raw('t.name_ar'),
  rep: sql.raw('u.full_name'),
} as const;
export type SortKey = keyof typeof SORTS;
export const SortKeys = Object.keys(SORTS) as [SortKey, ...SortKey[]];
