/**
 * Demo data generator (MRJ_PLAN.md section 15): 10 territories, 3 supervisors, 30 reps,
 * 50,000 stores with contacts and photo placeholders, 90 days of visits, shifts and tracks.
 *
 * Bulk generator: writes with set-based inserts instead of applyOp (see DECISIONS.md).
 * Usage: npm run seed:demo [-- --reset]
 */
import pg from 'pg';
import { config } from '../src/config.js';
import { hashPassword } from '../src/lib/password.js';

const STORES = Number(process.env['DEMO_STORES'] ?? 50_000);
const DAYS = 90;
const DEMO_PASSWORD = process.env['DEMO_PASSWORD'] ?? '';
const TZ_OFFSET_H = 3; // Asia/Baghdad, no DST

// Deterministic PRNG so every seed produces the same data.
let state = 0x2016;
const rnd = () => {
  state = (state * 1664525 + 1013904223) % 4294967296;
  return state / 4294967296;
};
const pick = <T>(a: readonly T[]): T => a[Math.floor(rnd() * a.length)] as T;
const int = (lo: number, hi: number) => lo + Math.floor(rnd() * (hi - lo + 1));
const uuid = () => crypto.randomUUID();

const TERRITORIES = [
  { ar: 'Ø§Ù„ÙƒØ±Ø§Ø¯Ø©', en: 'Karrada', gov: 'Ø¨ØºØ¯Ø§Ø¯', lat: 33.3030, lng: 44.4210 },
  { ar: 'Ø§Ù„Ù…Ù†ØµÙˆØ±', en: 'Mansour', gov: 'Ø¨ØºØ¯Ø§Ø¯', lat: 33.3260, lng: 44.3450 },
  { ar: 'Ø²ÙŠÙˆÙ†Ø©', en: 'Zayouna', gov: 'Ø¨ØºØ¯Ø§Ø¯', lat: 33.3330, lng: 44.4560 },
  { ar: 'Ø§Ù„Ø¬Ø§Ø¯Ø±ÙŠØ©', en: 'Jadriya', gov: 'Ø¨ØºØ¯Ø§Ø¯', lat: 33.2770, lng: 44.3870 },
  { ar: 'Ø§Ù„Ø¨ØµØ±Ø© - Ø§Ù„Ø¹Ø´Ø§Ø±', en: 'Basra - Ashar', gov: 'Ø§Ù„Ø¨ØµØ±Ø©', lat: 30.5085, lng: 47.8250 },
  { ar: 'Ø£Ø±Ø¨ÙŠÙ„ - Ø§Ù„Ù…Ø±ÙƒØ²', en: 'Erbil - Center', gov: 'Ø£Ø±Ø¨ÙŠÙ„', lat: 36.1900, lng: 44.0090 },
  { ar: 'Ø§Ù„Ù†Ø¬Ù - Ø§Ù„Ù…Ø±ÙƒØ²', en: 'Najaf - Center', gov: 'Ø§Ù„Ù†Ø¬Ù', lat: 32.0000, lng: 44.3350 },
  { ar: 'ÙƒØ±Ø¨Ù„Ø§Ø¡ - Ø§Ù„Ù…Ø±ÙƒØ²', en: 'Karbala - Center', gov: 'ÙƒØ±Ø¨Ù„Ø§Ø¡', lat: 32.6160, lng: 44.0250 },
  { ar: 'Ø§Ù„Ù…ÙˆØµÙ„ - Ø§Ù„Ø¬Ø§Ù†Ø¨ Ø§Ù„Ø£ÙŠØ³Ø±', en: 'Mosul - East', gov: 'Ù†ÙŠÙ†ÙˆÙ‰', lat: 36.3480, lng: 43.1700 },
  { ar: 'Ø§Ù„Ø­Ù„Ø© - Ø§Ù„Ù…Ø±ÙƒØ²', en: 'Hilla - Center', gov: 'Ø¨Ø§Ø¨Ù„', lat: 32.4830, lng: 44.4330 },
] as const;

const FIRST = ['Ø£Ø­Ù…Ø¯', 'Ù…ØµØ·ÙÙ‰', 'Ø¹Ù„ÙŠ', 'Ø­Ø³ÙŠÙ†', 'Ù…Ø­Ù…Ø¯', 'Ø¹Ù…Ø±', 'ÙŠÙˆØ³Ù', 'ÙƒØ±Ø§Ø±', 'Ø­ÙŠØ¯Ø±', 'Ø²ÙŠØ¯', 'Ø³Ø¬Ø§Ø¯', 'Ù…Ø±ØªØ¶Ù‰', 'Ø¹Ø¨Ø§Ø³', 'ÙŠØ§Ø³Ø±', 'Ø³ÙŠÙ'];
const LAST = ['Ø¹Ù„ÙŠ', 'Ø­Ø³Ù†', 'ÙƒØ§Ø¸Ù…', 'Ø³Ø¹Ø¯', 'Ø§Ù„Ø¬Ø¨ÙˆØ±ÙŠ', 'Ø§Ù„Ø¹Ø¨ÙŠØ¯ÙŠ', 'Ø§Ù„Ø±Ø¨ÙŠØ¹ÙŠ', 'Ø§Ù„Ø³Ø§Ø¹Ø¯ÙŠ', 'Ø§Ù„ØªÙ…ÙŠÙ…ÙŠ', 'Ø§Ù„Ø­Ø³Ù†', 'Ø¬Ø§Ø³Ù…', 'Ø¹Ø¨Ø¯ Ø§Ù„Ù„Ù‡'];
const PREFIX = ['Ø£Ø³ÙˆØ§Ù‚', 'Ù…Ø§Ø±ÙƒØª', 'Ø¨Ù‚Ø§Ù„Ø©', 'Ø³ÙˆØ¨Ø±Ù…Ø§Ø±ÙƒØª', 'Ù…Ø­Ù„Ø§Øª', 'Ù…Ø®Ø§Ø²Ù†', 'Ù…ØªØ¬Ø±'];
const NAMES = ['Ø§Ù„Ù†Ø®ÙŠÙ„', 'Ø§Ù„Ø±Ø§ÙØ¯ÙŠÙ†', 'Ø§Ù„Ø¨Ø±ÙƒØ©', 'Ø¯Ø¬Ù„Ø©', 'Ø§Ù„ÙŠØ§Ø³Ù…ÙŠÙ†', 'Ø§Ù„Ù…Ù„ØªÙ‚Ù‰', 'Ø§Ù„Ù‡Ø¯Ù‰', 'Ø§Ù„ÙØ±Ø§Øª', 'Ø§Ù„Ø³Ù„Ø§Ù…', 'Ø§Ù„Ø£Ù…Ù„', 'Ø§Ù„Ù†ÙˆØ±', 'Ø§Ù„Ø²Ù‡Ø±Ø§Ø¡', 'Ø¨Ø§Ø¨Ù„', 'Ø³ÙˆÙ…Ø±', 'Ø§Ù„ÙƒÙˆØ«Ø±', 'Ø§Ù„Ø±ÙŠØ§Ù†', 'Ø§Ù„ÙˆØ§Ø­Ø©', 'Ø§Ù„Ù…Ø¯ÙŠÙ†Ø©', 'Ø§Ù„Ø¬ÙˆÙ‡Ø±Ø©', 'Ø§Ù„Ø®ÙŠØ±'];
const STREETS = ['Ø´Ø§Ø±Ø¹ Ù¦Ù¢', 'Ø´Ø§Ø±Ø¹ Ø§Ù„Ø±Ø¨ÙŠØ¹ÙŠ', 'Ø´Ø§Ø±Ø¹ ÙÙ„Ø³Ø·ÙŠÙ†', 'Ø´Ø§Ø±Ø¹ Ø§Ù„Ø£Ù…ÙŠØ±Ø§Øª', 'Ø§Ù„Ø³ÙˆÙ‚ Ø§Ù„Ø±Ø¦ÙŠØ³ÙŠ', 'Ø´Ø§Ø±Ø¹ Ø§Ù„Ù…Ø·Ø§Ø±', 'Ø§Ù„Ø´Ø§Ø±Ø¹ Ø§Ù„ØªØ¬Ø§Ø±ÙŠ', 'Ø´Ø§Ø±Ø¹ Ø§Ù„Ø¬Ø§Ù…Ø¹Ø©'];
const SIZES = ['large', 'medium', 'medium', 'small', 'small', 'small'];
const CATEGORIES = ['category_a', 'category_a', 'category_b', 'category_c'];
const ROLES = ['owner', 'owner', 'manager', 'employee'];

const phone = () => `+9647${pick(['7', '8', '9', '5'])}${String(int(0, 99999999)).padStart(8, '0')}`;
const jitter = (c: { lat: number; lng: number }, km: number) => {
  const r = km * Math.sqrt(rnd());
  const a = rnd() * 2 * Math.PI;
  return { lat: c.lat + (r / 111) * Math.cos(a), lng: c.lng + (r / (111 * Math.cos((c.lat * Math.PI) / 180))) * Math.sin(a) };
};
/** Iraq-local wall clock on a given day offset â†’ UTC Date. */
const localTime = (dayOffset: number, h: number, m: number) => {
  const d = new Date();
  d.setUTCHours(0, 0, 0, 0);
  const localMidnightUtc = Date.UTC(d.getUTCFullYear(), d.getUTCMonth(), d.getUTCDate()) - TZ_OFFSET_H * 3600_000;
  return new Date(localMidnightUtc + dayOffset * 86400_000 + (h * 60 + m) * 60_000);
};
const isWorkday = (dayOffset: number) => localTime(dayOffset, 12, 0).getUTCDay() !== 5; // Friday off

async function insertRows(client: pg.Client, table: string, cols: string[], types: string[], rows: unknown[][]) {
  const CHUNK = 5000;
  for (let i = 0; i < rows.length; i += CHUNK) {
    const chunk = rows.slice(i, i + CHUNK);
    const arrays = cols.map((_, ci) => chunk.map((r) => r[ci]));
    // PostGIS types use ':' as their array delimiter, so geography columns travel as text[] and are cast per row.
    const params = types.map((t, ci) => `$${ci + 1}::${t === 'geography' ? 'text' : t}[]`).join(', ');
    const select = cols.map((c, ci) => (types[ci] === 'geography' ? `c${ci}::geography` : `c${ci}`)).join(', ');
    const alias = cols.map((_, ci) => `c${ci}`).join(', ');
    await client.query(`insert into ${table} (${cols.join(', ')}) select ${select} from unnest(${params}) as u(${alias})`, arrays);
  }
}

async function main() {
  if (DEMO_PASSWORD.length < 8) throw new Error('Set DEMO_PASSWORD (8+ chars) in .env â€” it is the password of every demo rep/supervisor.');
  const client = new pg.Client({ connectionString: config.DATABASE_URL });
  await client.connect();
  await client.query('begin');
  try {
    await seed(client);
    await client.query('commit');
  } catch (err) {
    await client.query('rollback');
    throw err;
  } finally {
    await client.end();
  }
  if (!skipped) {
    await analyze();
    console.log(`Done. Demo users: supervisor1-3, rep01-rep30 (password = DEMO_PASSWORD).`);
  }
}

let skipped = false;

async function analyze() {
  const client = new pg.Client({ connectionString: config.DATABASE_URL });
  await client.connect();
  await client.query('analyze');
  await client.end();
}

async function seed(client: pg.Client) {
  const existing = await client.query<{ n: number }>('select count(*)::int as n from stores');
  if ((existing.rows[0]?.n ?? 0) > 0) {
    if (!process.argv.includes('--reset')) {
      console.log('Stores already exist. Re-run with --reset to wipe demo data and regenerate.');
      skipped = true;
      return;
    }
    console.log('Resetting demo dataâ€¦');
    await client.query(`truncate audit_log, processed_ops, tasks, targets, photos, visits, store_contacts, stores,
      location_points, rep_last_location, tracking_events, shifts, user_territories, territories cascade`);
    await client.query(`delete from refresh_tokens where user_id in (select id from users where role <> 'admin')`);
    await client.query(`delete from users where role <> 'admin'`);
  }

  const admin = await client.query<{ id: string }>(`select id from users where role = 'admin' order by created_at limit 1`);
  const adminId = admin.rows[0]?.id;
  if (!adminId) throw new Error('Run migrations first (npm run migrate) so the admin user exists.');
  const pwHash = await hashPassword(DEMO_PASSWORD);
  const now = new Date();

  console.log('Territories, supervisors, repsâ€¦');
  const terr = TERRITORIES.map((t) => ({ ...t, id: uuid() }));
  await insertRows(client, 'territories', ['id', 'name_ar', 'name_en', 'governorate'], ['uuid', 'text', 'text', 'text'],
    terr.map((t) => [t.id, t.ar, t.en, t.gov]));

  const sups = [0, 1, 2].map((i) => ({ id: uuid(), username: `supervisor${i + 1}`, name: `${pick(FIRST)} ${pick(LAST)}` }));
  const reps = Array.from({ length: 30 }, (_, i) => ({
    id: uuid(), username: `rep${String(i + 1).padStart(2, '0')}`, name: `${FIRST[i % FIRST.length]} ${LAST[(i * 7) % LAST.length]}`,
    sup: sups[i % 3]!.id, terr: terr[i % 10]!,
  }));
  await insertRows(client, 'users', ['id', 'username', 'password_hash', 'full_name', 'phone', 'role', 'supervisor_id'],
    ['uuid', 'text', 'text', 'text', 'text', 'text', 'uuid'],
    [
      ...sups.map((s) => [s.id, s.username, pwHash, s.name, phone(), 'supervisor', null]),
      ...reps.map((r) => [r.id, r.username, pwHash, r.name, phone(), 'rep', r.sup]),
    ]);
  await insertRows(client, 'user_territories', ['user_id', 'territory_id'], ['uuid', 'uuid'], reps.map((r) => [r.id, r.terr.id]));
  // Each supervisor's own territories are those of their reps.
  const supTerr = new Set<string>();
  for (const r of reps) supTerr.add(`${r.sup}|${r.terr.id}`);
  await insertRows(client, 'user_territories', ['user_id', 'territory_id'], ['uuid', 'uuid'], [...supTerr].map((k) => k.split('|')));

  console.log(`${STORES} storesâ€¦`);
  const repsByTerr = new Map<string, typeof reps>();
  for (const r of reps) { const l = repsByTerr.get(r.terr.id) ?? []; l.push(r); repsByTerr.set(r.terr.id, l); }
  type S = { id: string; terr: string; rep: string; lat: number; lng: number; name: string; phone: string; created: Date };
  const stores: S[] = [];
  const storeRows: unknown[][] = [];
  const contactRows: unknown[][] = [];
  const photoRows: unknown[][] = [];
  for (let i = 0; i < STORES; i++) {
    const t = terr[i % terr.length]!;
    const rep = pick(repsByTerr.get(t.id)!);
    const dup = i > 100 && rnd() < 0.01 ? stores[int(0, stores.length - 1)] : undefined;
    const sameTerrDup = dup && dup.terr === t.id ? dup : undefined;
    const p = sameTerrDup ? jitter(sameTerrDup, 0.015) : jitter(t, t.gov === 'Ø¨ØºØ¯Ø§Ø¯' ? 3.5 : 6);
    const name = sameTerrDup ? sameTerrDup.name : `${pick(PREFIX)} ${pick(NAMES)}${rnd() < 0.3 ? ` ${int(1, 9)}` : ''}`;
    const created = new Date(now.getTime() - rnd() * 120 * 86400_000);
    const size = pick(SIZES);
    const statusR = rnd();
    const status = created.getTime() > now.getTime() - 7 * 86400_000 ? (statusR < 0.75 ? 'pending' : 'approved') : statusR < 0.85 ? 'approved' : statusR < 0.95 ? 'pending' : 'rejected';
    const s: S = { id: uuid(), terr: t.id, rep: rep.id, lat: p.lat, lng: p.lng, name, phone: sameTerrDup && rnd() < 0.5 ? sameTerrDup.phone : phone(), created };
    stores.push(s);
    storeRows.push([
      s.id, name, t.id, `${t.ar}ØŒ ${pick(STREETS)}`, `SRID=4326;POINT(${p.lng} ${p.lat})`, int(4, 20), size, pick(CATEGORIES),
      size === 'large', rnd() < 0.04, int(1, 5), status, status === 'pending' ? null : adminId, status === 'pending' ? null : new Date(created.getTime() + 86400_000),
      status === 'rejected' ? 'Ø¨ÙŠØ§Ù†Ø§Øª ØºÙŠØ± Ù…ÙƒØªÙ…Ù„Ø©' : null, rep.id, rep.id, rep.id, created, created,
    ]);
    contactRows.push([uuid(), s.id, `${pick(FIRST)} ${pick(LAST)}`, s.phone, pick(ROLES), true, rep.id, rep.id, created, created]);
    if (rnd() < 0.3) contactRows.push([uuid(), s.id, `${pick(FIRST)} ${pick(LAST)}`, phone(), 'employee', false, rep.id, rep.id, created, created]);
    photoRows.push([uuid(), s.id, 'storefront', created, rep.id, created, created]);
    if (rnd() < 0.5) photoRows.push([uuid(), s.id, 'interior', created, rep.id, created, created]);
  }
  await insertRows(client, 'stores',
    ['id', 'name', 'territory_id', 'address', 'location', 'gps_accuracy_m', 'size_code', 'category_code', 'has_warehouse', 'is_benchmark',
      'business_rating', 'status', 'reviewed_by', 'reviewed_at', 'review_note', 'owner_rep_id', 'created_by', 'updated_by', 'created_at', 'updated_at'],
    ['uuid', 'text', 'uuid', 'text', 'geography', 'real', 'text', 'text', 'bool', 'bool', 'int2', 'text', 'uuid', 'timestamptz', 'text', 'uuid', 'uuid', 'uuid', 'timestamptz', 'timestamptz'],
    storeRows);
  await insertRows(client, 'store_contacts',
    ['id', 'store_id', 'full_name', 'phone', 'role_code', 'is_primary', 'created_by', 'updated_by', 'created_at', 'updated_at'],
    ['uuid', 'uuid', 'text', 'text', 'text', 'bool', 'uuid', 'uuid', 'timestamptz', 'timestamptz'], contactRows);
  await insertRows(client, 'photos', ['id', 'store_id', 'kind', 'taken_at', 'created_by', 'created_at', 'updated_at'],
    ['uuid', 'uuid', 'text', 'timestamptz', 'uuid', 'timestamptz', 'timestamptz'], photoRows);

  console.log(`${DAYS} days of shifts, visits and tracksâ€¦`);
  const storesByRepTerr = new Map<string, S[]>();
  for (const s of stores) { const l = storesByRepTerr.get(s.terr) ?? []; l.push(s); storesByRepTerr.set(s.terr, l); }
  const nowMs = now.getTime();
  let visitCount = 0;
  let pointCount = 0;
  for (const rep of reps) {
    const shiftRows: unknown[][] = [];
    const visitRows: unknown[][] = [];
    const pointRows: unknown[][] = [];
    const pool = storesByRepTerr.get(rep.terr.id)!;
    let last: { lat: number; lng: number; at: Date } | null = null;
    for (let d = -DAYS + 1; d <= 0; d++) {
      if (!isWorkday(d)) continue;
      const shiftStart = localTime(d, 8, int(15, 45));
      if (shiftStart.getTime() > nowMs) continue;
      const plannedEnd = localTime(d, 17, int(0, 40));
      const today = d === 0;
      const ended = today ? null : plannedEnd;
      const horizon = Math.min(plannedEnd.getTime(), nowMs);
      const shiftId = uuid();
      shiftRows.push([shiftId, rep.id, shiftStart, ended, shiftStart]);
      // Today: a few reps go quiet to exercise the "signal lost" state.
      const quietFrom = today && rep.username.endsWith('7') ? nowMs - 25 * 60_000 : Infinity;

      let pos = jitter(rep.terr, 2);
      let t = shiftStart.getTime();
      const visitsToday = int(7, 13);
      for (let v = 0; v < visitsToday && t < horizon; v++) {
        const store = pick(pool);
        const travelMin = int(10, 35);
        const steps = travelMin;
        for (let k = 1; k <= steps && t < horizon; k++) {
          t += 60_000;
          if (t >= quietFrom) break;
          const f = k / steps;
          const pt = { lat: pos.lat + (store.lat - pos.lat) * f + (rnd() - 0.5) * 0.0002, lng: pos.lng + (store.lng - pos.lng) * f + (rnd() - 0.5) * 0.0002 };
          pointRows.push([uuid(), rep.id, shiftId, new Date(t), `SRID=4326;POINT(${pt.lng} ${pt.lat})`, int(5, 30), 4 + rnd() * 6, Math.max(5, 100 - Math.floor((t - shiftStart.getTime()) / 600_000))]);
          last = { ...pt, at: new Date(t) };
        }
        if (t >= horizon || t >= quietFrom) break;
        pos = { lat: store.lat, lng: store.lng };
        const checkIn = new Date(t);
        const dur = rnd() < 0.03 ? 260 : int(4, 55);
        const outMs = t + dur * 60_000;
        const open = outMs > nowMs;
        const autoClosed = dur > 240;
        visitRows.push([
          uuid(), store.id, rep.id, checkIn, `SRID=4326;POINT(${store.lng + (rnd() - 0.5) * 0.0004} ${store.lat + (rnd() - 0.5) * 0.0004})`,
          int(4, 15), int(3, 60), open ? null : new Date(autoClosed ? t + 240 * 60_000 : outMs),
          open ? null : `SRID=4326;POINT(${store.lng} ${store.lat})`, open ? null : int(1, 5),
          open ? null : pick(['Ø²ÙŠØ§Ø±Ø© Ø¯ÙˆØ±ÙŠØ©ØŒ Ø§Ù„Ù…Ø§Ù„Ùƒ Ù…ØªØ¹Ø§ÙˆÙ†', 'ØªÙ… ØªØ­Ø¯ÙŠØ« Ù…Ø¹Ù„ÙˆÙ…Ø§Øª Ø§Ù„ØªÙˆØ§ØµÙ„', 'Ø·Ù„Ø¨ Ø²ÙŠØ§Ø±Ø© Ù„Ø§Ø­Ù‚Ø©', 'Ø§Ù„Ù…ØªØ¬Ø± Ù…ØºÙ„Ù‚ Ø¬Ø²Ø¦ÙŠØ§Ù‹', 'ØªÙ… ØªØµÙˆÙŠØ± Ø§Ù„ÙˆØ§Ø¬Ù‡Ø©']),
          autoClosed, checkIn, open ? checkIn : new Date(outMs),
        ]);
        // Stationary heartbeat every 5 minutes during the visit.
        for (let hb = t + 300_000; hb < Math.min(outMs, horizon, quietFrom); hb += 300_000) {
          pointRows.push([uuid(), rep.id, shiftId, new Date(hb), `SRID=4326;POINT(${store.lng} ${store.lat})`, int(5, 20), 0, 80]);
        }
        t = Math.min(outMs, horizon);
      }
    }
    await insertRows(client, 'shifts', ['id', 'rep_id', 'started_at', 'ended_at', 'created_at'], ['uuid', 'uuid', 'timestamptz', 'timestamptz', 'timestamptz'], shiftRows);
    await insertRows(client, 'visits',
      ['id', 'store_id', 'rep_id', 'check_in_at', 'check_in_location', 'check_in_accuracy_m', 'check_in_distance_m', 'check_out_at',
        'check_out_location', 'cooperation_level', 'summary', 'auto_closed', 'created_at', 'updated_at'],
      ['uuid', 'uuid', 'uuid', 'timestamptz', 'geography', 'real', 'real', 'timestamptz', 'geography', 'int2', 'text', 'bool', 'timestamptz', 'timestamptz'],
      visitRows);
    await insertRows(client, 'location_points', ['id', 'rep_id', 'shift_id', 'recorded_at', 'location', 'accuracy_m', 'speed_mps', 'battery_pct'],
      ['uuid', 'uuid', 'uuid', 'timestamptz', 'geography', 'real', 'real', 'int2'], pointRows);
    if (last) {
      await client.query(
        `insert into rep_last_location (rep_id, recorded_at, location, accuracy_m, battery_pct) values ($1, $2, $3::geography, 10, 70)`,
        [rep.id, last.at, `SRID=4326;POINT(${last.lng} ${last.lat})`],
      );
    }
    visitCount += visitRows.length;
    pointCount += pointRows.length;
    process.stdout.write('.');
  }
  console.log(`\n${visitCount} visits, ${pointCount} location points`);

  console.log('Tasks and targetsâ€¦');
  const taskRows: unknown[][] = [];
  const titles = ['ØªØ­Ø¯ÙŠØ« ØµÙˆØ± Ø§Ù„Ù…ØªØ¬Ø±', 'Ø²ÙŠØ§Ø±Ø© Ù…ØªØ§Ø¨Ø¹Ø©', 'Ø§Ù„ØªØ­Ù‚Ù‚ Ù…Ù† Ø¨ÙŠØ§Ù†Ø§Øª Ø§Ù„ØªÙˆØ§ØµÙ„', 'ØªØºØ·ÙŠØ© Ø§Ù„Ù…Ù†Ø·Ù‚Ø©', 'ØªØ­Ø¯ÙŠØ« ØªØµÙ†ÙŠÙ Ø§Ù„Ù…ØªØ¬Ø±'];
  for (const rep of reps) {
    const pool = storesByRepTerr.get(rep.terr.id)!;
    for (let k = 0; k < 12; k++) {
      const store = pick(pool);
      const type = pick(['visit_store', 'visit_store', 'update_store', 'cover_territory'] as const);
      const due = localTime(int(-10, 10), 12, 0).toISOString().slice(0, 10);
      const status = rnd() < 0.55 ? 'open' : rnd() < 0.9 ? 'done' : 'cancelled';
      const created = localTime(int(-20, -1), 9, 0);
      taskRows.push([
        uuid(), type, `${pick(titles)} Â· ${type === 'cover_territory' ? rep.terr.ar : store.name}`, 'ÙŠØ±Ø¬Ù‰ Ø¥Ù†Ø¬Ø§Ø² Ø§Ù„Ù…Ù‡Ù…Ø© ÙˆØªØµÙˆÙŠØ± Ø§Ù„ÙˆØ§Ø¬Ù‡Ø© Ø¨ÙˆØ¶ÙˆØ­.',
        rep.id, rep.sup, type === 'cover_territory' ? null : store.id, type === 'cover_territory' ? rep.terr.id : null,
        pick(['low', 'normal', 'normal', 'high']), due, status, status === 'done' ? localTime(int(-9, 0), 15, 0) : null, created, created,
      ]);
    }
  }
  await insertRows(client, 'tasks',
    ['id', 'type', 'title', 'description', 'assigned_to', 'assigned_by', 'store_id', 'territory_id', 'priority', 'due_date', 'status', 'completed_at', 'created_at', 'updated_at'],
    ['uuid', 'text', 'text', 'text', 'uuid', 'uuid', 'uuid', 'uuid', 'text', 'date', 'text', 'timestamptz', 'timestamptz', 'timestamptz'], taskRows);
  const startOn = localTime(-DAYS, 12, 0).toISOString().slice(0, 10);
  await insertRows(client, 'targets', ['id', 'user_id', 'metric', 'period', 'target_value', 'starts_on', 'created_by', 'created_at', 'updated_at'],
    ['uuid', 'uuid', 'text', 'text', 'int4', 'date', 'uuid', 'timestamptz', 'timestamptz'],
    reps.flatMap((r) => [
      [uuid(), r.id, 'visits', 'daily', 10, startOn, r.sup, now, now],
      [uuid(), r.id, 'new_stores', 'weekly', 15, startOn, r.sup, now, now],
      [uuid(), r.id, 'visits', 'monthly', 240, startOn, r.sup, now, now],
    ]));

}

await main();
