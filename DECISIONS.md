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
- Mocked-location detection is read from the GPS fix but not stored yet (no server column); records aren't flagged until the server gains one.
- Phone app lock (plan 10.1): Face ID, fingerprint or the phone passcode (local_auth, not biometric-only) on every cold start with a saved session and after the app was in the background for `app_lock_minutes`, a new server setting (default 5, 0 = every time, Settings → Thresholds). It reads the synced setting, so it works offline. A phone with no screen lock is never blocked: the plan names no fallback, and blocking would shut reps out.
- Shift start/stop is kept on the phone only until shifts and tracking land (milestone 6).
- Store list chips follow Stitch (all, approved, pending, benchmark); search covers name, address and contact phone. Size, category and last-visited filters are not on the phone yet.
- The rep store map shows plain pins without clustering (a rep sees only their territories).
- Visits open longer than `visit_auto_close_hours` are closed by the phone at its next sync (check-in + limit, `auto_closed = true`).
- A different rep signing in on a phone clears all local tables first.
- The Windows preview picks photos from files, since Windows has no camera API in image_picker; phones use the camera only.
- iOS bundle ID is `iq.mrj.mobile` until the client gives one (plan 15 lists it as client input); iPhone only (`TARGETED_DEVICE_FAMILY = 1`), portrait only.
- iOS builds run on Codemagic (`codemagic.yaml`): an unsigned build check on every push, and a manual signed TestFlight workflow using CLI signing with `--create`. Steps in `docs/ios-release.md`.
- The app icon (iOS and Android) is the logo's "MR" and drop mark on #FFF100, generated by `app/tool/make_icons.ps1` from `assets/brand/logo.png`: no product word, and opaque on iOS. The splash and launch screen stay the full logo on #231F20 (plan 4.4).
- Info.plist sets Arabic as the development region, `ITSAppUsesNonExemptEncryption = false` (HTTPS only), and allows plain HTTP to the local network only, for testing against a dev server.
- The certificate private key lives outside the repo (`Documents\MRJ-keys`) and goes into Codemagic as a secret variable.
- The phone app now targets Android as well as iPhone (same Flutter code, id `iq.mrj.mobile` on both, portrait only). Directions open Apple Maps on iPhone and Google Maps on Android.
- iPhone TestFlight builds are made on the partner's Mac with Xcode automatic signing (`scripts/ios-testflight.sh`); the Codemagic setup was removed. A manual unsigned iOS compile check runs on GitHub's macOS runners.
- Android APKs are built on GitHub Actions, because this PC's connection (about 1 Mbps) makes the 4-5 GB Android SDK impractical. Testers install the APK directly; no Play Store for now.
- The Android release key is a PKCS12 file made with openssl, kept in `Documents\MRJ-keys` and passed to GitHub as repository secrets.
- Build number on both platforms is the git commit count, so every build is higher than the last.
- Test server: the dev API on this PC behind a Cloudflare quick tunnel (`scripts/start-test-server.cmd`). The tunnel address changes on every start, so the phone sign-in screen has a server address setting stored on the device (build default: `API_BASE`).
- Fastify trusts `X-Forwarded-For` from loopback and private addresses only (`loopback,uniquelocal`), so behind the tunnel, and behind Caddy on the Docker network, the login rate limit applies per client, not to every rep at once. The API port is published on 127.0.0.1 only.
- Android allows plain HTTP only to `10.0.2.2` and `localhost` (a dev server reached from the emulator); everything else is HTTPS.
- Rep store map shows the 400 stores nearest the map centre (re-queried as the map moves), not the list's search or filter: a territory holds thousands of stores.
- Rep store list "last visited" filter uses the existing server setting `stale_store_days` (no new setting): "not visited in N days" includes never-visited stores, as the admin's stale filter does; "visited in the last N days" and "never visited" are the other options.
- Rep store list status and benchmark chips now combine with each other and with size, category and last visit (they were mutually exclusive); "All" clears every filter but keeps the search text. Status chips stay approved and pending, as in the Stitch design (no rejected chip).
- Android themes use AppCompat (`Theme.AppCompat.NoActionBar`, `androidx.appcompat` dependency) and `MainActivity` is a `FlutterFragmentActivity`, as local_auth needs; the night-mode styles were removed (the app is always dark).
- The Android 12+ system splash shows the icon mark on #FFF100 over #231F20: that API shows an icon only, not the full logo.
- The privacy policy (Arabic and English, `privacy*` keys in the ARB files) is a neutral draft written from what the app does, with no legal claims. The client must review it and add contact details before release. It already describes shift location tracking (milestone 6).
- The privacy policy screen is pushed on the root navigator from the sign-in footer and the Sync tab, not added as a route, so the router and its sign-in redirect are unchanged.
- The in-app logo (sign-in, lock screen, splash) is the client's full logo, which includes the product word. Plan 14 covers the icon, name and store text; the client should confirm whether review screenshots may show it.
- `server/scripts/load-test.ts` creates its own reps (`loadtest0001…`), deactivates them at the end and leaves the data they pushed, so it runs against a test copy only. The PROGRESS numbers come from the seeded test database on the development PC, not from the production host.
- `LOGIN_RATE_LIMIT` is passed through docker-compose (default 10), so a load-test run from one machine can raise it.
