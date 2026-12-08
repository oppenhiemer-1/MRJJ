import type { FastifyInstance } from 'fastify';
import { sql, type RawBuilder } from 'kysely';
import { z } from 'zod';
import { teamRepIds } from '../../lib/actor.js';
import { decodeCursor, encodeCursor, PageQuery } from '../../lib/paging.js';
import { applyOpTx, writeRow } from '../sync/applyOp.js';

const Date_ = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const Body = z.object({
  type: z.enum(['visit_store', 'cover_territory', 'update_store']),
  title: z.string().trim().min(1).max(160),
  description: z.string().trim().max(2000).nullable().optional(),
  store_id: z.string().uuid().nullable().optional(),
  territory_id: z.string().uuid().nullable().optional(),
  priority: z.enum(['low', 'normal', 'high']).default('normal'),
  due_date: Date_.nullable().optional(),
});
const IdParam = z.object({ id: z.string().uuid() });

const ListQuery = PageQuery.extend({
  assigned_to: z.string().uuid().optional(),
  status: z.enum(['open', 'done', 'cancelled']).optional(),
  priority: z.enum(['low', 'normal', 'high']).optional(),
  territory_id: z.string().uuid().optional(),
  overdue: z.enum(['true']).optional(),
  due_from: Date_.optional(),
  due_to: Date_.optional(),
  q: z.string().trim().max(100).optional(),
});

export interface TaskRow {
  id: string; type: string; title: string; description: string | null; assigned_to: string; assignee_name: string;
  assigned_by: string; store_id: string | null; store_name: string | null; territory_id: string | null; territory_name: string | null;
  priority: string; due_date: string | null; status: string; completed_at: Date | null; created_at: Date; overdue: boolean;
}

export async function tasksRoutes(app: FastifyInstance) {
  const managers = app.auth('supervisor', 'admin');

  app.get('/tasks', { preHandler: managers }, async (req) => {
    const q = ListQuery.parse(req.query);
    const cursor = decodeCursor(q.cursor);
    const team = await teamRepIds(app.db, req.actor);
    const today = sql`(now() at time zone 'Asia/Baghdad')::date`;
    const c: RawBuilder<unknown>[] = [sql`k.deleted_at is null`];
    if (team !== null) c.push(sql`k.assigned_to = any(${team}::uuid[])`);
    if (q.assigned_to) c.push(sql`k.assigned_to = ${q.assigned_to}`);
    if (q.status) c.push(sql`k.status = ${q.status}`);
    if (q.priority) c.push(sql`k.priority = ${q.priority}`);
    if (q.overdue) c.push(sql`k.status = 'open' and k.due_date < ${today}`);
    if (q.due_from) c.push(sql`k.due_date >= ${q.due_from}::date`);
    if (q.due_to) c.push(sql`k.due_date <= ${q.due_to}::date`);
    if (q.territory_id) c.push(sql`(k.territory_id = ${q.territory_id} or s.territory_id = ${q.territory_id})`);
    if (q.q) c.push(sql`k.title ilike ${'%' + q.q + '%'}`);
    if (cursor) c.push(sql`(k.created_at, k.id) < (${cursor.v}::timestamptz, ${cursor.id}::uuid)`);
    const res = await sql<TaskRow>`
      select k.id, k.type, k.title, k.description, k.assigned_to, u.full_name as assignee_name, k.assigned_by,
        k.store_id, s.name as store_name, coalesce(k.territory_id, s.territory_id) as territory_id,
        t.name_ar as territory_name, k.priority, k.due_date, k.status, k.completed_at, k.created_at,
        (k.status = 'open' and k.due_date < ${today}) as overdue
      from tasks k join users u on u.id = k.assigned_to
      left join stores s on s.id = k.store_id
      left join territories t on t.id = coalesce(k.territory_id, s.territory_id)
      where ${sql.join(c, sql` and `)}
      order by k.created_at desc, k.id desc
      limit ${q.limit + 1}`.execute(app.db);
    const items = res.rows.slice(0, q.limit);
    const last = items[items.length - 1];
    return { items, next_cursor: res.rows.length > q.limit && last ? encodeCursor({ v: last.created_at.toISOString(), id: last.id }) : null };
  });

  app.get('/tasks/summary', { preHandler: managers }, async (req) => {
    const team = await teamRepIds(app.db, req.actor);
    const scope = team === null ? sql`true` : sql`assigned_to = any(${team}::uuid[])`;
    const r = await sql<{ open: number; overdue: number; done_week: number }>`
      select count(*) filter (where status = 'open')::int as open,
        count(*) filter (where status = 'open' and due_date < (now() at time zone 'Asia/Baghdad')::date)::int as overdue,
        count(*) filter (where status = 'done' and completed_at >= now() - interval '7 days')::int as done_week
      from tasks where deleted_at is null and ${scope}`.execute(app.db);
    return r.rows[0];
  });

  /** Create one task per assignee (one rep or many). */
  app.post('/tasks', { preHandler: managers }, async (req, reply) => {
    const body = Body.extend({ assigned_to: z.array(z.string().uuid()).min(1).max(1000) }).parse(req.body);
    const { assigned_to, ...fields } = body;
    const ids: string[] = [];
    await app.db.transaction().execute(async (tx) => {
      for (const rep of assigned_to) {
        const id = crypto.randomUUID();
        ids.push(id);
        await applyOpTx(tx, {
          op_id: crypto.randomUUID(), table: 'tasks', row_id: id, action: 'upsert',
          fields: {
            ...fields, description: fields.description ?? null, store_id: fields.store_id ?? null,
            territory_id: fields.territory_id ?? null, due_date: fields.due_date ?? null,
            assigned_to: rep, assigned_by: req.actor.id, status: 'open',
          },
          client_updated_at: new Date().toISOString(),
        }, req.actor);
      }
    });
    return reply.status(201).send({ ids });
  });

  app.patch('/tasks/:id', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const body = Body.partial()
      .extend({ assigned_to: z.string().uuid().optional(), status: z.enum(['open', 'done', 'cancelled']).optional() })
      .parse(req.body);
    const fields: Record<string, unknown> = { ...body };
    if (body.status === 'done') fields['completed_at'] = new Date().toISOString();
    if (body.status === 'open') fields['completed_at'] = null;
    await writeRow(app.db, req.actor, 'tasks', id, fields);
    return { id };
  });

  app.delete('/tasks/:id', { preHandler: managers }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'tasks', id, {}, { action: 'delete' });
    return { id };
  });
}
