# MRJ

Field-sales management for MRJ: a Windows admin app (Flutter) and its backend (Node + PostgreSQL/PostGIS).
`MRJ_PLAN.md` is the specification. Deviations are logged in `DECISIONS.md`; milestone history is in `PROGRESS.md`.

```
app/      Flutter Windows admin app (Arabic RTL first, English available)
server/   Fastify + Kysely API, SQL migrations, demo seed, tests
ops/      Backup container (nightly pg_dump to object storage)
design/   Figma inventory, reference renders, app screenshots, visual diff notes
```

## Requirements

- Node 26, npm
- PostgreSQL 16 with PostGIS 3 and pg_trgm (or Docker for the full stack)
- Flutter 3.50+ with Windows desktop support, Visual Studio 2022 Build Tools (C++ desktop workload)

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

   Migrating (and every server start) creates the admin user from `ADMIN_USERNAME` / `ADMIN_PASSWORD` if it is missing.
   Demo users (supervisors `supervisor1`…`supervisor3`, reps `rep01`…) all use `DEMO_PASSWORD`.

## Run the full stack with Docker

```powershell
copy .env.example .env      # fill in every change-me
docker compose up -d --build
docker compose exec api node dist/scripts/seed-demo.js   # optional demo data
```

Services: `postgres` (PostGIS), `minio` (RustFS, S3-compatible), `api` (port 8080 on 127.0.0.1), `caddy` (HTTPS for `DOMAIN`), `backup`.

## Tests

```powershell
cd server
npm run typecheck
npm test                    # needs TEST_DATABASE_URL (a separate database; it is truncated)
cd ..\app
flutter analyze
```

## Windows app

```powershell
cd app
flutter pub get
flutter run -d windows                                         # talks to http://localhost:8080
flutter run -d windows --dart-define=API_BASE=https://api.example.com
```

Sign in as `admin` with the password from `server/.env`.
The component gallery is in Settings → Component gallery.

### Build the release and the MSIX

```powershell
powershell -ExecutionPolicy Bypass -File app\tool\build_msix.ps1 -ApiBase https://api.example.com
```

The package is written to `dist/MRJ-Admin.msix`. Without a certificate it is unsigned (publisher `CN=MRJ`) and
installs only with Developer Mode on: `Add-AppxPackage -AllowUnsigned dist\MRJ-Admin.msix`.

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

Upload the new MSIX somewhere reachable, then in Settings → App versions set the Windows *latest* version
and download URL. Raise *minimum* to force older installs to update.

## Deploy

1. Provision a Linux host with Docker, point a DNS record at it.
2. Copy the repository (or just `docker-compose.yml`, `Caddyfile`, `server/`, `ops/`) and create `.env`
   from `.env.example` with strong secrets and `DOMAIN` set. Leave `DEMO_PASSWORD` empty.
3. `docker compose up -d --build`. Caddy obtains the TLS certificate automatically.
4. Build the Windows app with `--dart-define=API_BASE=https://<DOMAIN>`.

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
