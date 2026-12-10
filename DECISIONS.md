# Decisions

Deviations from, or choices not spelled out in, MRJ_PLAN.md. One line each.

## Data and server
- Field-level LWW uses a `field_ts jsonb` column per syncable row (field → server timestamp) rather than a side table.
- Tunable thresholds (stale days, duplicate radius, similarity, shift limits, etc.) live in a `settings` key/value table, edited from Settings → Thresholds.
- `app_versions` stores platform, latest, minimum and download URL per platform; the client compares latest/minimum to show an update banner or block.
- The demo seed inserts directly (bulk speed for 50k stores) instead of going through applyOp; every runtime write still goes through applyOp.
- Auth bookkeeping (refresh tokens, device binding, last login) writes directly, not through applyOp/audit; user CRUD is audited.
- Map clustering is done server-side (grid clusters per zoom/bbox) so 50k stores never ship to the client.
- Added `GET /reports/dashboard` and `GET /reps/:id/summary` endpoints for the dashboard and rep profile, which the plan's endpoint list doesn't name.
- Supervisors are scoped to the territories of the reps they supervise (plus their own territory).
- Time zone is Asia/Baghdad and weeks start on Saturday for all period and report maths.
- Kysely database types are hand-written (no codegen step against a live DB).
- Lookup `kind` and `code` are immutable after creation; only labels, order and active flag change.
- Duplicate pairs return both store names so the review list needs no extra fetches.
- Store category labels in the seed are placeholders (Arabic/English generic names) until the client supplies the real list.
- `DEMO_PASSWORD` env var sets the password for all demo-seed users; empty in production.
- Admin username is `admin`; its password comes from `ADMIN_PASSWORD` in .env.
- Local development uses a `local` storage driver (files under server/storage); production uses S3.
- Reports export xlsx only; no PDF export.
- Offline sync, photo upload from the field and location ingest are deferred to milestones 5/6 (iOS); server endpoints for them are not exercised by the Windows app.
- Shifts, location points and tracking events are written by their own endpoints (plan 7), not through applyOp: they are append-only tracking data outside pull sync. Shift start and end are audited; points and events are not (volume).
- Shift times from the phone are capped at the server's clock; a repeated end keeps the earlier time, and a new start closes an older open shift of the same rep.
- `/locations/batch` acknowledges but does not store points older than 31 days, more than 10 minutes in the future, or less accurate than `tracking_min_accuracy_m`; the phone drops a batch the server refuses with a 4xx so one bad batch never blocks the rest.
- Tracking thresholds are settings like the others: `tracking_distance_m` 50, `tracking_interval_s` 60, `tracking_heartbeat_minutes` 5, `tracking_keep_days` 7 (migration 002), next to the existing `tracking_min_accuracy_m` 100.

## Infrastructure
- Object storage runs RustFS (S3-compatible) instead of MinIO, because MinIO no longer publishes public images; the compose service keeps the name `minio`.
- The bucket is created by a one-shot `amazon/aws-cli` container; backups use aws-cli + pg_dump 16 (no `mc`, whose downloads are gone).
- Docker is not installed on the dev machine, so local development runs against a native PostgreSQL 16 + PostGIS 3.7 install; compose is provided for deployment.

## Windows app
- Material is imported through the `material_ui` package (Flutter 3.50 split), Cupertino localizations/transitions are dropped (iOS is out of scope).
- No `window_manager` package: the native runner sets a 1440x900 client area and a 1280x720 minimum directly.
- Cairo ships as the variable font file rather than per-weight files.
- Dashboard header shows "review requests" plus period chips instead of Figma's "add store" button (stores are created by reps in the field).
- Rep avatars are initials, since the schema has no rep photos.
- The stores list adds category, last-visit, rep, benchmark and stale filters beyond the Figma filter bar.
- Stores list uses infinite scroll (keyset paging, 200 per page) instead of numbered pages, so 50k rows stay smooth.
- Gallery controls show a toast when pressed, so nothing in it is a dead button.
- Map uses real OpenStreetMap tiles with a dark tile filter instead of the Figma schematic.
- `--route=/path` launch argument opens a screen after sign-in (deep link); the visual capture script uses it.
- The window opens maximized when 1440x900 doesn't fit the work area (e.g. 1080p at 125%) instead of overflowing the screen.
- MSIX is packed with the Windows SDK makeappx (`app/tool/build_msix.ps1`) because the msix package's bundled makeappx fails to start; publisher is `CN=MRJ` and the package is unsigned until a real certificate is supplied.
- Figma reference exports live in `design/figma/assets/` and are not bundled in the app.
- Login rate limit is configurable (`LOGIN_RATE_LIMIT`, default 10/min per IP; refresh 3x), so tests can raise it.
- The demo seed runs in one transaction, so a failed run leaves no partial data.
- Release signing is done by `app/tool/build_msix.ps1` with a cert-store thumbprint or a .pfx (password prompted, never stored); the manifest Publisher is set from the certificate subject at pack time.
- iPhone rep app stays in the Flutter codebase (plan section 2); its layout reference is the Stitch export in `stitch_mrj_iphone_app_design/`, not Figma (client request, 2026-12-09). A native Swift rewrite was considered and dropped.
- Rep screens are developed and visually checked on Windows in a 390x844 window (no Mac here); iOS builds run on a hosted macOS CI and ship through TestFlight.
- One Flutter app, two modes: the phone build runs the rep app, the Windows build runs the admin app; `--rep` previews the rep app on Windows inside a 390x844 frame. Each mode rejects the other role at sign-in (`rep_not_allowed` / `staff_not_allowed`).
- The phone app is rep-only for now; the read-only manager view (plan 11) comes in a later milestone, so supervisors and admins can't sign in on the phone yet.
- Rep numbers use Arabic-Indic digits (`context.n`) like the admin app, although the Stitch frames show Western digits.
- Store name and address sit on add-store step 1 under the map; the Stitch steps have no name field.
- Territory is auto-selected when the rep has one; with several the rep picks it, because the phone has no territory shapes to match the position against.
- "Continue anyway" on a duplicate warning appends the rep's reason to the store notes (no dedicated column yet).
- Mocked locations are flagged on track points (`is_mocked`) and as tracking events; stores and visits are not flagged yet (no server column).
- Face ID / passcode gate on reopen (plan 10.1) is not built yet; the cached session restores offline.
- Shifts are recorded on the phone first (local `shifts` table, the source of truth offline) and uploaded to `/shifts/start` and `/shifts/:id/end` in each sync pass, after photos and before location batches.
- The tracking disclosure is shown the first time the rep starts a shift (where tracking begins), not at first launch; store and visit fixes keep their own foreground prompt. "Not now" leaves the shift off; a denied permission still starts it and the shift card says the route isn't recorded.
- Track sampling reads "standing still" as moving less than the fixes' own accuracy (GPS jitter); the GPS reports every 3 s on Android and continuously on iOS, and the sampler keeps the points.
- Tracking events are recorded once per change (location services off, permission lower than before, first mocked fix), only during a shift. Kinds: `location_off`, `permission_downgraded`, `mock_location`.
- The phone auto-ends a shift at 23:59 device local time (the server does the same in Asia/Baghdad time). Signing out ends the open shift.
- Battery level comes from a small `mrj/device` platform channel: `battery_plus` cannot be added next to geolocator and connectivity_plus (conflicting `dbus` versions).
- "Always" is asked natively through the same channel: geolocator only ever requests "When In Use" on iOS, and Android 11+ needs the background permission requested on its own (it opens the setting).
- Android keeps the Flutter engine cached by the activity, so tracking under the foreground service survives the rep swiping the app away. The Android 13 notification permission is not requested; the foreground service runs without it.
- Store list chips follow Stitch (all, approved, pending, benchmark); search covers name, address and contact phone. Size, category and last-visited filters are not on the phone yet.
- The rep store map shows plain pins without clustering (a rep sees only their territories).
- Visits open longer than `visit_auto_close_hours` are closed by the phone at its next sync (check-in + limit, `auto_closed = true`).
- A different rep signing in on a phone clears all local tables first.
- The Windows preview picks photos from files, since Windows has no camera API in image_picker; phones use the camera only.
- iOS bundle ID is `iq.mrj.mobile` until the client gives one (plan 15 lists it as client input); iPhone only (`TARGETED_DEVICE_FAMILY = 1`), portrait only.
- iOS builds run on Codemagic (`codemagic.yaml`): an unsigned build check on every push, and a manual signed TestFlight workflow using CLI signing with `--create`. Steps in `docs/ios-release.md`.
- The iOS icon is the brand icon flattened onto #231F20, since App Store icons cannot be transparent. The launch screen is the logo on #231F20.
- Info.plist sets Arabic as the development region, `ITSAppUsesNonExemptEncryption = false` (HTTPS only), and allows plain HTTP to the local network only, for testing against a dev server.
- The certificate private key lives outside the repo (`Documents\MRJ-keys`) and goes into Codemagic as a secret variable.
- The phone app now targets Android as well as iPhone (same Flutter code, id `iq.mrj.mobile` on both, portrait only). Directions open Apple Maps on iPhone and Google Maps on Android.
- iPhone TestFlight builds are made on the partner's Mac with Xcode automatic signing (`scripts/ios-testflight.sh`); the Codemagic setup was removed. A manual unsigned iOS compile check runs on GitHub's macOS runners.
- Android APKs are built on GitHub Actions, because this PC's connection (about 1 Mbps) makes the 4-5 GB Android SDK impractical. Testers install the APK directly; no Play Store for now.
- The Android release key is a PKCS12 file made with openssl, kept in `Documents\MRJ-keys` and passed to GitHub as repository secrets.
- Build number on both platforms is the git commit count, so every build is higher than the last.
- Test server: the dev API on this PC behind a Cloudflare quick tunnel (`scripts/start-test-server.cmd`). The tunnel address changes on every start, so the phone sign-in screen has a server address setting stored on the device (build default: `API_BASE`).
- Fastify trusts `X-Forwarded-For` from loopback only, so behind the tunnel the login rate limit applies per tester, not to everyone at once.
- Android allows plain HTTP only to `10.0.2.2` and `localhost` (a dev server reached from the emulator); everything else is HTTPS.
- Rep store map shows the 400 stores nearest the map centre (re-queried as the map moves), not the list's search or filter: a territory holds thousands of stores.
- Rep store list "last visited" filter uses the existing server setting `stale_store_days` (no new setting): "not visited in N days" includes never-visited stores, as the admin's stale filter does; "visited in the last N days" and "never visited" are the other options.
- Rep store list status and benchmark chips now combine with each other and with size, category and last visit (they were mutually exclusive); "All" clears every filter but keeps the search text. Status chips stay approved and pending, as in the Stitch design (no rejected chip).
