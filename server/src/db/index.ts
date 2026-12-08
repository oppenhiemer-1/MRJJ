import { Kysely, PostgresDialect } from 'kysely';
import pg from 'pg';
import type { DB } from './types.js';

// Return int8 / numeric as JS numbers where safe; dates stay Date.
pg.types.setTypeParser(1700, (v) => Number(v));
pg.types.setTypeParser(1082, (v) => v); // date -> 'YYYY-MM-DD'

export type Database = Kysely<DB>;

export function createDb(connectionString: string): Database {
  const pool = new pg.Pool({ connectionString, max: 20 });
  return new Kysely<DB>({ dialect: new PostgresDialect({ pool }) });
}
