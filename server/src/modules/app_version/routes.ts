import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import { notFound } from '../../lib/errors.js';
import { writeRow } from '../sync/applyOp.js';

const Platform = z.enum(['ios', 'windows', 'android']);

export async function appVersionRoutes(app: FastifyInstance) {
  // Public: called before login so outdated clients can be blocked.
  app.get('/app/version', async (req) => {
    const { platform } = z.object({ platform: Platform }).parse(req.query);
    const row = await app.db
      .selectFrom('app_versions')
      .select(['platform', 'latest', 'min_supported', 'download_url', 'notes'])
      .where('platform', '=', platform)
      .executeTakeFirst();
    if (!row) throw notFound();
    return row;
  });

  app.put('/app/version/:platform', { preHandler: app.auth('admin') }, async (req) => {
    const { platform } = z.object({ platform: Platform }).parse(req.params);
    const body = z
      .object({
        latest: z.string().regex(/^\d+\.\d+\.\d+$/),
        min_supported: z.string().regex(/^\d+\.\d+\.\d+$/),
        download_url: z.string().url().max(500).nullable().optional(),
        notes: z.string().max(1000).nullable().optional(),
      })
      .parse(req.body);
    await writeRow(app.db, req.actor, 'app_versions', platform, body);
    return app.db.selectFrom('app_versions').select(['platform', 'latest', 'min_supported', 'download_url', 'notes']).where('platform', '=', platform).executeTakeFirstOrThrow();
  });
}
