import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import type { Database } from '../../db/index.js';
import { AppError, forbidden, unauthorized } from '../../lib/errors.js';
import { ACCESS_TTL_SECONDS, REFRESH_TTL_DAYS, hashToken, newRefreshToken, signAccess } from '../../lib/jwt.js';
import { verifyPassword } from '../../lib/password.js';
import type { Role } from '../../lib/actor.js';

const Login = z.object({
  username: z.string().trim().min(1).max(64),
  password: z.string().min(1).max(200),
  device_id: z.string().min(8).max(200),
});
const Refresh = z.object({ refresh_token: z.string().min(20).max(200), device_id: z.string().min(8).max(200) });
const Logout = z.object({ refresh_token: z.string().min(20).max(200) });

export async function userProfile(db: Database, id: string) {
  const u = await db
    .selectFrom('users')
    .select(['id', 'username', 'full_name', 'phone', 'role', 'supervisor_id', 'is_active'])
    .where('id', '=', id)
    .executeTakeFirstOrThrow();
  const terr = await db.selectFrom('user_territories').select('territory_id').where('user_id', '=', id).execute();
  return { ...u, territory_ids: terr.map((t) => t.territory_id) };
}

async function issueTokens(app: FastifyInstance, userId: string, role: Role, deviceId: string) {
  const refresh = newRefreshToken();
  await app.db
    .insertInto('refresh_tokens')
    .values({
      id: crypto.randomUUID(),
      user_id: userId,
      token_hash: hashToken(refresh),
      device_id: deviceId,
      expires_at: new Date(Date.now() + REFRESH_TTL_DAYS * 86400_000),
    })
    .execute();
  const access = await signAccess(app.cfg.JWT_SECRET, { sub: userId, role, dev: deviceId });
  return { access_token: access, refresh_token: refresh, expires_in: ACCESS_TTL_SECONDS };
}

export async function authRoutes(app: FastifyInstance) {
  app.post(
    '/auth/login',
    { config: { rateLimit: { max: app.cfg.LOGIN_RATE_LIMIT, timeWindow: '1 minute' } } },
    async (req) => {
      const body = Login.parse(req.body);
      const user = await app.db
        .selectFrom('users')
        .select(['id', 'password_hash', 'role', 'is_active', 'bound_device_id'])
        .where('username', '=', body.username)
        .executeTakeFirst();
      if (!user || !(await verifyPassword(user.password_hash, body.password))) throw unauthorized('Wrong username or password');
      // Its own code, so the app can say the account is disabled rather than "wrong password".
      if (!user.is_active) throw new AppError(403, 'account_disabled', 'Account disabled');
      if (user.role === 'rep') {
        if (user.bound_device_id && user.bound_device_id !== body.device_id) {
          throw forbidden('This account is bound to another device');
        }
        if (!user.bound_device_id) {
          await app.db.updateTable('users').set({ bound_device_id: body.device_id }).where('id', '=', user.id).execute();
        }
      }
      const tokens = await issueTokens(app, user.id, user.role, body.device_id);
      return { ...tokens, user: await userProfile(app.db, user.id) };
    },
  );

  app.post('/auth/refresh', { config: { rateLimit: { max: app.cfg.LOGIN_RATE_LIMIT * 3, timeWindow: '1 minute' } } }, async (req) => {
    const body = Refresh.parse(req.body);
    const row = await app.db
      .selectFrom('refresh_tokens as t')
      .innerJoin('users as u', 'u.id', 't.user_id')
      .select(['t.id', 't.user_id', 't.device_id', 't.expires_at', 't.revoked_at', 'u.role', 'u.is_active'])
      .where('t.token_hash', '=', hashToken(body.refresh_token))
      .executeTakeFirst();
    if (!row || row.revoked_at || row.expires_at < new Date() || row.device_id !== body.device_id || !row.is_active) {
      throw unauthorized('Session expired');
    }
    await app.db.updateTable('refresh_tokens').set({ revoked_at: new Date() }).where('id', '=', row.id).execute();
    const tokens = await issueTokens(app, row.user_id, row.role, row.device_id);
    return { ...tokens, user: await userProfile(app.db, row.user_id) };
  });

  app.post('/auth/logout', async (req) => {
    const body = Logout.parse(req.body);
    await app.db
      .updateTable('refresh_tokens')
      .set({ revoked_at: new Date() })
      .where('token_hash', '=', hashToken(body.refresh_token))
      .where('revoked_at', 'is', null)
      .execute();
    return { ok: true };
  });

  app.get('/auth/me', { preHandler: app.auth() }, async (req) => userProfile(app.db, req.actor.id));
}
