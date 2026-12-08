import type { FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import { z } from 'zod';
import { visibleTerritoryIds } from '../../lib/actor.js';
import { decodeCursor, pageOf, PageQuery } from '../../lib/paging.js';
import { writeRow } from '../sync/applyOp.js';

const Body = z.object({
  name_ar: z.string().trim().min(1).max(120),
  name_en: z.string().trim().max(120).nullable().optional(),
  governorate: z.string().trim().min(1).max(60),
});
const IdParam = z.object({ id: z.string().uuid() });

export async function territoriesRoutes(app: FastifyInstance) {
  app.get('/territories', { preHandler: app.auth() }, async (req) => {
    const q = PageQuery.extend({ q: z.string().trim().max(100).optional() }).parse(req.query);
    const cursor = decodeCursor(q.cursor);
    const visible = await visibleTerritoryIds(app.db, req.actor);
    let query = app.db
      .selectFrom('territories as t')
      .select([
        't.id', 't.name_ar', 't.name_en', 't.governorate', 't.updated_at',
        sql<number>`(select count(*)::int from stores s where s.territory_id = t.id and s.deleted_at is null and s.merged_into is null)`.as('store_count'),
        sql<number>`(select count(*)::int from user_territories ut where ut.territory_id = t.id)`.as('rep_count'),
      ])
      .where('t.deleted_at', 'is', null)
      .orderBy('t.name_ar')
      .orderBy('t.id')
      .limit(q.limit + 1);
    if (visible !== null) query = query.where('t.id', 'in', visible.length ? visible : ['00000000-0000-0000-0000-000000000000']);
    if (q.q) query = query.where((eb) => eb.or([eb('t.name_ar', 'ilike', `%${q.q}%`), eb('t.name_en', 'ilike', `%${q.q}%`), eb('t.governorate', 'ilike', `%${q.q}%`)]));
    if (cursor) {
      const v = String(cursor.v);
      query = query.where((eb) => eb.or([eb('t.name_ar', '>', v), eb.and([eb('t.name_ar', '=', v), eb('t.id', '>', cursor.id)])]));
    }
    return pageOf(await query.execute(), q.limit, (r) => r.name_ar);
  });

  app.post('/territories', { preHandler: app.auth('admin') }, async (req, reply) => {
    const body = Body.parse(req.body);
    const id = crypto.randomUUID();
    await writeRow(app.db, req.actor, 'territories', id, body);
    return reply.status(201).send({ id });
  });

  app.patch('/territories/:id', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'territories', id, Body.partial().parse(req.body));
    return { id };
  });

  app.delete('/territories/:id', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'territories', id, {}, { action: 'delete' });
    return { id };
  });
}
