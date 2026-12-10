import type { FastifyInstance } from 'fastify';
import { sql, type RawBuilder } from 'kysely';
import { z } from 'zod';
import type { Actor } from '../../lib/actor.js';
import { visibleTerritoryIds } from '../../lib/actor.js';
import type { Database } from '../../db/index.js';
import { applyOp, OpSchema, type OpResult } from './applyOp.js';
import { TABLES, type SyncTableName } from './tables.js';

/** Tables a device mirrors, parents before children (plan section 8). */
export const PULL_TABLES = [
  'territories', 'lookup_options', 'settings', 'stores', 'store_contacts', 'visits', 'photos', 'tasks', 'targets',
] as const satisfies readonly SyncTableName[];
type PullTable = (typeof PULL_TABLES)[number];

const PullQuery = z.object({
  since: z.coerce.number().int().min(0).default(0),
  limit: z.coerce.number().int().min(1).max(2000).default(500),
});
const PushBody = z.object({ ops: z.array(OpSchema).min(1).max(100) });

interface PulledRow { table: PullTable; seq: number; row: Record<string, unknown> }

/** Row as JSON with geography columns as {lat, lng} and bookkeeping columns removed. */
function rowJson(table: SyncTableName): RawBuilder<unknown> {
  const def = TABLES[table];
  const drop = ['field_ts', 'created_by', 'updated_by', ...def.geo];
  let expr: RawBuilder<unknown> = sql`to_jsonb(t) - array[${sql.join(drop.map((d) => sql.lit(d)))}]::text[]`;
  for (const g of def.geo) {
    expr = sql`${expr} || jsonb_build_object(${sql.lit(g)}::text, case when t.${sql.ref(g)} is null then null else jsonb_build_object('lat', ST_Y(t.${sql.ref(g)}::geometry), 'lng', ST_X(t.${sql.ref(g)}::geometry)) end)`;
  }
  if (table === 'visits') expr = sql`${expr} || jsonb_build_object('rep_name', (select u.full_name from users u where u.id = t.rep_id))`;
  return expr;
}

/** Visibility filter for one table, or null when the actor sees every row. */
function scope(table: PullTable, actor: Actor, territories: string[] | null): RawBuilder<boolean> | null {
  const inTerritories = (col: RawBuilder<unknown>) =>
    territories === null ? null : territories.length === 0 ? sql<boolean>`false` : sql<boolean>`${col} in (${sql.join(territories)})`;
  switch (table) {
    case 'lookup_options':
    case 'settings':
      return null;
    case 'territories':
      return inTerritories(sql`t.id`);
    case 'stores':
      return inTerritories(sql`t.territory_id`);
    case 'store_contacts':
    case 'visits':
    case 'photos': {
      const s = inTerritories(sql`s.territory_id`);
      return s === null ? null : sql<boolean>`exists (select 1 from stores s where s.id = t.store_id and ${s})`;
    }
    case 'tasks':
      return actor.role === 'admin' ? null : sql<boolean>`t.assigned_to = ${actor.id}`;
    case 'targets':
      return actor.role === 'admin' ? null : sql<boolean>`t.user_id = ${actor.id}`;
  }
}

/**
 * Rows the actor may see with server_seq > since, across all mirrored tables, in seq order.
 * server_seq comes from one global sequence, so a single cursor covers every table.
 * The page's last seq is found from the seq indexes first, so JSON is built only for the rows returned.
 */
export async function pull(db: Database, actor: Actor, since: number, limit: number) {
  const territories = await visibleTerritoryIds(db, actor);
  const where = (table: PullTable) => {
    const filter = scope(table, actor, territories);
    return sql`t.server_seq > ${since} ${filter ? sql`and ${filter}` : sql``}`;
  };
  const seqs = await sql<{ seq: string }>`
    select seq from (${sql.join(
      PULL_TABLES.map((table) => sql`(select t.server_seq as seq from ${sql.table(table)} t where ${where(table)} order by t.server_seq limit ${limit + 1})`),
      sql` union all `,
    )}) u
    order by seq
    limit ${limit + 1}`.execute(db);
  const hasMore = seqs.rows.length > limit;
  if (seqs.rows.length === 0) return { changes: {}, next_seq: since, has_more: false };
  const nextSeq = Number(seqs.rows[Math.min(limit, seqs.rows.length) - 1]!.seq);

  const rows: PulledRow[] = [];
  for (const table of PULL_TABLES) {
    const res = await sql<{ row: Record<string, unknown>; seq: string }>`
      select ${rowJson(table)} as row, t.server_seq as seq
      from ${sql.table(table)} t
      where ${where(table)} and t.server_seq <= ${nextSeq}
      order by t.server_seq`.execute(db);
    for (const r of res.rows) rows.push({ table, seq: Number(r.seq), row: r.row });
  }
  rows.sort((a, b) => a.seq - b.seq);

  const changes: Partial<Record<PullTable, Record<string, unknown>[]>> = {};
  for (const r of rows) (changes[r.table] ??= []).push(r.row);
  return { changes, next_seq: nextSeq, has_more: hasMore };
}

export async function syncRoutes(app: FastifyInstance) {
  app.get('/sync/pull', { preHandler: app.auth() }, async (req) => {
    const q = PullQuery.parse(req.query);
    return pull(app.db, req.actor, q.since, q.limit);
  });

  // Ops run in order, each in its own transaction; a rejected op never blocks the ones behind it.
  app.post('/sync/push', { preHandler: app.auth() }, async (req) => {
    const { ops } = PushBody.parse(req.body);
    const results: OpResult[] = [];
    for (const op of ops) results.push(await applyOp(app.db, op, req.actor));
    return { results };
  });
}
