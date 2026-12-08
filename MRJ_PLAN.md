# MRJ — Build Plan for Claude Code

Field data-collection app for a distributor's sales reps in Iraq. Reps add retail stores and log visits on iPhone, fully offline. Managers run the data, reps, tasks, targets and reports from a Windows desktop app. One Flutter codebase, one API, one PostgreSQL database.

Read this whole file before writing code. Build in the milestone order in section 15 (Windows admin first, then iPhone). Do not add features that are not listed here.

---

## 1. Scope

**In scope (v1)**
- Rep (iPhone): add stores, contacts, photos, exact map location, classification; check-in / check-out visits; see assigned tasks and targets; continuous location tracking while on shift; full offline operation with background sync.
- Manager on iPhone: read-only view of all stores, map, and live rep positions.
- Admin (Windows): manage stores (review, approve, edit, merge duplicates, export), reps, territories, tasks, targets, reports, live map and daily tracks.

**Out of scope (v1)**: orders, inventory, payments, pricing, product catalog, Android, web dashboard, chat, push notifications.

**Hard requirements**
- No limit on number of reps or stores anywhere in code or schema.
- Every rep action works with no network. Sync completes in seconds when a connection appears.
- Arabic is the primary UI language (RTL). English is the secondary language. All strings go through localization files from the first commit.

---

## 2. Stack

| Layer | Choice |
|---|---|
| Client | Flutter (stable channel), Dart. Targets: `ios`, `windows` |
| State / routing | `flutter_riverpod`, `go_router` |
| Local DB | `drift` over SQLite |
| HTTP | `dio` |
| Maps | `flutter_map` with OpenStreetMap tiles, `flutter_map_marker_cluster` |
| Location | `geolocator` (background updates enabled on iOS) |
| Camera | `image_picker` (camera source only), `flutter_image_compress` |
| Secure storage | `flutter_secure_storage` |
| Backend | Node.js LTS, TypeScript, Fastify, Kysely (typed SQL), Zod validation |
| Database | PostgreSQL 16+ with PostGIS |
| File storage | S3-compatible bucket (MinIO on the same VPS is fine) |
| Deploy | Docker Compose: `api`, `postgres`, `minio`, `caddy` (HTTPS) |

Before adding any package, check its current version and iOS + Windows support on pub.dev / npm. Do not pin versions from memory. If a listed package does not support Windows, pick the maintained equivalent and note it in `DECISIONS.md`.

---

## 3. Repository layout

```
mrj/
  CLAUDE.md               # short pointer to this plan + commands
  MRJ_PLAN.md             # this file
  DECISIONS.md            # log every deviation from this plan, one line each
  docker-compose.yml
  server/
    src/
      index.ts
      config.ts
      db/ (kysely instance, generated types)
      migrations/         # plain .sql, numbered
      modules/ auth, users, territories, stores, visits, photos,
               sync, locations, tasks, targets, reports, app_version
      lib/ (jwt, password, geo, audit, errors)
    test/
  app/
    lib/
      main.dart
      core/ (theme, l10n, router, env, errors)
      data/ (drift db, daos, api client, sync engine, outbox)
      features/
        auth/
        rep/      (home, stores, store_form, visit, tasks, sync_status, shift)
        manager/  (iPhone read-only: stores, map, live reps)
        admin/    (Windows: data grid, map, reps, tasks, targets, reports, settings)
      widgets/    (shared branded components)
    assets/ brand/logo.png, fonts/
```

The logo file supplied by the client goes to `app/assets/brand/logo.png`.

---

## 4. Brand identity

Derived from the client logo: heavy italic block lettering, thick black outlines, yellow and orange fills, white inner strokes. The UI should feel bold, high-contrast and sporty, not soft or corporate.

### 4.1 Color tokens (sampled from the logo)

| Token | Hex | Use |
|---|---|---|
| `ink` | `#231F20` | App background (dark), outlines, all text on yellow/orange |
| `yellow` | `#FFF100` | Primary: main buttons, active tab, FAB, selected states |
| `orange` | `#F6921E` | Accent: progress fills, badges, secondary highlights, Benchmark mark |
| `white` | `#FFFFFF` | Text on ink, card surface in light contexts, inner strokes |
| `ink-2` | `#2E2A2B` | Card surface on dark |
| `ink-3` | `#3D393A` | Dividers, input fill on dark |
| `mute` | `#C9C8C8` | Secondary text on dark |
| `success` | `#2FBF71` | Synced, approved |
| `danger` | `#E5484D` | Errors, rejected, GPS off |

Rules:
- Dark theme is the default and only theme on iPhone. Background `ink`, cards `ink-2`.
- Windows admin uses the same dark shell (sidebar, top bar) with data tables on `ink-2`. Table text is white, header row is yellow text on `ink`.
- Never put white or yellow text on a yellow or orange fill. Text on `yellow` and `orange` is always `ink`.
- Never use yellow as body text on white. Contrast fails.
- Orange is an accent only. No full orange screens.
- The "liquid fill" motif from the logo (yellow top, orange bottom with a wavy split) is the progress indicator style: target progress bars are a yellow track with an orange fill.

### 4.2 Typography
- Arabic and Latin UI: **Cairo** (bundle the font files; do not load from network). Weights 400, 600, 700, 900.
- Headings: Cairo 900. Screen titles in Latin script are uppercase with slight letter spacing, echoing the "SINCE 2016" line.
- Numbers in KPIs: Cairo 900, large, `yellow`.
- Body 15 px on phone, 14 px on Windows. Minimum tap target 48 px.

### 4.3 Shape and components
- Corner radius 14 px on cards, 12 px on buttons and inputs.
- Primary button: `yellow` fill, `ink` text, 2 px `ink` border, plus a hard 0/3 px `ink` shadow offset (no blur) so it reads like the logo's outlined letters. On dark backgrounds the border is `white` at 2 px outside the ink border is not needed; use the hard shadow in `orange` instead.
- Secondary button: transparent, 2 px `yellow` border, `yellow` text.
- Chips for classification: outlined when off, `yellow` fill + `ink` text when on.
- Benchmark store: small `orange` badge with a star icon and the label from the lookup table.
- Status pills: draft (mute), pending (orange), approved (success), rejected (danger).
- Map pins: `ink` body with a 2 px white stroke; inner dot color by size (large = yellow, medium = orange, small = white). Benchmark pins get an orange ring.
- Sync indicator in the app bar: a drop shape (from the logo's dot over the "i"). Yellow = pending items, green = all synced, red = error. Tap opens the sync screen.
- Motion: fast and snappy, 150–200 ms, no bounce.

### 4.4 Logo use
- Splash screen and login: logo centered on `ink`.
- Windows sidebar top: logo at 140 px wide.
- App icon: generate from the logo's "MR" + drop mark on a yellow field with ink outline. Produce all iOS sizes and a Windows `.ico`.
- Do not recolor, stretch or add effects to the logo.

Implement all of the above once in `core/theme/` as a `ThemeData` plus a `BrandTokens` extension, and build shared widgets (`BrandButton`, `BrandCard`, `BrandChip`, `StatusPill`, `SyncDrop`, `LiquidProgress`) before any feature screen.

---

## 5. Roles and permissions

| Capability | rep | supervisor | admin |
|---|---|---|---|
| Add / edit stores in own territories | yes | yes | yes |
| See stores outside own territories | no | team only | all |
| Log visits | yes | yes | yes |
| Approve / reject stores | no | team | all |
| Manage tasks and targets | no | team | all |
| Manage users, territories, lookups | no | no | all |
| Reports and export | no | team | all |
| Live map and tracks | no | team | all |
| Use Windows admin app | no | yes | yes |

A supervisor's "team" is the set of reps whose `supervisor_id` points to them. Enforce every rule on the server. Client-side hiding is cosmetic only.

---

## 6. Database schema (PostgreSQL)

Conventions for every synced table: `id uuid primary key` (generated on the client), `created_at`, `updated_at timestamptz`, `deleted_at timestamptz null` (soft delete), `server_seq bigint not null` (set by trigger from one global sequence on every insert and update; drives delta sync), `created_by`, `updated_by uuid`.

```sql
create extension if not exists postgis;
create extension if not exists pg_trgm;
create sequence global_sync_seq;

-- users
create table users (
  id uuid primary key,
  username text unique not null,
  password_hash text not null,              -- argon2id
  full_name text not null,
  phone text,
  role text not null check (role in ('rep','supervisor','admin')),
  supervisor_id uuid references users(id),
  is_active boolean not null default true,
  bound_device_id text,                     -- one device per rep
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  server_seq bigint not null
);

create table refresh_tokens (
  id uuid primary key, user_id uuid not null references users(id),
  token_hash text not null, device_id text not null,
  expires_at timestamptz not null, revoked_at timestamptz
);

-- territories
create table territories (
  id uuid primary key,
  name_ar text not null, name_en text,
  governorate text not null,
  boundary geography(polygon,4326),         -- optional
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz, server_seq bigint not null
);
create table user_territories (
  user_id uuid references users(id), territory_id uuid references territories(id),
  primary key (user_id, territory_id)
);

-- lookups: all classification labels live here, never hard-coded in the client
create table lookup_options (
  id uuid primary key,
  kind text not null check (kind in ('store_size','store_category','contact_role')),
  code text not null,                       -- stable key: 'large','medium','small', ...
  label_ar text not null, label_en text not null,
  hint_ar text, hint_en text,
  sort_order int not null default 0,
  is_active boolean not null default true,
  updated_at timestamptz not null default now(),
  server_seq bigint not null,
  unique (kind, code)
);

-- stores
create table stores (
  id uuid primary key,
  name text not null,
  territory_id uuid not null references territories(id),
  address text,
  location geography(point,4326) not null,
  gps_accuracy_m real,
  location_adjusted_manually boolean not null default false,
  size_code text not null,                  -- lookup store_size
  category_code text not null,              -- lookup store_category
  has_warehouse boolean not null default false,
  is_benchmark boolean not null default false,
  business_rating smallint check (business_rating between 1 and 5),
  notes text,
  status text not null default 'pending'
    check (status in ('pending','approved','rejected')),
  reviewed_by uuid references users(id), reviewed_at timestamptz, review_note text,
  merged_into uuid references stores(id),
  owner_rep_id uuid not null references users(id),
  created_by uuid not null, updated_by uuid not null,
  created_at timestamptz not null, updated_at timestamptz not null,
  deleted_at timestamptz, server_seq bigint not null
);
create index on stores using gist (location);
create index on stores (territory_id);
create index on stores (server_seq);
create index on stores using gin (name gin_trgm_ops);

-- contacts (many per store)
create table store_contacts (
  id uuid primary key,
  store_id uuid not null references stores(id),
  full_name text not null,
  phone text not null,                      -- normalized to +9647XXXXXXXXX
  role_code text not null,                  -- lookup contact_role
  is_primary boolean not null default false,
  created_by uuid not null, updated_by uuid not null,
  created_at timestamptz not null, updated_at timestamptz not null,
  deleted_at timestamptz, server_seq bigint not null
);
create index on store_contacts (phone);
create index on store_contacts (store_id);

-- visits
create table visits (
  id uuid primary key,
  store_id uuid not null references stores(id),
  rep_id uuid not null references users(id),
  check_in_at timestamptz not null,
  check_in_location geography(point,4326) not null,
  check_in_accuracy_m real,
  check_in_distance_m real,                 -- distance from store pin
  check_out_at timestamptz,
  check_out_location geography(point,4326),
  cooperation_level smallint check (cooperation_level between 1 and 5),
  summary text,
  auto_closed boolean not null default false,
  created_at timestamptz not null, updated_at timestamptz not null,
  deleted_at timestamptz, server_seq bigint not null
);
create index on visits (store_id, check_in_at desc);
create index on visits (rep_id, check_in_at desc);
create index on visits (server_seq);

-- photos (metadata syncs; binary uploads separately)
create table photos (
  id uuid primary key,
  store_id uuid not null references stores(id),
  visit_id uuid references visits(id),
  kind text not null check (kind in ('storefront','interior','other')),
  storage_key text,                         -- null until binary uploaded
  width int, height int, bytes int,
  taken_at timestamptz not null,
  taken_location geography(point,4326),
  created_by uuid not null,
  created_at timestamptz not null, updated_at timestamptz not null,
  deleted_at timestamptz, server_seq bigint not null
);

-- tasks
create table tasks (
  id uuid primary key,
  type text not null check (type in ('visit_store','cover_territory','update_store')),
  title text not null, description text,
  assigned_to uuid not null references users(id),
  assigned_by uuid not null references users(id),
  store_id uuid references stores(id),
  territory_id uuid references territories(id),
  priority text not null default 'normal' check (priority in ('low','normal','high')),
  due_date date,
  status text not null default 'open' check (status in ('open','done','cancelled')),
  completed_at timestamptz, completed_visit_id uuid references visits(id),
  created_at timestamptz not null, updated_at timestamptz not null,
  deleted_at timestamptz, server_seq bigint not null
);
create index on tasks (assigned_to, status);

-- targets
create table targets (
  id uuid primary key,
  user_id uuid not null references users(id),
  metric text not null check (metric in ('new_stores','visits')),
  period text not null check (period in ('daily','weekly','monthly')),
  target_value int not null check (target_value > 0),
  starts_on date not null, ends_on date,
  created_by uuid not null,
  created_at timestamptz not null, updated_at timestamptz not null,
  deleted_at timestamptz, server_seq bigint not null
);

-- shifts and location tracking (append-only, not part of pull sync)
create table shifts (
  id uuid primary key,
  rep_id uuid not null references users(id),
  started_at timestamptz not null, ended_at timestamptz,
  created_at timestamptz not null default now()
);
create table location_points (
  id uuid not null,
  rep_id uuid not null,
  shift_id uuid,
  recorded_at timestamptz not null,
  location geography(point,4326) not null,
  accuracy_m real, speed_mps real, battery_pct smallint,
  is_mocked boolean not null default false,
  primary key (id, recorded_at)
) partition by range (recorded_at);          -- one partition per month, auto-created
create index on location_points (rep_id, recorded_at desc);

create table rep_last_location (
  rep_id uuid primary key references users(id),
  recorded_at timestamptz not null,
  location geography(point,4326) not null,
  accuracy_m real, battery_pct smallint
);
create table tracking_events (               -- gps off, permission revoked, mock detected
  id uuid primary key, rep_id uuid not null,
  kind text not null, occurred_at timestamptz not null, detail jsonb
);

-- audit and idempotency
create table audit_log (
  id bigserial primary key,
  table_name text not null, row_id uuid not null,
  action text not null,                      -- insert / update / delete / approve / merge
  changed jsonb not null,                    -- {field: {old, new}}
  actor_id uuid not null, at timestamptz not null default now()
);
create index on audit_log (table_name, row_id);

create table processed_ops (
  op_id uuid primary key, user_id uuid not null,
  processed_at timestamptz not null default now(), result jsonb
);

create table app_versions (
  platform text primary key check (platform in ('ios','windows')),
  latest text not null, min_supported text not null,
  download_url text, notes text
);
```

Add the `server_seq` trigger to every synced table. Seed `lookup_options` in a migration: sizes `large` / `medium` / `small` with hints (large = has warehouse, medium = big without warehouse, small = regular); the three store categories supplied by the client; contact roles `owner` / `manager` / `employee`. Category labels are data, not code. Seed one admin user from environment variables.

---

## 7. API

Base path `/api/v1`. JSON. Auth by `Authorization: Bearer <access JWT>` (15 min) plus rotating refresh token (30 days). All timestamps ISO-8601 UTC. Errors: `{ "error": { "code": "...", "message": "..." } }`.

```
POST   /auth/login            {username, password, device_id}  -> tokens + user
POST   /auth/refresh
POST   /auth/logout

GET    /sync/pull?since=<seq>&limit=500      -> changed rows per table, next_seq, has_more
POST   /sync/push             {ops:[...]}    -> per-op result
POST   /photos/:id/upload     multipart, resumable by Content-Range
GET    /photos/:id            signed redirect

POST   /shifts/start   POST /shifts/:id/end
POST   /locations/batch       {points:[...]} up to 500
POST   /tracking-events

GET    /app/version?platform=ios|windows

# supervisor / admin
GET    /stores?filters&page          POST /stores/:id/approve   POST /stores/:id/reject
POST   /stores/:id/merge {into}      GET  /stores/duplicates
GET    /stores/export.xlsx?filters
CRUD   /users   /territories   /lookups   /tasks   /targets
POST   /users/:id/unbind-device      POST /users/:id/deactivate
GET    /reps/live                    GET  /reps/:id/track?date=YYYY-MM-DD
GET    /reports/rep-performance      /reports/territory-coverage
GET    /reports/classification       /reports/visit-durations
GET    /reports/stale-stores?days=N  /reports/targets-progress
```

Every list endpoint is paginated (keyset, not offset). No endpoint returns an unbounded set.

---

## 8. Offline sync protocol

This is the highest-risk part. Build and test it before any polish.

**Local model.** Drift mirrors the synced tables. Every local write happens in one transaction that (a) updates the row and (b) appends an op to the `outbox` table. The UI reads only from the local DB. Nothing in the rep flow awaits the network.

**Op shape.**
```json
{ "op_id": "uuid", "table": "stores", "row_id": "uuid",
  "action": "upsert|delete", "fields": { "name": "...", "size_code": "large" },
  "client_updated_at": "2026-12-08T10:00:00Z" }
```
`fields` holds only the fields that changed. This gives field-level merge for free.

**Push.** Send ops in creation order, 100 per request. The server processes each op in its own transaction: if `op_id` exists in `processed_ops`, return the stored result (idempotent); otherwise validate permissions, apply the patch, write `audit_log`, bump `server_seq`, record the op. Conflict rule: for each field, the write with the later `client_updated_at` wins; ties go to the server value. Admin-only fields (`status`, `reviewed_*`, `merged_into`) are ignored when sent by a rep. Parent rows are processed before children (stores, then contacts, visits, photos). A rejected op returns a reason and is shown on the sync screen; it never blocks the ops behind it.

**Pull.** `since` is the last `server_seq` the device stored. The server returns rows the user may see with `server_seq > since`, ordered, capped at `limit`, plus `next_seq` and `has_more`. The client applies rows in a transaction, skips any field that has a pending outbox op, then stores `next_seq`. Soft-deleted and out-of-scope rows arrive as tombstones.

**Scope.** Reps pull stores, contacts, visits and photos metadata for their territories only, plus their own tasks and targets, plus all lookups. Managers on iPhone pull store rows on demand by map viewport and search, not the full set.

**Photos.** Compress on capture to max 1600 px long edge, JPEG quality 75 (target about 300 KB). Metadata row goes through the normal outbox. Binary upload is a separate queue that runs after the data push, on any network, resumable, three files in parallel. Thumbnails are generated server-side.

**Triggers.** Run sync on app start, on connectivity regained, after any local write (debounced 5 s), every 2 minutes in foreground, on iOS background refresh, and on manual tap. Order: push data, pull data, upload photos, upload location batches.

**Tests required.** Unit tests for merge rules. An integration test that creates 200 stores offline on two simulated devices, edits the same store on both, syncs in both orders, and asserts both devices and the server converge to the same state with nothing lost or duplicated. A test that replays the same push three times and asserts no duplicates.

---

## 9. Location tracking

- Tracking runs only between "Start shift" and "End shift". Outside a shift, no location is collected.
- First run shows a full-screen disclosure explaining what is tracked, when, and who sees it, before the iOS permission prompt. Request "When In Use" first, then "Always".
- iOS config: `UIBackgroundModes: location`, `NSLocationWhenInUseUsageDescription`, `NSLocationAlwaysAndWhenInUseUsageDescription` with clear text; `allowsBackgroundLocationUpdates = true`, `pausesLocationUpdatesAutomatically = false`, activity type other-navigation, background indicator on.
- Sampling: a point every 50 m of movement or every 60 s, whichever comes first; drop points with accuracy worse than 100 m; when stationary, one heartbeat every 5 minutes. Also register significant-location-change so tracking resumes if iOS kills the app.
- Points are written to a local table and uploaded in batches of up to 500. Delete local points after the server confirms. Keep at most 7 days locally.
- Record a `tracking_event` when location services are turned off, permission is downgraded, or a mocked location is detected. The admin live map shows the rep as "signal lost" after 10 minutes with no point during an open shift.
- A shift still open at 23:59 local time is auto-ended.
- Visit check-in and store creation take their own fresh high-accuracy fix; they do not reuse tracking points.

---

## 10. iPhone app — rep

Bottom navigation: Home, Stores, Tasks, Sync. Persistent shift toggle in the Home header.

1. **Login.** Username and password. Binds the device on first login. Works offline afterwards with the cached session; Face ID / passcode gate on reopen.
2. **Home.** Shift start/stop. Today's numbers (stores added, visits). Target progress with `LiquidProgress`. Today's tasks. Sync drop.
3. **Stores.** List and map toggle. Search by name or phone. Filters: size, category, benchmark, status, last visited. Each row shows name, area, size chip, benchmark badge, status pill, days since last visit.
4. **Store form (add / edit).** Four steps with a progress header:
   - *Location*: live GPS fix with accuracy readout, map with a draggable pin, territory auto-selected from position, address text.
   - *Photos*: storefront required, interior optional. Camera only.
   - *Contacts*: at least one; name, phone, role. Mark one primary.
   - *Classification*: size (the form asks "has warehouse?" first; yes sets `large`, no lets the rep pick medium or small), category, benchmark toggle, business rating 1–5, notes.
   Draft is autosaved locally at every step. Save writes the store as `pending`.
5. **Store detail.** Header with photo, chips and status. Contacts with tap-to-call. Last visit summary card (date, rep, duration, cooperation level, summary). Visit history. Big yellow "Check in" button.
6. **Visit.** Check-in captures time and position and shows distance from the store pin. Running timer. Form: cooperation level 1–5, summary text, optional photos. Check-out captures time and position. One open visit per rep at a time.
7. **Tasks.** Open and done. Tapping a store task opens that store. A `visit_store` task completes automatically when a visit to that store is checked out.
8. **Sync.** Pending counts by type, last successful sync time, failed items with reasons and retry, manual "Sync now".

## 11. iPhone app — manager (read-only)

Shown instead of the rep tabs when the role is supervisor or admin. Tabs: Stores (search, filters, detail, no edit), Map (all stores, clustered, plus live rep positions), Reps (list with today's counts and last seen), Summary (headline KPIs).

## 12. Windows app — admin

Left sidebar with the logo, then: Dashboard, Stores, Map, Reps, Tasks, Targets, Reports, Settings. Minimum window 1280×720. Requires a connection; no offline mode on Windows.

- **Dashboard.** KPIs for today / week / month: new stores, visits, active reps, pending approvals. Charts: stores by size and by category, visits per day, top reps.
- **Stores.** Virtualized data grid with server-side paging, sorting and filtering across every field. Side panel with full detail, photos, contacts, visit history and audit trail. Actions: edit, approve, reject with note, bulk approve, reassign rep or territory, merge duplicates, export current filter to `.xlsx`.
- **Duplicates.** Queue of suspected pairs (same normalized phone, or within 30 m with name similarity above 0.6). Side-by-side compare, pick surviving values per field, merge. Merge re-points contacts, visits and photos and sets `merged_into`.
- **Map.** All stores with the pin rules from section 4.3, clustered. Filters match the grid. Layer toggle for live rep positions. Select a rep and a date to draw that day's track with visit markers and timestamps.
- **Reps.** Create, edit, deactivate, reset password, unbind device, assign territories and supervisor. Per-rep page: today's shift, track, visits, tasks, target progress.
- **Tasks.** Create for one rep or many. Fields per section 6. Views: table and by-rep board. Overdue highlighted.
- **Targets.** Set per rep or apply to many. Shows achieved versus target for the current period.
- **Reports.** Rep performance (stores added, visits, average visit duration, average cooperation level, shift hours, distance travelled); territory coverage (stores, visited in last 30 days, percent); classification distribution; visit durations; stale stores (not visited in N days); targets progress. Each report has a date range, filters, on-screen table and chart, and `.xlsx` export.
- **Settings.** Territories, lookup options (labels and order), app versions, tracking and validation thresholds.

---

## 13. Data quality rules

Enforced on the client for fast feedback and again on the server.

- Phone: accept `07XXXXXXXXX` or `+9647XXXXXXXXX`, store normalized as `+9647XXXXXXXXX`. Reject anything else.
- Store save requires a GPS fix with accuracy of 25 m or better. If the rep drags the pin, set `location_adjusted_manually` and cap the move at 150 m from the fix.
- Duplicate warning at save time: a local check for the same phone or a store within 30 m. The rep can open the existing store or continue with a reason.
- Check-in is allowed only within 100 m of the store pin. Outside that, the visit is blocked offline with a clear message. The distance is stored.
- Photos come from the camera only, stamped with time and position.
- Required: store name, location, storefront photo, one contact, size, category.
- A visit open longer than 4 hours is auto-closed and flagged.
- Detect mocked locations and flag the record; do not block.
- Thresholds (25, 30, 100, 150 m; 4 h) are server settings delivered through sync, not constants.

---

## 14. Distribution, security, operations

**App Store.** The app is an internal field-data tool with login only and no public sign-up. Keep the binary, app name ("MRJ"), icon, description and screenshots free of any product-category wording; classification labels come from the server at runtime. Provide a review account that loads neutral demo data. Include an in-app privacy policy link and the tracking disclosure screen. Request unlisted distribution. Ship to testers through TestFlight first.

**Windows.** Build an MSIX (or a zipped release folder as fallback) for manual sharing. On launch the app calls `/app/version`; below `min_supported` it blocks with a download link, below `latest` it shows a dismissible banner. The same check runs on iOS.

**Security.** Argon2id password hashes. Short-lived JWT plus rotating refresh tokens stored in the secure enclave / Windows credential store. One bound device per rep; admin can unbind. HTTPS only. Rate limit login. Every write goes to `audit_log`. Server validates every permission and every field with Zod. No secrets in the repo; use `.env` with a committed `.env.example`.

**Operations.** Docker Compose with health checks. Nightly `pg_dump` to the bucket with 14-day retention, and a documented restore command. A monthly job creates the next `location_points` partition. Structured JSON logs.

---

## 15. Milestones

Build order is **Windows admin first, then iPhone**. Finish each milestone, run its checks, and commit before starting the next. If time runs short, cut from milestone 3 (advanced reports), never from milestones 5 or 6.

Because the admin app is built before any rep can collect data, two rules apply from day one:
- All server writes to synced tables go through one service, `applyOp(op, actor)` (validation, permissions, field patch, audit, `server_seq`). Admin REST endpoints call it now; `/sync/push` will call the same function in milestone 5. Do not write a second write path.
- A seed script (`server/scripts/seed-demo.ts`) generates realistic demo data: 10 territories across Iraqi governorates, 30 reps, 50,000 stores with contacts and photos placeholders, 90 days of visits, shifts and location tracks. The admin app is developed and tested against this data.

1. **Foundation.** Repo, Docker Compose, migrations and seeds, auth, users, territories, lookups, `applyOp`, demo seed script. Flutter project with theme, brand widgets, localization (ar, en), router, login. Windows target only for now, but keep all code platform-neutral unless it is under `features/admin/`.
   *Check:* log in as the seeded admin on Windows; brand widgets gallery screen matches section 4.
2. **Windows admin, data.** App shell (sidebar, top bar), dashboard, stores grid with server-side paging and filters, detail panel, edit, approve / reject, duplicates and merge, export, reps management, territories and lookups settings, map with store pins, live rep layer and daily tracks (reading seeded data).
   *Check:* grid stays responsive with 50,000 seeded stores; approve, merge and export work end to end.
3. **Windows admin, management.** Tasks, targets, all reports with `.xlsx` export, version check, MSIX build.
   *Check:* each report exports; a task created here is returned by the API for its rep; the MSIX installs on a clean Windows machine.
4. **iPhone rep core, offline.** Enable the iOS target. Drift schema, outbox, store form, contacts, camera, GPS, store list, map and detail. No network calls yet.
   *Check:* in airplane mode, add 20 stores with photos, restart the app, all are present.
5. **Sync.** Push, pull, photo upload, sync screen, all triggers, and the tests in section 8.
   *Check:* convergence test passes; a store added offline on the phone appears in the Windows grid within 5 s of reconnecting.
6. **Visits and tracking.** Check-in / check-out, shifts, background location, batches, tracking events, tasks and targets on the phone.
   *Check:* a 30-minute walk with the screen locked shows as a continuous track on the Windows map; a `visit_store` task auto-completes on check-out.
7. **Manager iPhone view and release.** Read-only manager tabs, app icon set, splash, privacy policy screen, TestFlight build, load-test script (500 simulated reps syncing), backup and restore drill, `README.md` with setup and deploy steps.

---

## 16. Working rules for Claude Code

- Ask before changing the stack, schema conventions or sync protocol. Log any approved change in `DECISIONS.md`.
- Server code is strict TypeScript, no `any`. Dart code passes `flutter analyze` with zero warnings.
- Write tests for sync, merge rules, permissions, phone normalization and geo checks. Run the full test suite before each commit.
- No hard-coded user-facing strings, colors or thresholds. Strings go to `l10n`, colors to `BrandTokens`, thresholds to server settings.
- All UI must render correctly in RTL. Test every screen in Arabic first.
- Keep functions small and modules flat. Prefer the simplest thing that satisfies this plan.

## 17. Inputs needed from the project owner

Server domain and VPS access, S3 / MinIO credentials, Apple team ID and bundle identifier, initial admin username and password, list of territories by governorate, final Arabic and English labels for the three store categories, privacy policy text or URL, and the logo source file.
