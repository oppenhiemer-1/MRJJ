import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { writeRow } from '../sync/applyOp.js';

const Kind = z.enum(['store_size', 'store_category', 'contact_role']);
const Body = z.object({
  kind: Kind,
  code: z.string().trim().min(1).max(40),
  label_ar: z.string().trim().min(1).max(80),
  label_en: z.string().trim().min(1).max(80),
  hint_ar: z.string().trim().max(200).nullable().optional(),
  hint_en: z.string().trim().max(200).nullable().optional(),
  sort_order: z.number().int().min(0).max(10000).optional(),
  is_active: z.boolean().optional(),
});
const IdParam = z.object({ id: z.string().uuid() });

export async function lookupsRoutes(app: FastifyInstance) {
  // Lookups are a small fixed vocabulary (3 kinds); bounded by the kind filter and a hard cap.
  app.get('/lookups', { preHandler: app.auth() }, async (req) => {
    const q = z.object({ kind: Kind.optional() }).parse(req.query);
    let query = app.db
      .selectFrom('lookup_options')
      .select(['id', 'kind', 'code', 'label_ar', 'label_en', 'hint_ar', 'hint_en', 'sort_order', 'is_active'])
      .orderBy('kind')
      .orderBy('sort_order')
      .orderBy('id')
      .limit(500);
    if (q.kind) query = query.where('kind', '=', q.kind);
    return { items: await query.execute(), next_cursor: null };
  });

  app.post('/lookups', { preHandler: app.auth('admin') }, async (req, reply) => {
    const body = Body.parse(req.body);
    const id = crypto.randomUUID();
    await writeRow(app.db, req.actor, 'lookup_options', id, body);
    return reply.status(201).send({ id });
  });

  app.patch('/lookups/:id', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    // code and kind are stable keys referenced by stores; never changed after creation.
    await writeRow(app.db, req.actor, 'lookup_options', id, Body.omit({ kind: true, code: true }).partial().parse(req.body));
    return { id };
  });
}
