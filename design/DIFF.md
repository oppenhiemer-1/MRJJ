# Figma vs app

Reference: `design/figma/<screen>.png`. App: `design/actual/<screen>.png` from `design/capture.ps1`
(release build, 1440x900 logical client area, seeded demo data).

## Verification status

**Captures pending.** On the development machine Windows Smart App Control blocks the unsigned release build
(Code Integrity event 3077), so `design/actual/` is empty and the two compare/fix passes per screen haven't run yet.
The screens were built against the per-frame Figma specs in `design/figma/*.md` and the reference renders.
When the app can run (Smart App Control off, a signed build, or another machine), run:

```powershell
# once, signed out:
powershell -ExecutionPolicy Bypass -File design\capture.ps1 -Only login
# sign in as admin, close the app, then:
powershell -ExecutionPolicy Bypass -File design\capture.ps1
```

## Intentional differences (kept; reasons in DECISIONS.md)

### All screens
- Top bar items are centred in their bar; the bell shows the live pending-review count.
- Sidebar footer shows the signed-in user and role, plus sync status and version.
- No ⌄ glyph after dropdown labels where the chip already shows a chevron icon.
- Text on yellow fills is ink (#231F20), per plan section 4.

### Dashboard (3:2)
- Header action is "review requests" plus period chips (today / week / month) instead of "add store".
- Liquid bars fill from the end side (RTL).

### Stores (3:7)
- Infinite scroll with keyset paging instead of numbered pages.
- Extra filters: category, last visit, rep, benchmark, stale.

### Map (3:12)
- Real OpenStreetMap tiles (dark filter) instead of the schematic; district/river labels come from the tiles.
- OSM attribution replaces the "schematic · Baghdad | 500 m" caption.

### Rep profile (3:17)
- Initials avatar instead of a portrait (no rep photos in the schema).
- Stat cards show the API's summary figures (visits, new stores, tasks done, distance) for the selected period.

### Tasks (3:22, 3:1328)
- Status and rep filters are chips; each card shows a status line under the due date.

### Reports (3:27)
- xlsx export only (no PDF).

## Pass log

| Screen | Pass 1 | Pass 2 |
|---|---|---|
| login | pending | pending |
| dashboard | pending | pending |
| stores | pending | pending |
| map | pending | pending |
| rep_profile | pending | pending |
| tasks | pending | pending |
| tasks_new_modal | pending | pending |
| reports | pending | pending |
| components | pending | pending |
