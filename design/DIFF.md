# Figma vs app

Reference: `design/figma/<screen>.png`. App: `design/actual/<screen>.png` from `design/capture.ps1`
(release build, 1440x900 logical client area, seeded demo data).

## Verification status

Captured with `design/capture.ps1` on 2026-12-08 (release build, seeded data, 1080p display at 125%; the script
stitches two shots when the window is taller than the screen). Two passes per screen with a Figma frame; see the log
at the end.

```powershell
# once, signed out:
powershell -ExecutionPolicy Bypass -File design\capture.ps1 -Only login
# signed in:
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

| Screen | Pass 1 (found → fixed) | Pass 2 |
|---|---|---|
| login | matches layout (logo, card, fields, language toggle) | — |
| dashboard | bell badge overflowed with full count → capped at 99+; Western digits in KPI caption → all message numbers now locale-formatted | matches |
| stores | matches (pill colours checked against Figma); extra filters/duplicates button intentional | matches |
| map | thousands of overlapping pins → always grid-cluster; rep list on wrong side → moved to start side; all reps "signal lost" after hours → demo shifts closed at end of day | matches, clusters readable |
| rep_profile | action order reversed → primary next to title; durations in Western digits → fixed | matches |
| tasks | matches; per-column add button present at end of each list | matches |
| tasks_new_modal | footer buttons reversed → primary on start side (all modals); type chips stretched full-width → chips hug labels | matches |
| reports | matches (target-outline bars, KPI block, table, totals); PDF export intentionally omitted | — |
| components | all Figma components present in brand styling | — |

Login, reports and components needed no fixes in pass 1, so they have no second pass. Screens without a Figma frame
(duplicates, reps, targets, settings) are captured in `design/actual/` but were not reviewed against a reference.