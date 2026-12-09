---
name: "MRJ — Field Sales Data Collection"
description: "Bold, sporty, high-contrast dark-mode design system for the MRJ Arabic RTL field sales iOS app, built on charcoal #231F20, primary yellow #FFF100, and liquid orange #F6921E."
---

## Overview

**MRJ** is an offline-first Arabic (`dir="rtl"`) iPhone application for field sales representatives of a retail distribution company. Reps start daily work shifts, register new retail stores in 4 steps, check in/out of store visits, track daily tasks and monthly targets, and manage offline sync queues.

The visual direction is **bold, sporty, and high-contrast**, inspired by the **MR JUICE** logo's thick black outlines and `#FFF100` yellow / `#F6921E` orange liquid fills. Built strictly for outdoor one-handed legibility: **flat design only** — no gradients, no glass effects, no soft shadows, and no pastels.

- **Theme Polarity:** Dark theme only (`class="dark"` on `<html>`).
- **Directionality:** Arabic right-to-left (`dir="rtl"`, `lang="ar"`).

## Colors

Every surface, card, input, and status color is fixed to high-contrast dark charcoal and solid sporty accents:

- **Background:** `#231F20` (`surface`, `background`)
- **Cards:** `#2E2A2B` (`surface-container`)
- **Inputs:** `#3D393A` (`surface-container-high`)
- **Primary Yellow:** `#FFF100` (`primary`) with `#000000` (`on-primary`) text
- **Accent Orange:** `#F6921E` (`primary-container` / `accent-orange`) used sparingly for liquid progress fills and highlights, always with `#000000` text
- **Text:** `#FFFFFF` (`on-surface`) and `#C9C8C8` (`on-surface-variant`)
- **Status:** Success `#2FBF71`, Danger `#E5484D`

```yaml
colors:
  accent-orange: "#F6921E"
  on-accent-orange: "#000000"
  success: "#2FBF71"
  on-success: "#000000"
  danger: "#E5484D"
  on-danger: "#181818"
  dark-ink: "#000000"
  dark:
    primary: "#FFF100"
    on-primary: "#000000"
    primary-container: "#F6921E"
    on-primary-container: "#000000"
    secondary: "#F6921E"
    on-secondary: "#000000"
    secondary-container: "#3D393A"
    on-secondary-container: "#FFFFFF"
    tertiary: "#FFFFFF"
    on-tertiary: "#000000"
    error: "#E5484D"
    on-error: "#181818"
    background: "#231F20"
    on-background: "#FFFFFF"
    surface: "#231F20"
    surface-dim: "#1A1718"
    surface-bright: "#3D393A"
    surface-container-lowest: "#1A1718"
    surface-container-low: "#282425"
    surface-container: "#2E2A2B"
    surface-container-high: "#3D393A"
    surface-container-highest: "#4B4647"
    on-surface: "#FFFFFF"
    surface-variant: "#3D393A"
    on-surface-variant: "#C9C8C8"
    outline: "#555051"
    outline-variant: "#3D393A"
    inverse-surface: "#FFFFFF"
    inverse-on-surface: "#231F20"
    inverse-primary: "#231F20"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

**Cairo** is the sole typeface across all Arabic headings, labels, body copy, and big yellow KPI numerals. Headings use extra-bold (`800`) weight for sporty outdoor punch, and all metrics, timers, distances, and counts carry `tabular-nums`.

```yaml
typography:
  display-lg:
    fontFamily: "Cairo"
    fontSize: 40px
    fontWeight: 800
    lineHeight: 46px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Cairo"
    fontSize: 32px
    fontWeight: 800
    lineHeight: 38px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Cairo"
    fontSize: 28px
    fontWeight: 800
    lineHeight: 34px
    letterSpacing: 0px
  headline-lg-mobile:
    fontFamily: "Cairo"
    fontSize: 22px
    fontWeight: 800
    lineHeight: 28px
    letterSpacing: 0px
  headline-md:
    fontFamily: "Cairo"
    fontSize: 18px
    fontWeight: 800
    lineHeight: 24px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Cairo"
    fontSize: 17px
    fontWeight: 700
    lineHeight: 23px
    letterSpacing: 0px
  title-md:
    fontFamily: "Cairo"
    fontSize: 15px
    fontWeight: 700
    lineHeight: 21px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Cairo"
    fontSize: 15px
    fontWeight: 500
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "Cairo"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 19px
    letterSpacing: 0px
  label-lg:
    fontFamily: "Cairo"
    fontSize: 14px
    fontWeight: 700
    lineHeight: 18px
    letterSpacing: 0px
  label-sm:
    fontFamily: "Cairo"
    fontSize: 12px
    fontWeight: 700
    lineHeight: 16px
    letterSpacing: 0px
```

## Layout & Spacing

Built for a **390px iPhone viewport** with `16px` horizontal page padding and generous `48px+` tap targets for one-handed outdoor operation. Scrollable destination screens reserve `92px` bottom padding for the fixed bottom tab bar.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  page-margin: 16px
  section: 20px
```

## Elevation & Depth

**Strictly flat design.** No gradients, no glassmorphism/blur, and no soft shadows. Cards (`#2E2A2B`) separate from the `#231F20` canvas using crisp `2px` dark outlines (`#000000` or `#3D393A`). Primary yellow buttons (`#FFF100`) use a **hard 3px offset shadow with zero blur** (`shadow-[3px_3px_0_#000000]`) to echo the thick black outline of the MR JUICE logo.

## Shapes

- **Cards:** `14px` (`rounded-card`)
- **Buttons & Inputs:** `12px` (`rounded-control`)
- **Chips & Status Pills:** `9999px` (`rounded-full`)

```yaml
rounded:
  sm: 8px
  control: 12px
  card: 14px
  full: 9999px
```

## Motion & Micro-interaction

Snappy, tactile state changes (`100ms`). Primary buttons compress by `2px` along their hard shadow offset on press. Progress bars animate width smoothly, and no decorative looping animations are used.

```yaml
motion:
  state-change:
    duration: 100ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 200ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
```

## Voice & Content Strategy

- **Language:** Direct, practical Arabic for Saudi/Gulf field sales reps (e.g. "بدء الوردية", "تسجيل دخول", "بانتظار المزامنة").
- **Action Labels:** Clear verbs ("تسجيل الدخول", "حفظ والمتابعة", "مزامنة الآن").
- **Numbers:** Western Arabic numerals (`0-9`) with `tabular-nums` for GPS accuracy, timers, distances, and KPIs.

## Components

- [button.html](components/button.html) — `button-primary`, `button-primary-disabled`, `button-icon`, `button-with-icon`
- [card.html](components/card.html) — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- [chip.html](components/chip.html) — `chip-action`, `chip-action-selected`, `chip-input`, `chip-with-icon`
- [typography.html](components/typography.html) — `typography-display`, `typography-body`, `typography-label`
