/**
 * Load test (plan 15, milestone 7): simulated reps sync against a running server the way the phone app does.
 * Each rep signs in, does its first full pull, then every --interval seconds pushes what a rep produces in the
 * field (a new store with a contact and a photo row, visits with check-in and check-out, edits of its own stores)
 * and pulls what changed. Prints latency percentiles and errors per request kind.
 *
 *   npx tsx scripts/load-test.ts --url https://staging.example.com --reps 500 --duration 600
 *
 * Options: --reps 500, --duration 300 (seconds of syncing after the ramp), --interval 120 (seconds between a rep's
 * syncs; the phone syncs every 2 minutes in the foreground), --ramp 60 (seconds over which reps start),
 * --admin admin, --prefix loadtest, --page 500 (pull page size), --keep-users, --json results.json.
 *
 * The admin password is read from LOADTEST_ADMIN_PASSWORD, or ADMIN_PASSWORD in server/.env. The script creates
 * (or resets) users loadtest0001… with a random password, spreads them over the existing territories, and
 * deactivates them at the end. The stores, visits and photo rows they push stay in the database, so run it
 * against a test copy of the data, never against production.
 *
 * Each simulated rep sends its own X-Forwarded-For address, which the API honours only when it arrives from a
 * loopback or private address (a proxy on the same machine or network). Through Caddy every rep shares the test
 * machine's address, so raise LOGIN_RATE_LIMIT in .env for the run or sign-ins will be refused with 429.
 */
import 'dotenv/config';
import { randomBytes, randomUUID } from 'node:crypto';
import { writeFile } from 'node:fs/promises';
import { parseArgs } from 'node:util';
import { z } from 'zod';

const Args = z.object({
  url: z.string().url(),
  reps: z.coerce.number().int().min(1).max(20000),
  duration: z.coerce.number().min(1),
  interval: z.coerce.number().min(1),
  ramp: z.coerce.number().min(0),
  admin: z.string().min(1),
  prefix: z.string().regex(/^[a-z][a-z0-9._-]{1,40}$/),
  page: z.coerce.number().int().min(1).max(2000),
  'keep-users': z.boolean(),
  json: z.string().optional(),
});

const { values } = parseArgs({
  options: {
    url: { type: 'string' },
    reps: { type: 'string', default: '500' },
    duration: { type: 'string', default: '300' },
    interval: { type: 'string', default: '120' },
    ramp: { type: 'string', default: '60' },
    admin: { type: 'string', default: 'admin' },
    prefix: { type: 'string', default: 'loadtest' },
    page: { type: 'string', default: '500' },
    'keep-users': { type: 'boolean', default: false },
    json: { type: 'string' },
  },
});
const args = Args.parse(values);
const adminPassword = process.env['LOADTEST_ADMIN_PASSWORD'] ?? process.env['ADMIN_PASSWORD'];
if (!adminPassword) throw new Error('Set LOADTEST_ADMIN_PASSWORD (or ADMIN_PASSWORD in server/.env)');
const BASE = `${args.url.replace(/\/+$/, '')}/api/v1`;

// ------------------------------------------------------------------ measurements

class Stats {
  readonly times = new Map<string, number[]>();
  readonly errors = new Map<string, Map<string, number>>();
  ops = { sent: 0, applied: 0, rejected: 0 };
  readonly rejectReasons = new Map<string, number>();
  firstSyncRows: number[] = [];

  ok(kind: string, ms: number) {
    let list = this.times.get(kind);
    if (!list) this.times.set(kind, (list = []));
    list.push(ms);
  }

  fail(kind: string, why: string) {
    let m = this.errors.get(kind);
    if (!m) this.errors.set(kind, (m = new Map()));
    m.set(why, (m.get(why) ?? 0) + 1);
  }

  errorCount(kind?: string): number {
    let n = 0;
    for (const [k, m] of this.errors) if (!kind || k === kind) for (const c of m.values()) n += c;
    return n;
  }
}

const stats = new Stats();

function percentile(sorted: number[], p: number): number {
  if (sorted.length === 0) return Number.NaN;
  return sorted[Math.min(sorted.length - 1, Math.max(0, Math.ceil((p / 100) * sorted.length) - 1))]!;
}

// ------------------------------------------------------------------ HTTP

interface ApiError { error?: { code?: string; message?: string } }

class Client {
  access: string | null = null;
  refresh: string | null = null;

  constructor(readonly deviceId: string, private readonly ip: string) {}

  /** One request, timed with its body. Returns null on failure (counted under `kind`). */
  async call<T>(kind: string, method: 'GET' | 'POST' | 'PATCH', path: string, body?: unknown, retried = false): Promise<T | null> {
    const started = performance.now();
    let status = 0;
    let text = '';
    try {
      const res = await fetch(`${BASE}${path}`, {
        method,
        headers: {
          'x-forwarded-for': this.ip,
          ...(body === undefined ? {} : { 'content-type': 'application/json' }),
          ...(this.access ? { authorization: `Bearer ${this.access}` } : {}),
        },
        body: body === undefined ? undefined : JSON.stringify(body),
        signal: AbortSignal.timeout(60_000),
      });
      status = res.status;
      text = await res.text();
    } catch (e) {
      stats.fail(kind, `network: ${(e as Error).name}`);
      return null;
    }
    const ms = performance.now() - started;
    if (status === 401 && this.refresh && !retried) {
      // The access token lives 15 minutes; refresh as the app does and try once more.
      if (await this.renew()) return this.call<T>(kind, method, path, body, true);
    }
    if (status < 200 || status >= 300) {
      let code = '';
      try {
        code = (JSON.parse(text) as ApiError).error?.code ?? '';
      } catch {
        // not JSON
      }
      stats.fail(kind, `${status}${code ? ` ${code}` : ''}`);
      return null;
    }
    stats.ok(kind, ms);
    return JSON.parse(text) as T;
  }

  async login(username: string, password: string, kind = 'login'): Promise<boolean> {
    const r = await this.call<{ access_token: string; refresh_token: string }>(kind, 'POST', '/auth/login', {
      username,
      password,
      device_id: this.deviceId,
    });
    if (!r) return false;
    this.access = r.access_token;
    this.refresh = r.refresh_token;
    return true;
  }

  /** Swaps the refresh token for new tokens. If that fails the session is gone (the app signs out): later calls
   *  fail with 401 instead of retrying the refresh. */
  private async renew(): Promise<boolean> {
    const refresh = this.refresh;
    this.access = null;
    this.refresh = null;
    const r = await this.call<{ access_token: string; refresh_token: string }>('refresh', 'POST', '/auth/refresh', {
      refresh_token: refresh,
      device_id: this.deviceId,
    }, true);
    if (!r) return false;
    this.access = r.access_token;
    this.refresh = r.refresh_token;
    return true;
  }
}

/** Runs `fn` over `items` with at most `limit` in flight. */
async function pool<T>(items: T[], limit: number, fn: (item: T) => Promise<void>) {
  let next = 0;
  await Promise.all(
    Array.from({ length: Math.min(limit, items.length) }, async () => {
      while (next < items.length) await fn(items[next++]!);
    }),
  );
}

const sleep = (ms: number) => new Promise((r) => setTimeout(r, Math.max(0, ms)));

// ------------------------------------------------------------------ setup (admin)

interface Page<T> { items: T[]; next_cursor: string | null }
interface UserRow { id: string; username: string }

async function listAll<T>(admin: Client, path: string): Promise<T[]> {
  const out: T[] = [];
  let cursor: string | null = null;
  do {
    const sep = path.includes('?') ? '&' : '?';
    const page: Page<T> | null = await admin.call<Page<T>>('admin', 'GET', `${path}${sep}limit=500${cursor ? `&cursor=${encodeURIComponent(cursor)}` : ''}`);
    if (!page) throw new Error(`Listing ${path} failed`);
    out.push(...page.items);
    cursor = page.next_cursor;
  } while (cursor);
  return out;
}

interface Rep {
  n: number;
  username: string;
  id: string;
  territoryId: string;
  client: Client;
  since: number;
  /** Stores of the territory the rep can visit, with their pins. */
  stores: { id: string; lat: number; lng: number }[];
  /** Stores this rep created during the run (only these get edited). */
  own: string[];
  categories: string[];
  made: number;
}

async function prepareReps(password: string): Promise<Rep[]> {
  const admin = new Client('loadtest-admin-console', '10.255.255.254');
  if (!(await admin.login(args.admin, adminPassword!, 'admin'))) throw new Error('Admin sign-in failed');
  const territories = await listAll<{ id: string }>(admin, '/territories');
  if (territories.length === 0) throw new Error('No territories on the server; create one first');
  const existing = new Map(
    (await listAll<UserRow>(admin, `/users?role=rep&q=${encodeURIComponent(args.prefix)}`)).map((u) => [u.username, u.id]),
  );

  const reps: Rep[] = [];
  const width = Math.max(4, String(args.reps).length);
  const todo = Array.from({ length: args.reps }, (_, i) => i + 1);
  let done = 0;
  await pool(todo, 8, async (n) => {
    const username = `${args.prefix}${String(n).padStart(width, '0')}`;
    const territoryId = territories[(n - 1) % territories.length]!.id;
    const body = { password, full_name: `Load test ${n}`, is_active: true, territory_ids: [territoryId] };
    const id = existing.get(username);
    const user = id
      ? await admin.call<UserRow>('admin', 'PATCH', `/users/${id}`, body)
      : await admin.call<UserRow>('admin', 'POST', '/users', { ...body, username, role: 'rep' });
    if (!user) throw new Error(`Could not create or reset ${username}`);
    // A stable device per rep, so a later run signs in on the same bound "phone".
    const ip = `10.${(n >> 16) & 255}.${(n >> 8) & 255}.${n & 255}`;
    reps.push({
      n, username, id: user.id, territoryId, client: new Client(`loadtest-device-${username}`, ip),
      since: 0, stores: [], own: [], categories: [], made: 0,
    });
    if (++done % 100 === 0) console.log(`  ${done}/${args.reps} reps ready`);
  });
  return reps.sort((a, b) => a.n - b.n);
}

async function retireReps(reps: Rep[]) {
  const admin = new Client('loadtest-admin-console', '10.255.255.254');
  if (!(await admin.login(args.admin, adminPassword!, 'admin'))) return;
  await pool(reps, 8, async (r) => {
    await admin.call('admin', 'POST', `/users/${r.id}/deactivate`, {});
  });
}

// ------------------------------------------------------------------ a rep's day

interface Pulled { changes: Record<string, Record<string, unknown>[]>; next_seq: number; has_more: boolean }
interface Op { op_id: string; table: string; row_id: string; action: 'upsert'; fields: Record<string, unknown>; client_updated_at: string }
interface PushResult { results: { status: 'applied' | 'rejected'; reason?: { code: string } }[] }

/** Pulls until caught up. Returns rows received, or null when a page failed. */
async function pullAll(rep: Rep, kind: string): Promise<number | null> {
  let rows = 0;
  for (;;) {
    const page = await rep.client.call<Pulled>(kind, 'GET', `/sync/pull?since=${rep.since}&limit=${args.page}`);
    if (!page) return null;
    for (const [table, list] of Object.entries(page.changes)) {
      rows += list.length;
      if (table === 'stores') {
        for (const s of list) {
          const loc = s['location'] as { lat: number; lng: number } | null;
          if (loc && s['territory_id'] === rep.territoryId && s['deleted_at'] == null && rep.stores.length < 300) {
            rep.stores.push({ id: String(s['id']), lat: loc.lat, lng: loc.lng });
          }
        }
      }
      if (table === 'lookup_options') {
        for (const l of list) if (l['kind'] === 'store_category' && l['is_active']) rep.categories.push(String(l['code']));
      }
    }
    rep.since = page.next_seq;
    if (!page.has_more) return rows;
  }
}

const near = (p: { lat: number; lng: number }, metres: number) => ({
  lat: p.lat + ((Math.random() - 0.5) * 2 * metres) / 111_000,
  lng: p.lng + ((Math.random() - 0.5) * 2 * metres) / 93_000,
});
const phone = () => `077${String(randomBytes(4).readUInt32BE() % 100_000_000).padStart(8, '0')}`;

/** What one rep has in its outbox after ~2 minutes in the field: usually little, sometimes a new store. */
function fieldOps(rep: Rep): Op[] {
  const ops: Op[] = [];
  const now = Date.now();
  const op = (table: string, rowId: string, fields: Record<string, unknown>, at = now): Op => ({
    op_id: randomUUID(), table, row_id: rowId, action: 'upsert', fields, client_updated_at: new Date(at).toISOString(),
  });
  const anchor = rep.stores[Math.floor(Math.random() * rep.stores.length)] ?? { id: '', lat: 33.3152, lng: 44.3661 };

  if (Math.random() < 0.25) {
    const storeId = randomUUID();
    const at = near(anchor, 400);
    rep.made++;
    ops.push(
      op('stores', storeId, {
        name: `Load test store ${rep.n}-${rep.made}`, territory_id: rep.territoryId, address: 'Load test', location: at,
        gps_accuracy_m: 8, location_adjusted_manually: false, size_code: Math.random() < 0.3 ? 'large' : 'medium',
        category_code: rep.categories[rep.made % Math.max(1, rep.categories.length)] ?? 'category_a',
        has_warehouse: false, is_benchmark: false, business_rating: 3, notes: null, owner_rep_id: rep.id,
      }),
      op('store_contacts', randomUUID(), { store_id: storeId, full_name: 'Load test contact', phone: phone(), role_code: 'owner', is_primary: true }),
      op('photos', randomUUID(), {
        store_id: storeId, visit_id: null, kind: 'storefront', storage_key: null, width: 1600, height: 1200, bytes: 300_000,
        taken_at: new Date(now).toISOString(), taken_location: at,
      }),
    );
    rep.own.push(storeId);
    rep.stores.push({ id: storeId, ...at });
  }

  if (Math.random() < 0.5 && rep.stores.length > 0) {
    const store = rep.stores[Math.floor(Math.random() * rep.stores.length)]!;
    const visitId = randomUUID();
    const inAt = now - 20 * 60_000;
    ops.push(
      op('visits', visitId, {
        store_id: store.id, rep_id: rep.id, check_in_at: new Date(inAt).toISOString(), check_in_location: near(store, 15),
        check_in_accuracy_m: 6, check_in_distance_m: 12,
      }, inAt),
      op('visits', visitId, {
        check_out_at: new Date(now).toISOString(), check_out_location: near(store, 15), cooperation_level: 4, summary: 'Load test visit',
      }),
    );
  }

  if (Math.random() < 0.25 && rep.own.length > 0) {
    ops.push(op('stores', rep.own[Math.floor(Math.random() * rep.own.length)]!, { notes: `Edited at ${new Date(now).toISOString()}` }));
  }
  return ops;
}

async function syncOnce(rep: Rep) {
  const started = performance.now();
  const ops = fieldOps(rep);
  let ok = true;
  if (ops.length > 0) {
    stats.ops.sent += ops.length;
    const r = await rep.client.call<PushResult>('push', 'POST', '/sync/push', { ops });
    if (r) {
      for (const x of r.results) {
        if (x.status === 'applied') stats.ops.applied++;
        else {
          stats.ops.rejected++;
          const why = x.reason?.code ?? 'unknown';
          stats.rejectReasons.set(why, (stats.rejectReasons.get(why) ?? 0) + 1);
        }
      }
    } else ok = false;
  }
  if ((await pullAll(rep, 'pull')) === null) ok = false;
  if (ok) stats.ok('sync (push + pull)', performance.now() - started);
}

async function repDay(rep: Rep, password: string, startAt: number, endAt: number) {
  await sleep(startAt - Date.now());
  if (!(await rep.client.login(rep.username, password))) return;
  const started = performance.now();
  const rows = await pullAll(rep, 'first sync page');
  if (rows === null) return;
  stats.ok('first sync (all pages)', performance.now() - started);
  stats.firstSyncRows.push(rows);
  // Phones are not in step: the first regular sync comes at a random point of the interval.
  await sleep(Math.random() * args.interval * 1000);
  while (Date.now() < endAt) {
    const cycle = Date.now();
    await syncOnce(rep);
    await sleep(cycle + args.interval * 1000 * (0.9 + Math.random() * 0.2) - Date.now());
  }
}

// ------------------------------------------------------------------ run

function report(wallSeconds: number) {
  const kinds = [...new Set([...stats.times.keys(), ...stats.errors.keys()])].filter((k) => k !== 'admin');
  const order = ['login', 'first sync page', 'first sync (all pages)', 'push', 'pull', 'sync (push + pull)', 'refresh'];
  kinds.sort((a, b) => (order.indexOf(a) + 100) % 100 - (order.indexOf(b) + 100) % 100);
  const rows = kinds.map((k) => {
    const t = [...(stats.times.get(k) ?? [])].sort((a, b) => a - b);
    const f = (v: number) => (Number.isNaN(v) ? '-' : Math.round(v).toString());
    return {
      kind: k,
      ok: t.length,
      errors: stats.errorCount(k),
      p50: f(percentile(t, 50)),
      p90: f(percentile(t, 90)),
      p95: f(percentile(t, 95)),
      p99: f(percentile(t, 99)),
      max: f(t.at(-1) ?? Number.NaN),
    };
  });
  const requests = ['login', 'first sync page', 'push', 'pull', 'refresh']
    .reduce((n, k) => n + (stats.times.get(k)?.length ?? 0) + stats.errorCount(k), 0);
  const firstRows = stats.firstSyncRows.length ? Math.round(stats.firstSyncRows.reduce((a, b) => a + b, 0) / stats.firstSyncRows.length) : 0;

  console.log(`\nMRJ load test: ${args.reps} reps, sync every ${args.interval}s, ramp ${args.ramp}s, ${args.duration}s of syncing (${args.url})`);
  console.log(`Wall time ${Math.round(wallSeconds)}s, ${requests} requests (${(requests / wallSeconds).toFixed(1)}/s), first sync ${firstRows} rows per rep on average`);
  console.log('Latency in ms (request sent to body received):');
  console.table(rows);
  console.log(`Ops pushed ${stats.ops.sent}: applied ${stats.ops.applied}, rejected ${stats.ops.rejected}` +
    (stats.rejectReasons.size ? ` (${[...stats.rejectReasons].map(([k, v]) => `${k} ${v}`).join(', ')})` : ''));
  for (const [kind, m] of stats.errors) {
    if (kind === 'admin') continue;
    console.log(`Errors in ${kind}: ${[...m].map(([k, v]) => `${k} x${v}`).join(', ')}`);
  }
  return { args: { ...args }, wallSeconds, requests, firstSyncRowsAvg: firstRows, latencyMs: rows, ops: stats.ops,
    rejectReasons: Object.fromEntries(stats.rejectReasons), errors: Object.fromEntries([...stats.errors].map(([k, m]) => [k, Object.fromEntries(m)])) };
}

async function main() {
  const password = randomBytes(18).toString('base64url');
  console.log(`Preparing ${args.reps} reps on ${args.url} ...`);
  const reps = await prepareReps(password);

  const t0 = Date.now();
  const endAt = t0 + (args.ramp + args.duration) * 1000;
  console.log(`Running: reps start over ${args.ramp}s, then sync every ~${args.interval}s until ${new Date(endAt).toLocaleTimeString()} ...`);
  const progress = setInterval(() => {
    const done = stats.times.get('sync (push + pull)')?.length ?? 0;
    console.log(`  ${Math.round((Date.now() - t0) / 1000)}s: ${stats.times.get('first sync (all pages)')?.length ?? 0} first syncs, ${done} syncs, ${stats.errorCount() - stats.errorCount('admin')} errors`);
  }, 15_000);
  await Promise.all(reps.map((r, i) => repDay(r, password, t0 + (args.ramp * 1000 * i) / reps.length, endAt)));
  clearInterval(progress);
  const result = report((Date.now() - t0) / 1000);

  if (!args['keep-users']) {
    console.log(`Deactivating ${reps.length} load-test reps ...`);
    await retireReps(reps);
  }
  if (args.json) await writeFile(args.json, JSON.stringify(result, null, 2));
  if (stats.errorCount() > 0) process.exitCode = 1;
}

await main();
