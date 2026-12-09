import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { visibleTerritoryIds } from '../../lib/actor.js';
import { badRequest, forbidden, notFound } from '../../lib/errors.js';
import { writeRow } from '../sync/applyOp.js';

export async function photosRoutes(app: FastifyInstance) {
  // Binary for a photo whose metadata row already arrived through /sync/push (plan 8, "Photos").
  // Re-uploading is harmless: the key is derived from the id, so a retry overwrites the same object.
  app.post('/photos/:id/upload', { preHandler: app.auth() }, async (req) => {
    const { id } = z.object({ id: z.string().uuid() }).parse(req.params);
    const photo = await app.db
      .selectFrom('photos as p')
      .innerJoin('stores as s', 's.id', 'p.store_id')
      .select(['p.storage_key', 'p.created_by', 's.territory_id'])
      .where('p.id', '=', id)
      .where('p.deleted_at', 'is', null)
      .executeTakeFirst();
    if (!photo) throw notFound('Photo metadata not synced yet');
    const visible = await visibleTerritoryIds(app.db, req.actor);
    if (visible !== null && !visible.includes(photo.territory_id)) throw forbidden();
    if (req.actor.role === 'rep' && photo.created_by !== req.actor.id) throw forbidden('Not your photo');

    const file = await req.file();
    if (!file) throw badRequest('missing_file', 'multipart field "file" required');
    if (!['image/jpeg', 'image/jpg'].includes(file.mimetype)) throw badRequest('bad_type', 'JPEG only');
    const body = await file.toBuffer();
    const key = `photos/${id}.jpg`;
    await app.storage.put(key, body, 'image/jpeg');
    if (photo.storage_key !== key) await writeRow(app.db, req.actor, 'photos', id, { storage_key: key, bytes: body.length });
    return { id, storage_key: key, bytes: body.length };
  });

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
