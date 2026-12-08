import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { teamRepIds } from '../../lib/actor.js';
import { applyOpTx, writeRow } from '../sync/applyOp.js';
import { targetProgress } from './progress.js';

const Date_ = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const Body = z.object({
  metric: z.enum(['new_stores', 'visits']),
  period: z.enum(['daily', 'weekly', 'monthly']),
  target_value: z.number().int().min(1).max(100000),
  starts_on: Date_,
  ends_on: Date_.nullable().optional(),
});
const IdParam = z.object({ id: z.string().uuid() });

export async function targetsRoutes(app: FastifyInstance) {
  const managers = app.auth('supervisor', 'admin');

  /** Current-period progress for every active target in scope (bounded by team size × metrics × periods). */
  app.get('/targets', { preHandler: managers }, async (req) => {
    const q = z.object({ user_id: z.string().uuid().optional() }).parse(req.query);
    const team = await teamRepIds(app.db, req.actor);
    let ids = team;
    if (q.user_id) ids = team === null || team.includes(q.user_id) ? [q.user_id] : [];
    return { items: await targetProgress(app.db, ids), next_cursor: null };
  });

  /** Create the same target for one or many reps. */
  app.post('/targets', { preHandler: managers }, async (req, reply) => {
    const body = Body.extend({ user_ids: z.array(z.string().uuid()).min(1).max(1000) }).parse(req.body);
    const { user_ids, ...fields } = body;
    const ids: string[] = [];
    await app.db.transaction().execute(async (tx) => {
      for (const userId of user_ids) {
        const id = crypto.randomUUID();
        ids.push(id);
        await applyOpTx(tx, {
          op_id: crypto.randomUUID(), table: 'targets', row_id: id, action: 'upsert',
          fields: { ...fields, ends_on: fields.ends_on ?? null, user_id: userId }, client_updated_at: new Date().toISOString(),
        }, req.actor);
      }
    });
    return reply.status(201).send({ ids });
  });

  app.patch('/targets/:id', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'targets', id, Body.partial().parse(req.body));
    return { id };
  });

  app.delete('/targets/:id', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'targets', id, {}, { action: 'delete' });
    return { id };
  });
}
