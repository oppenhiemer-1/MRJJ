import type { FastifyInstance } from 'fastify';
import { sql } from 'kysely';
import { z } from 'zod';
import { teamRepIds } from '../../lib/actor.js';
import { forbidden, notFound } from '../../lib/errors.js';
import { decodeCursor, pageOf, PageQuery } from '../../lib/paging.js';
import { hashPassword } from '../../lib/password.js';
import { writeRow } from '../sync/applyOp.js';
import { userProfile } from '../auth/routes.js';

const ListQuery = PageQuery.extend({
  role: z.enum(['rep', 'supervisor', 'admin']).optional(),
  q: z.string().trim().max(100).optional(),
  active: z.enum(['true', 'false']).optional(),
  supervisor_id: z.string().uuid().optional(),
});

const UserBody = z.object({
  username: z.string().trim().min(3).max(64),
  password: z.string().min(8).max(200).optional(),
  full_name: z.string().trim().min(1).max(120),
  phone: z.string().trim().max(20).nullable().optional(),
  role: z.enum(['rep', 'supervisor', 'admin']),
  supervisor_id: z.string().uuid().nullable().optional(),
  is_active: z.boolean().optional(),
  territory_ids: z.array(z.string().uuid()).max(1000).optional(),
});

const IdParam = z.object({ id: z.string().uuid() });

export async function usersRoutes(app: FastifyInstance) {
  app.get('/users', { preHandler: app.auth('supervisor', 'admin') }, async (req) => {
    const q = ListQuery.parse(req.query);
    const cursor = decodeCursor(q.cursor);
    const team = await teamRepIds(app.db, req.actor);
    const today = sql<Date>`date_trunc('day', now())`;
    let query = app.db
      .selectFrom('users as u')
      .leftJoin('rep_last_location as l', 'l.rep_id', 'u.id')
      .select([
        'u.id', 'u.username', 'u.full_name', 'u.phone', 'u.role', 'u.supervisor_id', 'u.is_active', 'u.bound_device_id',
        'l.recorded_at as last_seen_at',
        sql<number>`(select count(*)::int from stores s where s.owner_rep_id = u.id and s.created_at >= ${today} and s.deleted_at is null)`.as('stores_today'),
        sql<number>`(select count(*)::int from visits v where v.rep_id = u.id and v.check_in_at >= ${today} and v.deleted_at is null)`.as('visits_today'),
        sql<boolean>`exists(select 1 from shifts sh where sh.rep_id = u.id and sh.ended_at is null)`.as('on_shift'),
        sql<string[]>`coalesce((select array_agg(ut.territory_id) from user_territories ut where ut.user_id = u.id), '{}')`.as('territory_ids'),
      ])
      .orderBy('u.full_name')
      .orderBy('u.id')
      .limit(q.limit + 1);
    if (team !== null) query = query.where('u.id', 'in', team);
    if (q.role) query = query.where('u.role', '=', q.role);
    if (q.active) query = query.where('u.is_active', '=', q.active === 'true');
    if (q.supervisor_id) query = query.where('u.supervisor_id', '=', q.supervisor_id);
    if (q.q) query = query.where((eb) => eb.or([eb('u.full_name', 'ilike', `%${q.q}%`), eb('u.username', 'ilike', `%${q.q}%`)]));
    if (cursor) {
      const v = String(cursor.v);
      query = query.where((eb) => eb.or([eb('u.full_name', '>', v), eb.and([eb('u.full_name', '=', v), eb('u.id', '>', cursor.id)])]));
    }
    return pageOf(await query.execute(), q.limit, (r) => r.full_name);
  });

  app.get('/users/:id', { preHandler: app.auth('supervisor', 'admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const team = await teamRepIds(app.db, req.actor);
    if (team !== null && !team.includes(id)) throw forbidden();
    const exists = await app.db.selectFrom('users').select('id').where('id', '=', id).executeTakeFirst();
    if (!exists) throw notFound();
    return userProfile(app.db, id);
  });

  app.post('/users', { preHandler: app.auth('admin') }, async (req, reply) => {
    const body = UserBody.extend({ password: z.string().min(8).max(200) }).parse(req.body);
    const id = crypto.randomUUID();
    const { password, ...rest } = body;
    await writeRow(app.db, req.actor, 'users', id, { ...rest, password_hash: await hashPassword(password) });
    return reply.status(201).send(await userProfile(app.db, id));
  });

  app.patch('/users/:id', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    const body = UserBody.partial().parse(req.body);
    const { password, ...rest } = body;
    const fields: Record<string, unknown> = { ...rest };
    if (password) fields['password_hash'] = await hashPassword(password);
    await writeRow(app.db, req.actor, 'users', id, fields);
    return userProfile(app.db, id);
  });

  app.post('/users/:id/unbind-device', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'users', id, { bound_device_id: null });
    return userProfile(app.db, id);
  });

  app.post('/users/:id/deactivate', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'users', id, { is_active: false });
    await app.db.updateTable('refresh_tokens').set({ revoked_at: new Date() }).where('user_id', '=', id).where('revoked_at', 'is', null).execute();
    return userProfile(app.db, id);
  });

  app.post('/users/:id/activate', { preHandler: app.auth('admin') }, async (req) => {
    const { id } = IdParam.parse(req.params);
    await writeRow(app.db, req.actor, 'users', id, { is_active: true });
    return userProfile(app.db, id);
  });
}
