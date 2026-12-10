import { sql } from 'kysely';
import { buildApp } from './app.js';
import { config } from './config.js';
import { createDb } from './db/index.js';
import { createStorage } from './lib/storage.js';
import { migrate } from './migrate.js';
import { autoEndShifts } from './modules/tracking/routes.js';

await migrate(config.DATABASE_URL, {
  username: config.ADMIN_USERNAME,
  password: config.ADMIN_PASSWORD,
  fullName: config.ADMIN_FULL_NAME,
});

const db = createDb(config.DATABASE_URL);
const app = await buildApp({ db, cfg: config, storage: createStorage(config), logger: true });

// Keep next month's location_points partition in place (plan 14: monthly partition job).
const ensurePartitions = async () => {
  await sql`select ensure_location_partition(now()::date), ensure_location_partition((now() + interval '1 month')::date)`.execute(db);
};
await ensurePartitions();
setInterval(() => void ensurePartitions().catch((e: unknown) => app.log.error(e)), 24 * 3600 * 1000).unref();

// Shifts still open after 23:59 local time are ended (plan section 9).
const endShifts = () => void autoEndShifts(db).catch((e: unknown) => app.log.error(e));
endShifts();
setInterval(endShifts, 5 * 60_000).unref();

await app.listen({ port: config.PORT, host: '0.0.0.0' });
