import type { FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import { z } from 'zod';
import { visibleTerritoryIds } from '../../lib/actor.js';
import { badRequest, forbidden, notFound } from '../../lib/errors.js';
import { LatLng } from '../../lib/geo.js';
import { decodeCursor, encodeCursor, PageQuery } from '../../lib/paging.js';
import { applyOpTx, writeRow, type Op } from '../sync/applyOp.js';
import { loadSettings } from '../settings/routes.js';
import { SortKeys, StoreFilters } from './filters.js';
import { countStores, findDuplicates, listStores, mapPoints } from './queries.js';
import { exportStoresXlsx } from './export.js';

const IdParam = z.object({ id: z.string().uuid() });
const ListQuery = PageQuery.merge(StoreFilters).extend({
  sort: z.enum(SortKeys).default('created_at'),
  dir: z.enum(['asc', 'desc']).default('desc'),
});

const EditBody = z.object({
  name: z.string().trim().min(1).max(160),
  territory_id: z.string().uuid(),
  address: z.string().trim().max(300).nullable(),
  location: LatLng,
  size_code: z.string().min(1).max(40),
  category_code: z.string().min(1).max(40),
  has_warehouse: z.boolean(),
  is_benchmark: z.boolean(),
  business_rating: z.number().int().min(1).max(5).nullable(),
  notes: z.string().trim().max(2000).nullable(),
  owner_rep_id: z.string().uuid(),
}).partial();

const MergeBody = z.object({
  into: z.string().uuid(),
  /** Surviving values chosen per field in the compare view; written onto the target. */
  fields: EditBody.default({}),
});

function op(table: Op['table'], rowId: string, fields: Record<string, unknown>, action: Op['action'] = 'upsert'): Op {
  return { op_id: crypto.randomUUID(), table, row_id: rowId, action, fields, client_updated_at: new Date().toISOString() };
}

export async function storesRoutes(app: FastifyInstance) {
  const managers = app.auth('supervisor', 'admin');

  async function assertCodes(size?: string, category?: string) {
    for (const [kind, code] of [['store_size', size], ['store_category', category]] as const) {
      if (!code) continue;
      const ok = await app.db.selectFrom('lookup_options').select('id').where('kind', '=', kind).where('code', '=', code).executeTakeFirst();
      if (!ok) throw badRequest('invalid_lookup', `Unknown ${kind}: ${code}`);
    }
  }

  async function assertVisible(id: string, visible: string[] | null) {
    const row = await app.db.selectFrom('stores').select(['territory_id']).where('id', '=', id).executeTakeFirst();
    if (!row) throw notFound('Store not found');
    if (visible !== null && !visible.includes(row.territory_id)) throw forbidden();
  }

  app.get('/stores', { preHandler: managers }, async (req) => {
    const q = ListQuery.parse(req.query);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    return listStores(app.db, q, visible, q.sort, q.dir, q.limit, decodeCursor(q.cursor));
  });

  app.get('/stores/count', { preHandler: managers }, async (req) => {
    const f = StoreFilters.parse(req.query);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    const [total, pending] = await Promise.all([
      countStores(app.db, f, visible),
      countStores(app.db, { ...f, status: 'pending' }, visible),
    ]);
    return { total, pending };
  });

  app.get('/stores/map', { preHandler: managers }, async (req) => {
    const q = StoreFilters.extend({
      bbox: z.string().regex(/^-?[\d.]+,-?[\d.]+,-?[\d.]+,-?[\d.]+$/),
      zoom: z.coerce.number().min(1).max(22),
    }).parse(req.query);
    const bbox = q.bbox.split(',').map(Number) as [number, number, number, number];
    const visible = await visibleTerritoryIds(app.db, req.actor);
    return { items: await mapPoints(app.db, q, visible, bbox, q.zoom) };
  });

  app.get('/stores/export.xlsx', { preHandler: managers }, async (req, reply) => {
    const q = StoreFilters.extend({ lang: z.enum(['ar', 'en']).default('ar') }).parse(req.query);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    reply.header('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    reply.header('Content-Disposition', 'attachment; filename="stores.xlsx"');
    return reply.send(await exportStoresXlsx(app.db, q, visible, q.lang));
  });

  app.get('/stores/duplicates', { preHandler: managers }, async (req) => {
    const q = PageQuery.parse(req.query);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    const s = await loadSettings(app.db);
    let after: { a: string; b: string } | null = null;
    if (q.cursor) {
      const c = decodeCursor(q.cursor);
      if (c && typeof c.v === 'string') after = { a: c.v, b: c.id };
    }
    const rows = await findDuplicates(app.db, visible, s['duplicate_radius_m'] ?? 30, s['duplicate_name_similarity'] ?? 0.6, q.limit, after);
    const items = rows.slice(0, q.limit);
    const last = items[items.length - 1];
    return { items, next_cursor: rows.length > q.limit && last ? encodeCursor({ v: last.a_id, id: last.b_id }) : null };
  });

  app.get('/stores/:id', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    await assertVisible(id, visible);
    const store = await sql<Record<string, unknown>>`
      select s.*, ST_Y(s.location::geometry) as lat, ST_X(s.location::geometry) as lng,
        t.name_ar as territory_name_ar, t.name_en as territory_name_en, u.full_name as rep_name,
        rv.full_name as reviewed_by_name
      from stores s join territories t on t.id = s.territory_id join users u on u.id = s.owner_rep_id
      left join users rv on rv.id = s.reviewed_by
      where s.id = ${id}`.execute(app.db);
    const row = store.rows[0];
    if (!row) throw notFound();
    delete row['location'];
    delete row['field_ts'];
    const [contacts, photos, visits, audit] = await Promise.all([
      app.db.selectFrom('store_contacts').select(['id', 'full_name', 'phone', 'role_code', 'is_primary'])
        .where('store_id', '=', id).where('deleted_at', 'is', null).orderBy('is_primary', 'desc').orderBy('created_at').limit(50).execute(),
      app.db.selectFrom('photos').select(['id', 'kind', 'storage_key', 'taken_at', 'width', 'height'])
        .where('store_id', '=', id).where('deleted_at', 'is', null).orderBy('taken_at', 'desc').limit(30).execute(),
      sql<Record<string, unknown>>`
        select v.id, v.check_in_at, v.check_out_at, v.cooperation_level, v.summary, v.auto_closed, v.check_in_distance_m,
          u.full_name as rep_name,
          extract(epoch from (v.check_out_at - v.check_in_at))::int as duration_s
        from visits v join users u on u.id = v.rep_id
        where v.store_id = ${id} and v.deleted_at is null
        order by v.check_in_at desc limit 30`.execute(app.db),
      sql<Record<string, unknown>>`
        select a.id, a.action, a.changed, a.at, u.full_name as actor_name
        from audit_log a left join users u on u.id = a.actor_id
        where a.table_name = 'stores' and a.row_id = ${id}
        order by a.at desc limit 50`.execute(app.db),
    ]);
    return {
      ...row,
      contacts,
      photos: photos.map((p) => ({ ...p, uploaded: p.storage_key !== null, storage_key: undefined })),
      visits: visits.rows,
      audit: audit.rows,
    };
  });

  app.patch('/stores/:id', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const body = EditBody.parse(req.body);
    await assertCodes(body.size_code, body.category_code);
    await writeRow(app.db, req.actor, 'stores', id, body);
    return { id };
  });

  app.post('/stores/:id/approve', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'stores', id,
      { status: 'approved', reviewed_by: req.actor.id, reviewed_at: new Date().toISOString(), review_note: null },
      { auditAction: 'approve' });
    return { id, status: 'approved' };
  });

  app.post('/stores/:id/reject', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const { note } = z.object({ note: z.string().trim().min(1).max(500) }).parse(req.body);
    await writeRow(app.db, req.actor, 'stores', id,
      { status: 'rejected', reviewed_by: req.actor.id, reviewed_at: new Date().toISOString(), review_note: note },
      { auditAction: 'reject' });
    return { id, status: 'rejected' };
  });

  app.post('/stores/bulk-approve', { preHandler: managers }, async (req) => {
    const { ids } = z.object({ ids: z.array(z.string().uuid()).min(1).max(500) }).parse(req.body);
    const at = new Date().toISOString();
    await app.db.transaction().execute(async (tx) => {
      for (const id of ids) {
        await applyOpTx(tx, op('stores', id, { status: 'approved', reviewed_by: req.actor.id, reviewed_at: at, review_note: null }), req.actor, { auditAction: 'approve' });
      }
    });
    return { approved: ids.length };
  });

  app.post('/stores/:id/merge', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const body = MergeBody.parse(req.body);
    if (body.into === id) throw badRequest('same_store', 'Cannot merge a store into itself');
    await assertCodes(body.fields.size_code, body.fields.category_code);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    await assertVisible(id, visible);
    await assertVisible(body.into, visible);
    await app.db.transaction().execute(async (tx) => {
      if (Object.keys(body.fields).length > 0) {
        await applyOpTx(tx, op('stores', body.into, body.fields), req.actor, { auditAction: 'merge' });
      }
      const children = [
        ['store_contacts', await tx.selectFrom('store_contacts').select('id').where('store_id', '=', id).where('deleted_at', 'is', null).execute()],
        ['visits', await tx.selectFrom('visits').select('id').where('store_id', '=', id).execute()],
        ['photos', await tx.selectFrom('photos').select('id').where('store_id', '=', id).execute()],
        ['tasks', await tx.selectFrom('tasks').select('id').where('store_id', '=', id).execute()],
      ] as const;
      for (const [table, rows] of children) {
        for (const r of rows) {
          await applyOpTx(tx, op(table, r.id, { store_id: body.into }), req.actor, { auditAction: 'merge' });
        }
      }
      await applyOpTx(tx, op('stores', id, { merged_into: body.into }), req.actor, { auditAction: 'merge' });
      await applyOpTx(tx, op('stores', id, {}, 'delete'), req.actor, { auditAction: 'merge' });
    });
    return { id, merged_into: body.into };
  });
}
