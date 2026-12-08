import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { visibleTerritoryIds } from '../../lib/actor.js';
import { forbidden, notFound } from '../../lib/errors.js';

export async function photosRoutes(app: FastifyInstance) {
  app.get('/photos/:id', { preHandler: app.auth() }, async (req, reply) => {
    const { id } = z.object({ id: z.string().uuid() }).parse(req.params);
    const photo = await app.db
      .selectFrom('photos as p')
      .innerJoin('stores as s', 's.id', 'p.store_id')
      .select(['p.storage_key', 's.territory_id'])
      .where('p.id', '=', id)
      .where('p.deleted_at', 'is', null)
      .executeTakeFirst();
    if (!photo) throw notFound();
    const visible = await visibleTerritoryIds(app.db, req.actor);
    if (visible !== null && !visible.includes(photo.territory_id)) throw forbidden();
    if (!photo.storage_key) throw notFound('Photo not uploaded yet');
    const url = await app.storage.signedUrl(photo.storage_key);
    if (url) return reply.redirect(url);
    const body = await app.storage.read(photo.storage_key).catch(() => null);
    if (!body) throw notFound('Photo file missing');
    return reply.header('Content-Type', 'image/jpeg').header('Cache-Control', 'private, max-age=600').send(body);
  });
}
