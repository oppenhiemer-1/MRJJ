import Fastify, { type FastifyInstance, type FastifyReply, type FastifyRequest } from 'fastify';
import cors from '@fastify/cors';
import multipart from '@fastify/multipart';
import rateLimit from '@fastify/rate-limit';
import { z } from 'zod';
import type { Config } from './config.js';
import type { Database } from './db/index.js';
import type { Actor, Role } from './lib/actor.js';
import { AppError, forbidden, unauthorized } from './lib/errors.js';
import { verifyAccess } from './lib/jwt.js';
import type { Storage } from './lib/storage.js';
import { authRoutes } from './modules/auth/routes.js';
import { usersRoutes } from './modules/users/routes.js';
import { territoriesRoutes } from './modules/territories/routes.js';
import { lookupsRoutes } from './modules/lookups/routes.js';
import { storesRoutes } from './modules/stores/routes.js';
import { photosRoutes } from './modules/photos/routes.js';
import { locationsRoutes } from './modules/locations/routes.js';
import { tasksRoutes } from './modules/tasks/routes.js';
import { targetsRoutes } from './modules/targets/routes.js';
import { reportsRoutes } from './modules/reports/routes.js';
import { appVersionRoutes } from './modules/app_version/routes.js';
import { settingsRoutes } from './modules/settings/routes.js';
import { syncRoutes } from './modules/sync/routes.js';
import { trackingRoutes } from './modules/tracking/routes.js';
import { privacyRoutes } from './modules/privacy/routes.js';

declare module 'fastify' {
  interface FastifyInstance {
    db: Database;
    cfg: Config;
    storage: Storage;
    auth: (...roles: Role[]) => (req: FastifyRequest) => Promise<void>;
  }
  interface FastifyRequest {
    actor: Actor;
  }
}

export interface AppDeps {
  db: Database;
  cfg: Config;
  storage: Storage;
  logger?: boolean;
}

export async function buildApp(deps: AppDeps): Promise<FastifyInstance> {
  // A reverse proxy or tunnel (cloudflared on this machine, or Caddy on the Docker network) forwards the
  // client's address in X-Forwarded-For; login rate limits key on it. Only loopback and private addresses
  // are trusted: in Docker, Caddy reaches the API from a private address and the API port is bound to
  // 127.0.0.1, so remote clients cannot spoof it.
  const app = Fastify({ logger: deps.logger ?? false, bodyLimit: 5 * 1024 * 1024, trustProxy: 'loopback,uniquelocal' });
  app.decorate('db', deps.db);
  app.decorate('cfg', deps.cfg);
  app.decorate('storage', deps.storage);
  app.decorateRequest('actor', null as unknown as Actor);

  await app.register(cors, { origin: deps.cfg.CORS_ORIGIN === '*' ? true : deps.cfg.CORS_ORIGIN.split(',') });
  await app.register(rateLimit, { global: false });
  await app.register(multipart, { limits: { fileSize: 15 * 1024 * 1024, files: 1 } });

  app.decorate('auth', (...roles: Role[]) => async (req: FastifyRequest) => {
    const header = req.headers.authorization;
    if (!header?.startsWith('Bearer ')) throw unauthorized();
    let claims;
    try {
      claims = await verifyAccess(deps.cfg.JWT_SECRET, header.slice(7));
    } catch {
      throw unauthorized('Invalid or expired token');
    }
    const user = await deps.db
      .selectFrom('users')
      .select(['id', 'role', 'is_active'])
      .where('id', '=', claims.sub)
      .executeTakeFirst();
    if (!user || !user.is_active) throw unauthorized('Account disabled');
    if (roles.length > 0 && !roles.includes(user.role)) throw forbidden();
    req.actor = { id: user.id, role: user.role };
  });

  app.setErrorHandler((err: unknown, _req: FastifyRequest, reply: FastifyReply) => {
    if (err instanceof AppError) {
      return reply.status(err.status).send({ error: { code: err.code, message: err.message } });
    }
    if (err instanceof z.ZodError) {
      const message = err.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; ');
      return reply.status(400).send({ error: { code: 'validation', message } });
    }
    const e = err as { statusCode?: number; message?: string; code?: string };
    if (e.statusCode && e.statusCode < 500) {
      return reply.status(e.statusCode).send({ error: { code: e.code ?? 'bad_request', message: e.message ?? 'Bad request' } });
    }
    app.log.error(err);
    return reply.status(500).send({ error: { code: 'internal', message: 'Internal server error' } });
  });

  app.get('/health', async () => {
    await deps.db.selectFrom('settings').select('key').limit(1).execute();
    return { ok: true };
  });

  await app.register(privacyRoutes);

  await app.register(
    async (api) => {
      await api.register(authRoutes);
      await api.register(usersRoutes);
      await api.register(territoriesRoutes);
      await api.register(lookupsRoutes);
      await api.register(storesRoutes);
      await api.register(photosRoutes);
      await api.register(locationsRoutes);
      await api.register(tasksRoutes);
      await api.register(targetsRoutes);
      await api.register(reportsRoutes);
      await api.register(appVersionRoutes);
      await api.register(settingsRoutes);
      await api.register(syncRoutes);
      await api.register(trackingRoutes);
    },
    { prefix: '/api/v1' },
  );
  return app;
}
