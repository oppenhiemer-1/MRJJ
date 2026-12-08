# Figma inventory

File `uCYFAlWrDpkYObDluM0zzg`. Reference renders are in `design/figma/`, app captures in `design/actual/`
(made by `design/capture.ps1`), and differences are in `design/DIFF.md`. Per-frame specs pulled from Figma are in
`design/figma/<screen>.md`.

Colours and fonts follow plan section 4 (ink #231F20, yellow #FFF100, orange #F6921E, white, Cairo, dark, RTL);
Figma supplies layout, spacing and shape.

## Frames → screens

| Figma frame | Node | App screen | Route | Code |
|---|---|---|---|---|
| 01 · لوحة التحكم (dashboard) | 3:2 | Dashboard | `/dashboard` | `features/admin/dashboard/dashboard_screen.dart` |
| 02 · المتاجر (stores) | 3:7 | Stores grid + detail panel | `/stores` | `features/admin/stores/stores_screen.dart`, `store_detail_panel.dart`, `store_forms.dart` |
| 03 · الخريطة المباشرة (live map) | 3:12 | Map | `/map` | `features/admin/map/map_screen.dart` |
| 04 · ملف المندوب (rep profile) | 3:17 | Rep profile | `/reps/:id` | `features/admin/reps/rep_profile_screen.dart` |
| 05 · المهام (tasks) | 3:22 | Tasks board/table | `/tasks` | `features/admin/tasks/tasks_screen.dart` |
| 05b · المهام / مهمة جديدة (new task modal) | 3:1328 | New task modal | `/tasks?new_for=:rep` | `features/admin/tasks/task_form.dart` |
| 06 · التقارير (reports) | 3:27 | Reports | `/reports` | `features/admin/reports/reports_screen.dart` |
| MRJ · Local component system | 3:32 | Component gallery | `/settings/gallery` | `features/admin/gallery/gallery_screen.dart` |

Screens with no Figma frame are built from the shared components and the same page grid: login/splash,
duplicates review, reps list, targets, settings.

## Shell (every frame)

- Sidebar slot (3:6, 3:11, …): logo, tagline, eight nav items with outline icons (`assets/icons/*.svg`), active item
  yellow, footer with sync status and version → `features/admin/shell/admin_shell.dart`.
- Workspace top bar: search, bell with count, user → same file.
- Page body: 1208x820, padding 22/28/24, gap 18; page heading Cairo Black 28 + 12 px tagline → `PageHeading`.

## Components (frame 3:32) → widgets

| Figma component | Widget | File |
|---|---|---|
| Primary / secondary buttons (yellow fill, ink text; dark fill, white text) | `BrandButton`, `BrandIconButton` | `widgets/brand_button.dart` |
| Search field with icon | `SearchInput` | `widgets/brand_inputs.dart` |
| Dropdown chip ("all territories ⌄") | `BrandChip` | `widgets/brand_chips.dart` |
| Status pills (approved / pending / rejected) | `StatusPill`, `BenchmarkBadge`, `DotLabel` | `widgets/status_pill.dart` |
| KPI tile (label, big yellow number, trend line) | `KpiTile` | `widgets/kpi_tile.dart` |
| Table row with status pill | `BrandTable` | `widgets/brand_table.dart` |
| Sidebar nav item | in `admin_shell.dart` | |
| Task card (priority dot, title, store, due, status) | `_TaskCard` | `features/admin/tasks/tasks_screen.dart` |
| Modal (title, subtitle, labelled fields, primary/secondary actions) | `BrandModal`, `FormRows`, `LabeledField`, `BrandTextField`, `DateField` | `widgets/brand_modal.dart`, `widgets/brand_inputs.dart` |
| Card surface #282526 radius 14 | `BrandCard`, `CardHeading` | `widgets/brand_card.dart` |
| Liquid progress (rep profile targets) | `LiquidProgress` | `widgets/liquid_progress.dart` |
| Donut, line, bar charts (dashboard, reports) | `DonutChart`, `LineChart`, `BarChart`, `BarRow` | `widgets/charts.dart` |
| Map store pin (large/medium/small), live rep, visit stop | `StorePin`, `RepMarker`, `VisitStop`, `ClusterBubble` | `widgets/map_pins.dart` |
| Loading / empty / error states, sync drop | `LoadingView`, `EmptyView`, `ErrorView`, `SyncDrop` | `widgets/states.dart` |

## Assets

- `app/assets/brand/logo.png`: brand logo (sidebar, splash, login).
- `app/assets/brand/app_icon.png` and `app/windows/runner/resources/app_icon.ico`: generated from the logo on ink.
- `app/assets/icons/*.svg`: sidebar and UI icons exported from Figma.
- `design/figma/assets/*.svg|png`: reference exports used for verification only (map schematic, pins, sample portrait,
  progress and chart references). The app draws these live from data, so they are not bundled.
- `app/assets/fonts/Cairo-Variable.ttf` (OFL).
