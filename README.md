# MRJ

Field-sales management for MRJ: a Windows admin app and a phone app for reps (both Flutter, one project), and
their backend (Node + PostgreSQL/PostGIS).
`MRJ_PLAN.md` is the specification. Deviations are logged in `DECISIONS.md`; milestone history is in `PROGRESS.md`.

```
app/      Flutter: Windows admin app and the rep phone app (Android, iPhone). Arabic RTL first, English available
server/   Fastify + Kysely API, SQL migrations, demo seed, load test, tests
ops/      Backup container (nightly pg_dump to object storage)
scripts/  Test server through a Cloudflare tunnel, iPhone TestFlight build (run on a Mac)
docs/     test-release.md: putting test builds on phones (Arabic, step by step)
design/   Figma inventory, reference renders, app screenshots, visual diff notes
.github/  GitHub Actions: signed Android APK, unsigned iOS compile check
```

## Requirements

- Node 26, npm
- PostgreSQL 16 with PostGIS 3 and pg_trgm (or Docker for the full stack)
- Flutter 3.50+ with Windows desktop support, Visual Studio 2022 Build Tools (C++ desktop workload)
- Phone builds: none locally. The Android APK is built on GitHub Actions; the iPhone build needs a Mac with Xcode
  (see `docs/test-release.md`).

## Run the backend locally (native PostgreSQL)

1. Create the role and databases (as the postgres superuser):

   ```sql
   create role mrj login password '...';
   create database mrj owner mrj;
   create database mrj_test owner mrj;
   \c mrj
   create extension postgis; create extension pg_trgm;
   \c mrj_test
   create extension postgis; create extension pg_trgm;
   ```

2. Configure and start:

   ```powershell
   cd server
   copy .env.example .env   # then fill in DATABASE_URL, JWT_SECRET, ADMIN_PASSWORD, DEMO_PASSWORD
   npm ci
   npm run migrate
   npm run seed:demo        # optional: territories, supervisors, reps, ~50k stores, visits, tasks, targets
   npm run dev              # http://localhost:8080
   ```

   Migrating (and every server start) applies new migrations and creates the admin user from
   `ADMIN_USERNAME` / `ADMIN_PASSWORD` if it is missing.
   Demo users (supervisors `supervisor1`…`supervisor3`, reps `rep01`…) all use `DEMO_PASSWORD`.

To try the phone app against this machine, `scripts\start-test-server.cmd` opens a temporary public HTTPS
address through a Cloudflare tunnel (details in `docs/test-release.md`).

## Run the full stack with Docker

```powershell
copy .env.example .env      # fill in every change-me
docker compose up -d --build
docker compose exec api node dist/scripts/seed-demo.js   # optional demo data
```

Services: `postgres` (PostGIS), `minio` (RustFS, S3-compatible), `api` (port 8080 on 127.0.0.1), `caddy` (HTTPS for
`DOMAIN`), `backup`. The API applies migrations when it starts.

## Tests

```powershell
cd server
npm run typecheck
npm test                    # needs TEST_DATABASE_URL (a separate database; it is truncated)
cd ..\app
flutter analyze
flutter test
```

## Windows app

```powershell
cd app
flutter pub get
flutter run -d windows                                         # talks to http://localhost:8080
flutter run -d windows --dart-define=API_BASE=https://api.example.com
```

Sign in as `admin` with the password from `server/.env`.
The component gallery is in Settings → Component gallery. Server thresholds (check-in radius, stale-store days,
app lock time, …) are in Settings → Thresholds.

### Build the release and the MSIX

```powershell
powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com
```

`-ApiBase` is passed to the build as `--dart-define=API_BASE=...`; without it the app talks to
`http://localhost:8080`. The package is written to `dist/MRJ-Admin.msix`. Without a certificate it is unsigned
(publisher `CN=MRJ`) and installs only with Developer Mode on: `Add-AppxPackage -AllowUnsigned dist\MRJ-Admin.msix`.
The script also writes `dist/MRJ-Admin-windows.zip`, a portable copy (with the Visual C++ runtime) that runs
without Developer Mode or installing: unzip and start `mrj.exe`. Unsigned, it shows a SmartScreen warning once.

To sign, pass a code-signing certificate from a trusted CA (Smart App Control ignores self-signed ones):

```powershell
# certificate installed in your Windows certificate store (Certificates - Current User > Personal)
powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com -Thumbprint <SHA1 thumbprint>
# or a .pfx file (prompts for its password)
powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com -PfxPath C:\certs\mrj.pfx
```

This signs every unsigned `.exe`/`.dll` in the release folder, sets the package Publisher to the certificate subject,
packs the MSIX and signs it (timestamped via DigiCert; change with `-TimestampUrl`). `-SkipBuild` reuses the last build.
The signed `app\build\windows\x64\runner\Release\mrj.exe` also runs directly, which `design\capture.ps1` needs.

### Publishing an update

Raise `version` in `app/pubspec.yaml` first: the check compares that version name. Copy the installers to
`/opt/mrj/downloads/` on the server (served at `https://<DOMAIN>/downloads/<file>`), then in Settings → App versions
set the platform's *latest* version and download URL. Raise *minimum* to force older installs to update.
The Windows app and the phone app (Android and iPhone cards) both check on start: below *minimum* they are
blocked with the download button, below *latest* they show a dismissible banner.

## Phone app (reps)

The same Flutter project runs on Android and iPhone (app id `iq.mrj.mobile`). The server address comes from
`--dart-define=API_BASE=...` at build time, and a tester can change it with the **Server** button under the sign-in
form. `docs/test-release.md` walks through every step in Arabic.

### Android APK (GitHub Actions)

1. Once: add the repository secrets `ANDROID_KEYSTORE_BASE64` and `ANDROID_KEYSTORE_PASSWORD` (the release key;
   keep a backup of it, or installed apps can no longer be updated).
2. Pushes to `main` that touch `app/` build for the production server (`PROD_SERVER` at the top of
   `.github/workflows/android-apk.yml`; change it there when the server moves). For another server, Actions →
   **Android APK** → **Run workflow** and put its address in the `server` field.
3. Download the **MRJ-android** artifact: a zip with `MRJ-<version>-<build>.apk` for phones.
   **MRJ-android-emulator** is an x86_64 build for a PC emulator only.

### iPhone (TestFlight)

On a Mac with Xcode and the Apple Developer account: `scripts/ios-testflight.sh https://<DOMAIN>` builds, signs and
uploads to TestFlight (see `docs/test-release.md`). `.github/workflows/ios-check.yml` compiles iOS unsigned to catch
build errors without a Mac.

### Icons and splash

The icon is the "MR" and drop mark from `app/assets/brand/logo.png` on the brand yellow; the splash is the logo on
#231F20. After changing the logo, regenerate every Android and iOS icon and commit the PNGs:

```powershell
powershell -ExecutionPolicy Bypass -File app\tool\make_icons.ps1
```

### App lock

When the rep app comes back after being in the background for `app_lock_minutes` (Settings → Thresholds, default 5;
0 asks every time), and on every cold start with a saved session, it asks for Face ID, fingerprint or the phone's
passcode. It works offline. A phone with no screen lock is not blocked.

### Privacy policy

The privacy policy is a screen in the app, linked from the sign-in screen and from the Sync tab
(text in `app/lib/core/l10n/app_ar.arb` / `app_en.arb`, keys `privacy*`). App Store Connect also asks for a public
privacy policy URL: publish the same text on the client's website and fill in the contact details first.

## Deploy

1. Provision a Linux host with Docker and the Compose plugin. Point a DNS A record for the API domain at it and
   open ports 80 and 443.
2. Copy the repository (or just `docker-compose.yml`, `Caddyfile`, `.env.example`, `server/`, `ops/`) and create
   `.env` from `.env.example`. Never commit it.

   | Variable | Value |
   |---|---|
   | `DOMAIN` | The API domain, e.g. `api.example.com`. Caddy obtains its TLS certificate. |
   | `POSTGRES_PASSWORD` | A long random password. |
   | `JWT_SECRET` | 64 random characters (at least 32). Changing it signs everyone out. |
   | `ADMIN_USERNAME`, `ADMIN_PASSWORD`, `ADMIN_FULL_NAME` | The first admin, created on first start. |
   | `DEMO_PASSWORD` | Leave empty in production (only the demo seed uses it). |
   | `S3_BUCKET`, `S3_ACCESS_KEY`, `S3_SECRET_KEY` | Object storage for photos and backups (secret: 8+ characters). |
   | `CORS_ORIGIN` | `*`, or a comma-separated list of origins. |
   | `LOGIN_RATE_LIMIT` | Sign-ins per minute per client address (default 10; refresh allows 3x). |
   | `BACKUP_HOUR` | Hour of the nightly backup, Asia/Baghdad time (default 2). |

3. `docker compose up -d --build`, then check that every service is healthy and the API answers:

   ```powershell
   docker compose ps
   curl https://<DOMAIN>/health
   ```

4. Sign in to the Windows app as the admin and set up territories, lookups and users.
5. Build the apps against the domain: the MSIX with `build_msix.ps1 -ApiBase https://<DOMAIN>`, the APK with
   `server` = `https://<DOMAIN>`, and the iPhone build with `scripts/ios-testflight.sh https://<DOMAIN>`.

To update the server: pull the new code and run `docker compose up -d --build` again. Migrations run on start.

## Load test

`server/scripts/load-test.ts` simulates reps syncing the way the phone does: sign in, the first full pull, then a
push of field work (new stores with a contact and a photo row, visits with check-in and check-out, edits) and a pull
every `--interval` seconds. It prints p50/p90/p99 latency and errors per request kind.

```powershell
cd server
$env:LOADTEST_ADMIN_PASSWORD = '<admin password of that server>'
npx tsx scripts/load-test.ts --url https://staging.example.com --reps 500 --duration 600 --json results.json
```

Options: `--reps` (500), `--duration` seconds of syncing after the ramp (300), `--interval` seconds between a rep's
syncs (120, as the phone in the foreground), `--ramp` (60), `--page` pull page size (500), `--keep-users`.

The script creates users `loadtest0001…`, deactivates them at the end, and leaves the data they pushed in the
database: **run it against a test copy, never production**. Through Caddy every simulated rep shares the test
machine's address, so set `LOGIN_RATE_LIMIT=1000` in that server's `.env` for the run and put it back afterwards.

## Backup and restore

Nightly at `BACKUP_HOUR` (Asia/Baghdad) the `backup` service uploads a `pg_dump` to
`s3://<S3_BUCKET>/backups/` and deletes dumps older than 14 days.

```powershell
docker compose exec backup /usr/local/bin/backup.sh once          # back up now
docker compose exec backup aws --endpoint-url http://minio:9000 s3 ls s3://mrj/backups/
```

Restore a dump:

```powershell
docker compose exec backup aws --endpoint-url http://minio:9000 s3 cp s3://mrj/backups/<file>.dump /tmp/restore.dump
docker compose stop api
docker compose exec backup pg_restore --clean --if-exists --no-owner -d mrj /tmp/restore.dump
docker compose start api
```
