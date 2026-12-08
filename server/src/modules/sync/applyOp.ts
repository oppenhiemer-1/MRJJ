import { sql, type RawBuilder } from 'kysely';
import { z } from 'zod';
import type { Database } from '../../db/index.js';
import type { Actor } from '../../lib/actor.js';
import { isManager } from '../../lib/actor.js';
import { AppError, badRequest, notFound } from '../../lib/errors.js';
import { pointSql, type LatLng } from '../../lib/geo.js';
import { acceptedFields, sameValue, stripRestricted } from './merge.js';
import { SYNC_TABLES, TABLES, type Row, type TableDef, type Tx } from './tables.js';

export const OpSchema = z.object({
  op_id: z.string().uuid(),
  table: z.enum(SYNC_TABLES),
  row_id: z.string().min(1).max(64),
  action: z.enum(['upsert', 'delete']),
  fields: z.record(z.string(), z.unknown()).default({}),
  client_updated_at: z.string().datetime({ offset: true }),
});
export type Op = z.infer<typeof OpSchema>;

export interface OpResult {
  op_id: string;
  status: 'applied' | 'rejected';
  row_id: string;
  server_seq?: number;
  applied_fields?: string[];
  ignored_fields?: string[];
  reason?: { code: string; message: string };
}

export interface ApplyOptions {
  /** Audit action label, e.g. 'approve' or 'merge'. Defaults to insert/update/delete. */
  auditAction?: string;
}

/** Stable uuid for audit rows of tables keyed by text (settings, app_versions). */
function auditRowId(table: string, key: string): string {
  if (/^[0-9a-f-]{36}$/i.test(key)) return key;
  let h = 0n;
  for (const c of `${table}:${key}`) h = (h * 131n + BigInt(c.codePointAt(0) ?? 0)) % (1n << 120n);
  const hex = h.toString(16).padStart(30, '0');
  return `${hex.slice(0, 8)}-${hex.slice(8, 12)}-4${hex.slice(12, 15)}-8${hex.slice(15, 18)}-${hex.slice(18, 30)}`;
}

async function loadRow(tx: Tx, def: TableDef, rowId: string): Promise<Row | null> {
  const geoJson = def.geo.map(
    (g) =>
      sql`jsonb_build_object(${g}::text, case when t.${sql.ref(g)} is null then null else jsonb_build_object('lat', ST_Y(t.${sql.ref(g)}::geometry), 'lng', ST_X(t.${sql.ref(g)}::geometry)) end)`,
  );
  const geoNames = def.geo.length > 0 ? sql`array[${sql.join(def.geo.map((g) => sql.lit(g)))}]::text[]` : sql`array[]::text[]`;
  const merged = geoJson.reduce<RawBuilder<unknown>>((acc, g) => sql`${acc} || ${g}`, sql`(to_jsonb(t) - ${geoNames})`);
  const res = await sql<{ row: Row }>`select ${merged} as row from ${sql.table(def.table)} t where t.${sql.ref(def.key)} = ${rowId} for update`.execute(tx);
  return res.rows[0]?.row ?? null;
}

function toSqlValue(def: TableDef, field: string, value: unknown): RawBuilder<unknown> | unknown {
  if (def.geo.includes(field)) return value === null ? null : pointSql(value as LatLng);
  if (value !== null && typeof value === 'object') return JSON.stringify(value);
  return value;
}

/** Apply one op inside an existing transaction. Throws AppError on rejection. */
export async function applyOpTx(tx: Tx, rawOp: Op, actor: Actor, opts: ApplyOptions = {}): Promise<OpResult> {
  const op = OpSchema.parse(rawOp);
  const def = TABLES[op.table];

  const prior = await tx.selectFrom('processed_ops').select('result').where('op_id', '=', op.op_id).executeTakeFirst();
  if (prior?.result) return prior.result as unknown as OpResult;

  const before = await loadRow(tx, def, op.row_id);
  const now = new Date().toISOString();

  let applied: string[] = [];
  let ignored: string[] = [];
  let changed: Record<string, { old: unknown; new: unknown }> = {};
  let action = opts.auditAction ?? (before ? 'update' : 'insert');

  if (op.action === 'delete') {
    if (!before) throw notFound(`${op.table} row not found`);
    if (!def.hasDeletedAt) throw badRequest('not_deletable', `${op.table} rows cannot be deleted`);
    await def.authorize({ tx, actor, before, after: before });
    if (before['deleted_at'] == null) {
      await sql`update ${sql.table(def.table)} set deleted_at = ${now}, updated_at = ${now} where ${sql.ref(def.key)} = ${op.row_id}`.execute(tx);
      changed = { deleted_at: { old: null, new: now } };
    }
    action = opts.auditAction ?? 'delete';
  } else {
    if (before && def.hasDeletedAt && before['deleted_at'] != null) throw badRequest('deleted', 'Row was deleted');

    const shape = def.schema.partial();
    const parsed = shape.safeParse(op.fields);
    if (!parsed.success) throw badRequest('invalid_fields', parsed.error.issues.map((i) => `${i.path.join('.')}: ${i.message}`).join('; '));
    const strip = stripRestricted(parsed.data, def.managerOnly, isManager(actor));
    ignored = strip.ignored;
    let fields = def.normalize ? def.normalize(strip.kept, actor, before) : strip.kept;

    const fieldTs = (before?.['field_ts'] ?? {}) as Record<string, string>;
    const rowUpdatedAt = before ? String(before['updated_at'] ?? new Date(0).toISOString()) : null;
    const accepted = new Set(acceptedFields(Object.keys(fields), fieldTs, rowUpdatedAt, op.client_updated_at));
    for (const k of Object.keys(fields)) if (!accepted.has(k)) ignored.push(k);
    fields = Object.fromEntries(Object.entries(fields).filter(([k]) => accepted.has(k)));

    if (!before) {
      const missing = def.required.filter((r) => fields[r] === undefined || fields[r] === null);
      if (missing.length > 0) throw badRequest('missing_fields', `Missing required fields: ${missing.join(', ')}`);
    }

    const after: Row = { ...(before ?? {}), ...fields };
    await def.authorize({ tx, actor, before, after });

    const columns = Object.keys(fields).filter((k) => !def.virtual.includes(k));
    for (const k of Object.keys(fields)) {
      const oldV = before?.[k] ?? null;
      const newV = fields[k] ?? null;
      if (!before || !sameValue(oldV, newV)) {
        changed[k] = def.secret.includes(k) ? { old: '***', new: '***' } : { old: oldV, new: newV };
      }
    }
    applied = Object.keys(fields);
    const tsPatch = JSON.stringify(Object.fromEntries(applied.map((k) => [k, op.client_updated_at])));

    if (!before) {
      const cols: string[] = [def.key, ...columns, 'field_ts', 'updated_at'];
      const vals: unknown[] = [op.row_id, ...columns.map((c) => toSqlValue(def, c, fields[c])), tsPatch, now];
      if (def.hasCreatedAt) { cols.push('created_at'); vals.push(Date.parse(op.client_updated_at) < Date.parse(now) ? op.client_updated_at : now); }
      if (def.createdBy) { cols.push(def.createdBy); vals.push(actor.id); }
      if (def.updatedBy) { cols.push(def.updatedBy); vals.push(actor.id); }
      await sql`insert into ${sql.table(def.table)} (${sql.join(cols.map((c) => sql.ref(c)))}) values (${sql.join(vals)})`.execute(tx);
    } else if (columns.length > 0 || applied.length > 0) {
      const sets = columns.map((c) => sql`${sql.ref(c)} = ${toSqlValue(def, c, fields[c])}`);
      sets.push(sql`field_ts = field_ts || ${tsPatch}::jsonb`);
      sets.push(sql`updated_at = ${now}`);
      if (def.updatedBy) sets.push(sql`${sql.ref(def.updatedBy)} = ${actor.id}`);
      await sql`update ${sql.table(def.table)} set ${sql.join(sets)} where ${sql.ref(def.key)} = ${op.row_id}`.execute(tx);
    }
    if (def.afterWrite) await def.afterWrite(tx, op.row_id, fields);
  }

  if (Object.keys(changed).length > 0) {
    await tx
      .insertInto('audit_log')
      .values({
        table_name: op.table,
        row_id: auditRowId(op.table, op.row_id),
        action,
        changed: JSON.stringify(changed),
        actor_id: actor.id,
      })
      .execute();
  }

  const seq = await sql<{ server_seq: string }>`select server_seq from ${sql.table(def.table)} where ${sql.ref(def.key)} = ${op.row_id}`.execute(tx);
  const result: OpResult = {
    op_id: op.op_id,
    status: 'applied',
    row_id: op.row_id,
    server_seq: Number(seq.rows[0]?.server_seq ?? 0),
    applied_fields: applied,
    ignored_fields: ignored,
  };
  await tx.insertInto('processed_ops').values({ op_id: op.op_id, user_id: actor.id, result: JSON.stringify(result) }).execute();
  return result;
}

/**
 * The single write path for synced tables (MRJ_PLAN.md section 15).
 * Runs one op in its own transaction; validation/permission failures become a rejected result.
 */
export async function applyOp(db: Database, op: Op, actor: Actor, opts: ApplyOptions = {}): Promise<OpResult> {
  try {
    return await db.transaction().execute((tx) => applyOpTx(tx, op, actor, opts));
  } catch (err) {
    if (err instanceof AppError) {
      const result: OpResult = { op_id: op.op_id, status: 'rejected', row_id: op.row_id, reason: { code: err.code, message: err.message } };
      await db
        .insertInto('processed_ops')
        .values({ op_id: op.op_id, user_id: actor.id, result: JSON.stringify(result) })
        .onConflict((oc) => oc.column('op_id').doNothing())
        .execute();
      return result;
    }
    if (err instanceof z.ZodError) {
      return { op_id: op.op_id, status: 'rejected', row_id: op.row_id, reason: { code: 'invalid_op', message: err.message } };
    }
    throw err;
  }
}

/** Convenience for REST handlers: build an op with a fresh id and "now" timestamp, throw on rejection. */
export async function writeRow(
  db: Database | Tx,
  actor: Actor,
  table: Op['table'],
  rowId: string,
  fields: Row,
  opts: ApplyOptions & { action?: 'upsert' | 'delete' } = {},
): Promise<OpResult> {
  const op: Op = {
    op_id: crypto.randomUUID(),
    table,
    row_id: rowId,
    action: opts.action ?? 'upsert',
    fields,
    client_updated_at: new Date().toISOString(),
  };
  if ('isTransaction' in db && db.isTransaction) return applyOpTx(db as Tx, op, actor, opts);
  const res = await applyOp(db as Database, op, actor, opts);
  if (res.status === 'rejected') {
    const code = res.reason?.code ?? 'rejected';
    const status = code === 'forbidden' ? 403 : code === 'not_found' ? 404 : 400;
    throw new AppError(status, code, res.reason?.message ?? 'Rejected');
  }
  return res;
}
