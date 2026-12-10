import type { FastifyInstance } from 'fastify';
import sharp from 'sharp';
import { z } from 'zod';
import { visibleTerritoryIds } from '../../lib/actor.js';
import { badRequest, forbidden, notFound } from '../../lib/errors.js';
import type { Storage } from '../../lib/storage.js';
import { writeRow } from '../sync/applyOp.js';

/** Long edge of the thumbnail; the admin panel shows photos in 140 x 112 tiles. */
const THUMB_EDGE = 400;

/**
 * Thumbnail of a stored photo (plan 8, "Photos"), made on first request and kept next to it.
 * A photo id is one capture, so a re-upload carries the same image and the kept copy stays valid.
 */
async function thumbnail(storage: Storage, key: string): Promise<Buffer | null> {
  const thumbKey = key.replace(/\.jpg$/, '_thumb.jpg');
  const kept = await storage.read(thumbKey).catch(() => null);
  if (kept) return kept;
  const full = await storage.read(key).catch(() => null);
  if (!full) return null;
  const thumb = await sharp(full)
    .rotate()
    .resize(THUMB_EDGE, THUMB_EDGE, { fit: 'inside', withoutEnlargement: true })
    .jpeg({ quality: 70 })
    .toBuffer()
    .catch(() => full); // not decodable: serve the original rather than fail
  if (thumb !== full) await storage.put(thumbKey, thumb, 'image/jpeg');
  return thumb;
}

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
    const { size } = z.object({ size: z.enum(['full', 'thumb']).default('full') }).parse(req.query);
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
    // Served by the API, not redirected to the bucket: the bucket is reachable only inside the server network.
    const body = size === 'thumb'
      ? await thumbnail(app.storage, photo.storage_key)
      : await app.storage.read(photo.storage_key).catch(() => null);
    if (!body) throw notFound('Photo file missing');
    return reply.header('Content-Type', 'image/jpeg').header('Cache-Control', 'private, max-age=600').send(body);
  });
}
