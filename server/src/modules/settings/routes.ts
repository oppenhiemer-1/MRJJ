import type { FastifyInstance } from 'fastify';
import { z } from 'zod';
import type { Database } from '../../db/index.js';
import { notFound } from '../../lib/errors.js';
import { writeRow } from '../sync/applyOp.js';

export async function loadSettings(db: Database): Promise<Record<string, number>> {
  const rows = await db.selectFrom('settings').select(['key', 'value']).execute();
  return Object.fromEntries(rows.map((r) => [r.key, Number(r.value)]));
}

export async function settingsRoutes(app: FastifyInstance) {
  app.get('/settings', { preHandler: app.auth() }, async () => loadSettings(app.db));

  app.put('/settings/:key', { preHandler: app.auth('admin') }, async (req) => {
    const { key } = z.object({ key: z.string().regex(/^[a-z_]+$/) }).parse(req.params);
    const { value } = z.object({ value: z.number().min(0).max(100000) }).parse(req.body);
    const exists = await app.db.selectFrom('settings').select('key').where('key', '=', key).executeTakeFirst();
    if (!exists) throw notFound('Unknown setting');
    await writeRow(app.db, req.actor, 'settings', key, { value });
    return loadSettings(app.db);
  });
}
