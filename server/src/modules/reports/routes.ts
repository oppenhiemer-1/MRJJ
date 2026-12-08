import type { FastifyInstance, FastifyReply } from 'fastify';
import { z } from 'zod';
import { teamRepIds, visibleTerritoryIds, type Actor } from '../../lib/actor.js';
import { decodeCursor, encodeCursor, PageQuery } from '../../lib/paging.js';
import { buildWorkbook } from '../stores/export.js';
import { loadSettings } from '../settings/routes.js';
import { targetProgress } from '../targets/progress.js';
import { HEADERS, type Lang } from './headers.js';
import {
  classification, dailySeries, dashboardKpis, repPerformance, staleStores, territoryCoverage, visitDurations,
  type Range, type Scope,
} from './queries.js';
import type { Database } from '../../db/index.js';

const DateStr = z.string().regex(/^\d{4}-\d{2}-\d{2}$/);
const Base = z.object({
  from: DateStr,
  to: DateStr,
  territory_id: z.string().uuid().optional(),
  rep_id: z.string().uuid().optional(),
  format: z.enum(['json', 'xlsx']).default('json'),
  lang: z.enum(['ar', 'en']).default('ar'),
});

type Cell = string | number | Date | null;

async function scopeFor(db: Database, actor: Actor, q: { territory_id?: string; rep_id?: string }): Promise<Scope> {
  const [reps, territories] = await Promise.all([teamRepIds(db, actor), visibleTerritoryIds(db, actor)]);
  const scope: Scope = { reps, territories };
  if (q.territory_id) scope.territoryId = q.territory_id;
  if (q.rep_id) scope.repId = q.rep_id;
  return scope;
}

async function sendXlsx(reply: FastifyReply, name: string, lang: Lang, headers: string[], rows: Cell[][]) {
  const buf = await buildWorkbook(name.slice(0, 30), headers, rows, lang === 'ar');
  return reply
    .header('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet')
    .header('Content-Disposition', `attachment; filename="${name}.xlsx"`)
    .send(buf);
}

const r1 = (n: number | null) => (n === null ? null : Math.round(n * 10) / 10);

function shiftDays(d: string, days: number): string {
  const t = new Date(`${d}T00:00:00Z`);
  t.setUTCDate(t.getUTCDate() + days);
  return t.toISOString().slice(0, 10);
}

export async function reportsRoutes(app: FastifyInstance) {
  const managers = app.auth('supervisor', 'admin');

  app.get('/reports/dashboard', { preHandler: managers }, async (req) => {
    const q = z.object({ from: DateStr, to: DateStr }).parse(req.query);
    const scope = await scopeFor(app.db, req.actor, {});
    const range: Range = { from: q.from, to: q.to };
    const len = Math.round((Date.parse(q.to) - Date.parse(q.from)) / 86400000) + 1;
    const prev: Range = { from: shiftDays(q.from, -len), to: shiftDays(q.from, -1) };
    const [kpis, perf, series, cls] = await Promise.all([
      dashboardKpis(app.db, range, prev, scope),
      repPerformance(app.db, range, scope),
      dailySeries(app.db, range, scope),
      classification(app.db, null, scope),
    ]);
    const bySize = new Map<string, number>();
    const byCategory = new Map<string, number>();
    for (const c of cls) {
      bySize.set(c.size_code, (bySize.get(c.size_code) ?? 0) + c.stores);
      byCategory.set(c.category_code, (byCategory.get(c.category_code) ?? 0) + c.stores);
    }
    return {
      kpis,
      by_size: [...bySize].map(([code, count]) => ({ code, count })),
      by_category: [...byCategory].map(([code, count]) => ({ code, count })),
      visits_per_day: series,
      top_reps: perf.slice(0, 5).map((p) => ({ rep_id: p.rep_id, rep_name: p.rep_name, territory_name: p.territory_name, visits: p.visits })),
    };
  });

  app.get('/reports/rep-performance', { preHandler: managers }, async (req, reply) => {
    const q = Base.parse(req.query);
    const scope = await scopeFor(app.db, req.actor, q);
    const range = { from: q.from, to: q.to };
    const [rows, series, targets] = await Promise.all([
      repPerformance(app.db, range, scope),
      dailySeries(app.db, range, scope),
      targetProgress(app.db, scope.repId ? [scope.repId] : scope.reps, q.to),
    ]);
    for (const r of rows) {
      const t = targets.filter((x) => x.user_id === r.rep_id);
      r.target_pct = t.length ? Math.round((t.reduce((a, x) => a + x.pct, 0) / t.length) * 10) / 10 : null;
    }
    if (q.format === 'xlsx') {
      return sendXlsx(reply, 'rep-performance', q.lang, HEADERS[q.lang].repPerformance, rows.map((r) => [
        r.rep_name, r.territory_name, r.stores_added, r.visits, r1(r.avg_visit_min), r1(r.avg_coop), r1(r.shift_hours), r1(r.distance_km), r.tasks_done, r.target_pct,
      ]));
    }
    return { items: rows, series };
  });

  app.get('/reports/territory-coverage', { preHandler: managers }, async (req, reply) => {
    const q = Base.omit({ from: true, to: true }).extend({ days: z.coerce.number().int().min(1).max(365).default(30) }).parse(req.query);
    const rows = await territoryCoverage(app.db, q.days, await scopeFor(app.db, req.actor, q));
    if (q.format === 'xlsx') {
      return sendXlsx(reply, 'territory-coverage', q.lang, HEADERS[q.lang].coverage, rows.map((r) => [r.territory_name, r.governorate, r.stores, r.visited, r.pct]));
    }
    return { items: rows };
  });

  app.get('/reports/classification', { preHandler: managers }, async (req, reply) => {
    const q = Base.partial({ from: true, to: true }).parse(req.query);
    const range = q.from && q.to ? { from: q.from, to: q.to } : null;
    const rows = await classification(app.db, range, await scopeFor(app.db, req.actor, q));
    if (q.format === 'xlsx') {
      const lookups = await app.db.selectFrom('lookup_options').select(['kind', 'code', 'label_ar', 'label_en']).execute();
      const label = (kind: string, code: string) => {
        const l = lookups.find((x) => x.kind === kind && x.code === code);
        return l ? (q.lang === 'ar' ? l.label_ar : l.label_en) : code;
      };
      return sendXlsx(reply, 'classification', q.lang, HEADERS[q.lang].classification,
        rows.map((r) => [label('store_size', r.size_code), label('store_category', r.category_code), r.stores, r.benchmark, r.with_warehouse]));
    }
    return { items: rows };
  });

  app.get('/reports/visit-durations', { preHandler: managers }, async (req, reply) => {
    const q = Base.parse(req.query);
    const rows = await visitDurations(app.db, { from: q.from, to: q.to }, await scopeFor(app.db, req.actor, q));
    if (q.format === 'xlsx') {
      return sendXlsx(reply, 'visit-durations', q.lang, HEADERS[q.lang].durations, rows.map((r) => [
        r.rep_name, r.visits, r1(r.avg_min), r1(r.median_min), r.under_5, r.m5_15, r.m15_30, r.m30_60, r.over_60, r.auto_closed,
      ]));
    }
    return { items: rows };
  });

  app.get('/reports/stale-stores', { preHandler: managers }, async (req, reply) => {
    const s = await loadSettings(app.db);
    const q = Base.omit({ from: true, to: true }).merge(PageQuery)
      .extend({ days: z.coerce.number().int().min(1).max(3650).default(s['stale_store_days'] ?? 30) }).parse(req.query);
    const scope = await scopeFor(app.db, req.actor, q);
    const parseAfter = (raw: string | undefined) => {
      const c = decodeCursor(raw);
      return c && typeof c.v === 'number' ? { v: c.v, id: c.id } : null;
    };
    if (q.format === 'xlsx') {
      const all: Cell[][] = [];
      let after: { v: number; id: string } | null = null;
      for (;;) {
        const page = await staleStores(app.db, q.days, scope, 500, after);
        const items = page.slice(0, 500);
        for (const r of items) all.push([r.name, r.territory_name, r.rep_name, r.size_code, r.last_visit_at, r.days_since]);
        const last = items[items.length - 1];
        if (page.length <= 500 || !last) break;
        after = { v: (last as { k: number }).k, id: last.id };
      }
      return sendXlsx(reply, 'stale-stores', q.lang, HEADERS[q.lang].stale, all);
    }
    const rows = await staleStores(app.db, q.days, scope, q.limit, parseAfter(q.cursor));
    const items = rows.slice(0, q.limit);
    const last = items[items.length - 1] as ({ k: number; id: string } | undefined);
    return {
      items: items.map(({ k: _k, ...r }) => r),
      next_cursor: rows.length > q.limit && last ? encodeCursor({ v: last.k, id: last.id }) : null,
    };
  });

  app.get('/reports/targets-progress', { preHandler: managers }, async (req, reply) => {
    const q = Base.omit({ from: true }).parse(req.query);
    const scope = await scopeFor(app.db, req.actor, q);
    const rows = await targetProgress(app.db, scope.repId ? [scope.repId] : scope.reps, q.to);
    if (q.format === 'xlsx') {
      const h = HEADERS[q.lang];
      return sendXlsx(reply, 'targets-progress', q.lang, h.targets, rows.map((r) => [
        r.user_name, h.metric[r.metric], h.period[r.period], r.target_value, r.achieved, r.pct, r.period_start, r.period_end,
      ]));
    }
    return { items: rows };
  });
}
