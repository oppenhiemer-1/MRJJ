# MRJ — working notes

- `MRJ_PLAN.md` is the spec. Log every deviation as one line in `DECISIONS.md`; append milestone notes to `PROGRESS.md`.
- Figma file `uCYFAlWrDpkYObDluM0zzg` is the layout reference; plan section 4 wins on colours/fonts (#231F20, #FFF100, #F6921E, #FFFFFF, Cairo, dark, RTL).

## Server (`server/`)
- Fastify 5 + Kysely (raw `sql`) + Zod 4. Strict TS. Every route: Zod-validated input and a permission check.
- All data writes go through `modules/sync/applyOp.ts` (field-level LWW via `field_ts`, audit row per change). Only the seed and auth bookkeeping write directly.
- Migrations are numbered SQL files in `src/migrations`; `npm run migrate` applies them and ensures the admin user.
- Tests: `npm test` needs `TEST_DATABASE_URL` (database is truncated). `npm run typecheck` must be clean.

## App (`app/`)
- Flutter Windows; Material via `package:material_ui/material_ui.dart`. Riverpod 3, go_router, dio.
- No hard-coded strings (ARB in `lib/core/l10n`, Arabic is the template), colours (`BrandTokens`) or thresholds (server `settings`).
- Shared widgets in `lib/widgets`; add new components to the gallery screen.
- `flutter analyze` must report no issues.
- API base: `--dart-define=API_BASE=...` (default http://localhost:8080).

## Shell
- In a fresh PowerShell, refresh PATH first:
  `$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')`
- Never commit `.env`.
