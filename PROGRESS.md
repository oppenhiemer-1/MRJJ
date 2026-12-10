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
- `docker compose up` not run here (Docker isn't installed on this machine); the stack was run natively instead.
- MSIX is unsigned (publisher `CN=MRJ`); `app/tool/build_msix.ps1 -Thumbprint/-PfxPath` signs it once a certificate exists.

## Visual verification (2026-12-08)

Smart App Control was turned off by the user, so the release build runs. All screens captured at 1440x900 and
compared with Figma over two passes (`design/DIFF.md`). Bugs found and fixed along the way:
- Demo seed's Arabic was double-encoded, so every name showed as mojibake; fixed and reseeded.
- Duplicate detection took 16+ minutes on 50k stores (CTE self-join skipped the spatial index); now under 1 s.
- Map drew thousands of overlapping pins at street zoom; now always grid-clustered.
- Demo shifts stayed open after the work day, so every rep showed "signal lost" in the evening.
- Numbers inside translated messages used Western digits; bell badge overflowed; modal button order and map/rep-profile
  layout corrected to Figma.
## iPhone rep app, first pass (2026-12-09)

Flutter, same codebase; the phone build runs the rep app (plan 10), Windows previews it with `--rep`.
- Server: `GET /sync/pull` (global `server_seq` cursor, scoped per role, geo as lat/lng) and `POST /sync/push`
  (ordered ops through `applyOp`, rejected ops don't block the rest); `POST /photos/:id/upload`. 54 server tests pass.
- Phone data layer: drift mirror of the synced tables plus an outbox of field-level ops; sync engine pushes, pulls
  (pending local fields win), uploads photos; triggers on start, reconnect, 5 s after writes, every 2 min, and manually.
- Screens from the Stitch export: login, home, stores (list, map), add store (4 steps, autosaved draft, GPS accuracy and
  pin-move limits, duplicate check), store detail with check-in radius, visit (timer, cooperation, report, photos,
  check-out), tasks, sync center.
- `test/rep_screens_shots_test.dart` renders every screen at 390x844 into `build/rep_shots/` for comparison with Stitch.
  17 app tests pass; analyze is clean.

### Not done / blocked
- iOS build and TestFlight need a Mac runner (Codemagic or GitHub Actions) and a paid Apple Developer account.
- Manager view (plan 11), Face ID gate, mocked-location flag and background tracking are later milestones (see DECISIONS).

## iOS release setup (2026-12-09)
- iOS project: bundle ID `iq.mrj.mobile`, iPhone only, portrait, location and camera permission texts in Arabic and English, opaque icon set and dark launch screen.
- `codemagic.yaml`: `ios-check` (analyze, test, unsigned iOS build) and `ios-testflight` (signed build to TestFlight). Not run yet: the repo has no remote, and TestFlight needs a paid Apple Developer account and the server on HTTPS.

## Android and test distribution (2026-12-09)
- Android platform added (permissions, adaptive icon, dark splash, release signing via `key.properties`). Server address can be set on the phone sign-in screen. 19 app tests and 54 server tests pass; analyze and typecheck are clean.
- `.github/workflows/android-apk.yml` builds the signed APK; `ios-check.yml` compiles iOS unsigned. `scripts/ios-testflight.sh` builds and archives on the partner's Mac. `scripts/start-test-server.cmd` exposes the local API through a Cloudflare quick tunnel.
- Guide for the whole flow: `docs/test-release.md`. The Android build first ran on GitHub Actions on 2026-12-10.

## First run on an Android emulator (2026-12-10)
- CI APK builds on GitHub (JDK 21); a separate x86_64 `MRJ-android-emulator` artifact runs on a PC emulator (Android 12 image, WHPX).
- Sign-in through the Cloudflare tunnel works. Found and fixed: the first sync after sign-in never finished on a phone. `ref.read(thresholdsProvider.future)` never completes in Riverpod 3 when nothing watches the provider; sync and store check-in now read thresholds straight from the local DB (`readThresholds`), the add-store screen watches them, and `SyncController.run` always clears its busy state. Regression test: `test/sync_controller_test.dart`.
- The quick tunnel URL died after a few hours ("Tunnel not found"); restarting it gives a new address that testers must enter again.

### Field walk-through on the emulator (rep30, Hilla, 5000 stores)
- Works end to end: sign-in, first sync, store list and phone search, add store (GPS, camera, contact,
  duplicate warning with reason, photo upload), check-in radius, visit with photo and check-out, `visit_store`
  task auto-completes, home numbers and targets, offline check-in/out then sync on reconnect.
- Fixed: the "draft restored" snackbar never went away (Flutter keeps snackbars with an action) and hid the
  Next button; the local DB had no `store_id` indexes, so list, search and detail scanned thousands of rows;
  the search field took focus back (and the keyboard) on returning from a store; leaving the visit screen
  while the check-out GPS fix was pending dropped the check-out silently; the map showed the list's newest
  500 stores (and its search) instead of the stores around the rep. Tests: `test/rep_field_fixes_test.dart`.
- Not built yet: server shifts and background tracking (shift is phone-only), manager view, Face ID gate,
  store filters for size, category and last visit.

## Rep store list filters (2026-12-10)
- Plan 10.3 filters are in: size, category and last visit join the status and benchmark chips on the rep Stores tab (a second chip row; each opens a chip sheet). All filters combine with each other and with the search text; the map's pins are unchanged.
- "Not visited in N days" and "visited in the last N days" take N from the server's `stale_store_days` (live from the synced settings, 30 until the first pull); see DECISIONS.
- Rows already showed days since the last visit ("last visit: N days ago" / "not visited yet").
- Tests: `test/rep_store_filters_test.dart` (every filter alone and combined, search by address and phone, the server setting moving the cut-off, the query plan using the `store_id` indexes, and the pickers on the screen). 32 app tests pass; analyze is clean.

## Release prep: icons, privacy, app lock, load test, README (2026-12-10)
- App icon set for Android (adaptive and legacy, every density) and iOS (every size, opaque): the logo's "MR" and drop mark on #FFF100, generated by `app/tool/make_icons.ps1`. The splash stays the full logo on #231F20, and the Android 12+ system splash shows the mark. Android themes moved to AppCompat.
- Privacy policy screen (Arabic and English): what is collected, who sees it, how long it is kept, the user's choices, security and contact. It is linked from the sign-in screen and the Sync tab. The text is a draft for the client to review (see DECISIONS).
- App lock (plan 10.1): Face ID, fingerprint or passcode on a cold start with a saved session and after `app_lock_minutes` in the background. This is a new server setting (migration `003_app_lock.sql`, default 5) that the admin edits in Settings → Thresholds. It works offline, never blocks a phone with no screen lock, and drops the lock on sign-out. Android uses `FlutterFragmentActivity` and `USE_BIOMETRIC`; iOS has `NSFaceIDUsageDescription`. Tests: `test/app_lock_test.dart` (12 cases: thresholds, live setting change, cancel without a prompt loop, Android PIN screen backgrounding, real lifecycle events in a widget test) and a server sync test for the setting.
- Load test `server/scripts/load-test.ts` (see README). Runs against the seeded test database on this PC (50,000 stores; about 21,000 rows in each rep's first sync), with the API and PostgreSQL on the same machine:
  - 50 reps, a sync every 30 s, 240 s: 0 errors. All 50 first syncs ran at once and each took about 230 s (pull page p50 5.9 s). The server delivered about 9 pages of 500 rows per second in total.
  - 50 reps, a sync every 12 s (the same request rate as 500 reps every 2 minutes, about 4.2 syncs/s), 480 s: 4,130 requests and 0 errors; 2,326 ops pushed, all applied. Steady-state sync (push and pull) p50 64 ms, p90 113 ms, p95 155 ms, p99 1.1 s (the p99 falls while the first syncs were still running). Push p50 23 ms, pull p50 46 ms, sign-in p50 545 ms.
  - The first sync is the bottleneck: each pull page reads up to 501 rows from every mirrored table to return 500. If hundreds of reps sign in together, the first syncs queue for minutes. This is a follow-up, not changed here.
  - The load test showed that behind Caddy every rep would share one sign-in and refresh rate-limit bucket. Fastify now also trusts private proxy addresses, and `LOGIN_RATE_LIMIT` is passed through docker-compose.
- README rewritten: phone builds (APK via GitHub Actions with the `server` input, TestFlight), the MSIX with `-ApiBase` (`--dart-define=API_BASE`), the deploy steps with a `.env` table, icons, the app lock, the privacy URL App Store Connect needs, and the load test.
- Checks: `flutter analyze` clean, 46 app tests pass, server `npm run typecheck` clean, 55 server tests pass. Not verified: the Android and iOS builds (no Android SDK on this PC; CI builds on push to main), and the biometric prompt on a real phone.
