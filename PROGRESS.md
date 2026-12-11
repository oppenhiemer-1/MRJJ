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

## Shifts and background tracking (milestone 6, 2026-12-10)
- Server: `POST /shifts/start`, `/shifts/:id/end`, `/locations/batch` (up to 500 points, the rep's own only,
  replays ignored, `rep_last_location` only moves forward) and `/tracking-events`; open shifts end at 23:59
  Baghdad time (job every 5 minutes and after each start). Tracking thresholds are server settings (migration
  002) and appear in Settings → Thresholds. `test/tracking.test.ts`; 61 server tests pass, typecheck clean.
- Phone: shifts, points and tracking events live in local tables (drift schema 2) and upload after photos in
  each sync pass; points are deleted once the server has them and kept 7 days at most. A full-screen disclosure
  precedes the first tracking permission prompt (When In Use, then Always). During a shift the tracker keeps a
  point every 50 m, or every 60 s while moving, a heartbeat every 5 minutes when still, drops fixes worse than
  100 m, and records location off, permission downgrade and mocked location. The shift card warns when the
  route isn't being recorded. Android: foreground service, background location permission, cached engine.
  iOS: background location mode, Always usage text, significant-location-change relaunch, native "Always" prompt.
- `test/tracking_test.dart` covers the sampler, 23:59 auto-end, 7-day pruning, batched upload (500 per request,
  delete after confirm, retry on network errors) and the tracker with a fake GPS. 39 app tests pass; analyze clean.
- Checked against the dev database with a simulated phone (rep29, 40 points over 1.8 km): live position,
  battery, track, distance and events reach the admin endpoints.

### Not done / blocked
- Emulator walk with the real APK skipped for now (decided 2026-12-10): it needs this branch's APK from the
  Android APK workflow (run by hand on the branch). Check then: start a shift, move with `adb emu geo fix`, see the
  track on the Windows map, end the shift, and confirm "Allow all the time" opens the Android setting.
- iOS: the unsigned build check passed on GitHub (run #1 on this branch, commit 4227f3b); background tracking and
  the "Always" prompt still need a real iPhone (TestFlight).

## Manager view on the phone (2026-12-10)
- Plan 11 is in: supervisors and admins signing in on the phone get four read-only tabs, Stores, Map, Reps and Summary (`app/lib/features/manager/`). Reps keep the rep app; the Windows app still refuses reps. The router's phone redirect (`phoneRoleRedirect`) keeps each role in its own tabs.
- Stores: search (debounced), the rep app's chips (all, approved, pending, rejected, benchmark) and pickers (size, category, not visited in N days), 50-row server pages loaded as the list scrolls, count of matching stores. Detail: photo, chips, rating, territory, responsible rep, review note, notes, contacts with call, last visit and history, directions. No edit or check-in.
- Map: server-clustered store pins for the viewport, live rep markers (green on shift, red signal lost, grey off shift), opens on the team's positions or on the rep picked in Reps; store and rep sheets.
- Reps: the team from `/reps/live`, signal lost first, with territory, last seen, battery, visits and stores today; search.
- Summary: new stores, visits, active reps and pending approvals with change against the previous period; reps on shift / signal lost now; top reps; sign out.
- Online-only with a clear offline state (see DECISIONS). No server changes were needed.
- The rep bottom bar became `RepTabBar` and is shared by both shells; new manager widgets are in the gallery.
- Checked against the dev server (supervisor1, rendered at 390x844): every tab loads real data. Note: in the demo seed each supervisor's reps cover all 10 territories, so every supervisor sees all 50,000 stores; team scoping shows in the Reps tab (10 reps each).
- Tests: `test/manager_view_test.dart` (role redirects, phone sign-in for supervisors, Windows still refusing reps, paging and filter restart, failed next page, rep ordering, and one widget test per tab including offline states). 46 app tests pass; analyze is clean.
- Not done: running it on the Android emulator, which needs an APK from GitHub Actions (this branch is not pushed).

## Shifts, tracking and manager view on the emulator (2026-12-10)
- Main after both merges (filters, shifts/tracking, manager view): server typecheck clean, 61 server tests and 61 app tests pass, analyze clean. Migration 002 (tracking) applied to the dev database on restart; local data on the phone survived the schema 1 to 2 upgrade.
- Build 21 (GitHub run #9) on the emulator as rep30: the tracking disclosure shows before the permission prompt, "Allow all the time" opens the Android setting, the shift starts, and with the screen locked and the position moved about 1 km in ~95 m steps, 12 points reached the server and updated the rep's last location. Ending the shift closed it on the server and no point was recorded after it.
- Same build as supervisor3: the four manager tabs load real data; the Reps tab and the rep sheet on the map show rep30's last seen, battery 100% and today's counts (5 visits, 1 store), and Summary ranks rep30 first.
- Fixed: the "·" separator read as an Arabic zero next to Arabic digits ("٥ زيارة · ١ متجر" looked like "١٠ متجر"). All separators are now "•", which Cairo draws as a small square.
- Seen, not changed: on the manager map a rep marker can sit on a store cluster and hide its count; OSM tiles load slowly on a slow line (grey grid until they arrive).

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

## Production deploy and backend completion (2026-12-10)
- Production is live on a DigitalOcean droplet: https://164-90-163-39.sslip.io (API under `/api/v1`, health at `/health`). Five services are healthy: PostgreSQL/PostGIS, the API, RustFS storage, Caddy (Let's Encrypt certificate) and the nightly backup. Admin sign-in works. A nightly backup ran and was restored into a scratch database (restore drill passed). Droplet weekly backups are on. The host has ufw (22, 80, 443), SSH keys only, unattended upgrades and 2 GB swap. The database has the schema, the admin, default settings and lookups, and no business data yet (territories, reps and stores come from the client).
- The release-prep merge (5dc7bec) was deployed; migration 003 applied. MSIX built with `-ApiBase https://164-90-163-39.sslip.io`. Android build #12 on GitHub Actions with the same `server` input succeeded.
- Fixed: photos never loaded in production. `GET /photos/:id` redirected to a presigned URL on the internal storage host. It now streams the file.
- Thumbnails (plan 8): `GET /photos/:id?size=thumb` (see DECISIONS). The admin detail panel's tiles use them; opening a tile loads the full photo.
- First sync sped up. Migration `004_sync_seq_indexes.sql` adds the missing `server_seq` indexes (store_contacts, photos, tasks, targets). Pull now finds the page's last seq from those indexes before building any JSON, so it builds JSON only for the rows it returns (was up to 501 per table, 9 tables). Same pages and rows as before:
  - One rep's first sync on the seeded database (21,031 rows, 43 pages): 17.2 s → 3.3 s, page p50 398 → 71 ms.
  - 50 reps signing in at once (load test, ramp 0): first sync 230 s → 44 s each, page p50 5.9 s → 1.0 s, 0 errors.
- Public privacy policy page at `/privacy` (Arabic, `?lang=en` for English), the same text as the app.
- Caddy serves `/downloads/` from the host for installers.
- Checks: server typecheck clean, 65 server tests pass; `flutter analyze` clean.
- Not done: the phone has no version check (plan 14 says the same check runs on iOS). `app_versions` has rows for `windows` and `ios` only, not `android`.

## Delivery readiness (2026-12-10)
- Phone version check (plan 14): the phone app asks the server for `android` or `ios` on start. Below the minimum it shows a full-screen block with the download button; below the latest it shows a dismissible banner. Windows Settings → App versions has an Android card (migration 005). Tests: `app/test/version_gate_test.dart` (4) and a server API test for all three platforms and the admin-only update.
- Windows portable zip from `build_msix.ps1`: unzipped to a fresh folder, `mrj.exe` starts and opens the MRJ window.
- `docs/handover-ar.md`: Arabic handover for whoever runs the system. It covers the server, where every key and account lives (no secrets), backup and restore, alerts, redeploying, releasing app versions, costs and known limits.
- The backup service now has the AWS variables, so the README restore commands work as written (before, `aws` failed without credentials).
- DigitalOcean alerts set up (see DECISIONS).
- `docs/user-guide-ar.md`: Arabic user guide for reps, supervisors and the admin (install, sign-in, every rep screen, battery settings by phone brand, admin screens, settings limits, releasing versions, common problems, privacy). Written from the ARB strings and the code.
- Android pushes to main now build for the production server, so the APK in `/downloads` needs no server setup on the phone.

## Field fixes before delivery (2026-12-10)
Gaps found while writing the user guide, fixed:
- Visit draft: leaving the visit screen (or the app being killed) no longer loses the report and cooperation score.
- Phone weekly targets count from Saturday, like the server and the Windows dashboard.
- Battery exemption and notification permission are requested (native `mrj/device` methods), as a disclosure step and at shift start.
- Reps see why a store was rejected and can filter rejected stores.
- "Account disabled" at sign-in instead of "session expired".
- Supervisors no longer see user actions the server refuses.
- Top search says "Search stores"; the gallery button is debug-only.
- The phone server window no longer mentions trycloudflare, and the host shows left-to-right.
- Tests: visit draft and auto-close (repository), the disclosure's battery step (3 widget tests), disabled-account login (server).
- Sync triggers stop at sign-out (they kept firing and threw reading the missing rep); regression test in sync_controller_test. Android's tracking notification gets a proper status-bar icon.
- Client decision: iPhone only. iOS build check runs on every push to main that touches the app.

## iPhone release prep (2026-12-10)
- iPhone simulator tour (ios-simulator.yml + integration_test/iphone_tour_test.dart): real app against a seeded local server, full-screen screenshots as an artifact.
- ios-release.yml: tag ios-v* → archive, sign (automatic, API key) and upload to App Store Connect; build number = commit count.
- docs/app-store-ar.md: Apple account to TestFlight steps, store listing, App Privacy answers, review notes, distribution.
- User guide: iPhone install (TestFlight / App Store), iPhone location permission steps and background tips; Android kept as an unused fallback.
- 2026-12-11: the full iPhone simulator tour passed on an Intel Mac (sign-in, first sync, shift start with location, store search, check-in, cooperation and report, check-out, tasks, sync, map); the server log shows every request at 200. Permission prompts now show one language each.
- 2026-12-11: iPhone store directions and the store page location line open Waze (Apple Maps if Waze is missing); the Windows store panel has a WhatsApp button per contact phone, and shows phones as 07XX XXX XXXX.
- 2026-12-11: Windows build 1.0.0 with the WhatsApp button (commit 2b96b4a) replaced MRJ-Admin-windows.zip and MRJ-Admin.msix in /opt/mrj/downloads; the downloaded zip matches the local build.
