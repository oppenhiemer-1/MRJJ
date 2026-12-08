# Progress

## Milestones 1–3: Windows admin app + backend (2026-12-08)

The repository was initialised after all three milestones were built, so M1–M3 land as a single commit.
Each milestone's acceptance checks were run against that commit.

### M1: foundation
- docker-compose (PostGIS 16, RustFS object storage, API, Caddy, nightly backup), SQL migration, settings and
  lookups seed, admin bootstrap from .env.
- Auth: argon2id, JWT access + rotating refresh tokens with reuse detection, rep device binding, rate-limited login.
- Users, territories, lookups, settings APIs; every write through applyOp (field-level LWW + audit).
- Demo seed: 3 territories' worth of regions, 3 supervisors, 30 reps, 50,000 stores, 90 days of shifts/visits/tracks
  (19.7k visits, 570k location points), tasks and targets; runs in ~50 s in one transaction.
- Flutter theme (plan section 4 tokens, Cairo, dark, RTL), shared components, component gallery, splash and login.

### M2: admin core
- Shell (sidebar, top bar, update banner), dashboard (KPIs, size donut, category bars, visits line, top reps).
- Stores grid: filters, sorting, keyset paging, bulk approve, detail panel (photos, info, visits, audit),
  edit, approve/reject, xlsx export; duplicates review with field-by-field merge.
- Reps list and profile, user create/edit/deactivate/unbind/reset; territories, lookups, versions, thresholds settings.
- Live map: server-side clustered store pins, live reps (15 s poll), daily track and visit stops, rep list.

### M3: operations
- Tasks (board per rep and table, filters, create/complete/cancel/reopen/delete), targets with progress.
- Six reports (rep performance, territory coverage, classification, visit durations, stale stores, target
  progress) with charts, tables, totals and xlsx export.
- Version check (update banner / blocking screen), MSIX packaging (`dist/MRJ-Admin.msix`).

### Checks run
- Server: `npm run typecheck` clean; `npm test` 49/49 passing (unit: phone normalisation, LWW, restricted fields,
  geo, trigram similarity, cursors; API: auth, permissions, territory scoping, audit, duplicate detection,
  merge rules, report queries, xlsx export).
- App: `flutter analyze` no issues; `flutter build windows --release` succeeds; MSIX packed.
- Backend runs locally against PostgreSQL 16 + PostGIS 3.7 with the demo seed.

### Not done / blocked
- Visual verification captures and compare passes (`design/actual/`, `design/DIFF.md` pass log): Smart App Control
  on the dev machine blocks the unsigned release build from launching. The capture script is ready.
- Release-build login and per-section smoke test: blocked by the same issue.
- `docker compose up` not run here (Docker isn't installed on this machine); the stack was run natively instead.
- MSIX is unsigned (publisher `CN=MRJ`); needs a code-signing certificate for normal installs.
