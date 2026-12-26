---
name: "CloudCampus Design System"
description: "Minimal, airy light-mode design system with rounded elevated cards and blue-teal gradient accents for a Vietnamese student cloud hosting platform."
---

## Overview

CloudCampus is a modern cloud hosting platform built for Vietnamese university students, researchers, and student developer teams. The interface feels calm, trustworthy, and effortless—combining generous white space with crisp, softly elevated rounded cards and purposeful blue-teal gradient accents. Every screen prioritizes scannability and clarity over visual noise, letting pricing tiers, virtual machine statuses, wallet balances, and cluster telemetry breathe.

The design direction pairs **Minimalism** (expansive white and pale ice-blue grounds, restrained ink hierarchy, and generous padding) with **Soft-Shadowed Elevated Surfaces** (pure white rounded cards lifted gently off the canvas with subtle diffuse shadows and hairline borders).

## Colors

The palette anchors on a deep oceanic blue (`primary`) paired with a crisp teal (`secondary`) to form the signature blue-teal gradient accent for primary actions, active navigation indicators, and hero highlights. Functional status colors (`success`, `warning`, `error`) are strictly reserved for virtual machine states, node health, and billing alerts.

- **Primary & Secondary:** Deep ocean blue and teal carry brand identity and form the `from-primary-container to-secondary` gradient used on primary CTAs, featured pricing cards, and active progress bars.
- **Surfaces:** Pure white (`surface-container-lowest`) cards sit over an airy pale-blue canvas (`surface`), creating clean separation without heavy borders.
- **Status:** Green, amber, and red communicate running/healthy, provisioning/warning, and stopped/error states respectively.

```yaml
colors:
  accent-blue: "#0284C7"
  accent-teal: "#0D9488"
  success: "#15803D"
  on-success: "#FFFFFF"
  success-container: "#DCFCE7"
  on-success-container: "#14532D"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  warning-container: "#FEF3C7"
  on-warning-container: "#78350F"
  light:
    primary: "#00507D"
    on-primary: "#FFFFFF"
    primary-container: "#0369A1"
    on-primary-container: "#CBE4FF"
    secondary: "#006A61"
    on-secondary: "#FFFFFF"
    secondary-container: "#86F2E4"
    on-secondary-container: "#006F66"
    tertiary: "#733F00"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#955301"
    on-tertiary-container: "#FFDBBE"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F8F9FF"
    on-background: "#0B1C30"
    surface: "#F8F9FF"
    surface-dim: "#CBDBF5"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#EFF4FF"
    surface-container: "#E5EEFF"
    surface-container-high: "#DCE9FF"
    surface-container-highest: "#D3E4FE"
    on-surface: "#0B1C30"
    surface-variant: "#DCE3ED"
    on-surface-variant: "#40474F"
    outline: "#707881"
    outline-variant: "#C0C7D1"
    inverse-surface: "#213145"
    inverse-on-surface: "#EAF1FF"
    inverse-primary: "#94CCFF"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

All three font families natively support full Vietnamese diacritics and tone marks. **Mulish** delivers clean geometric authority for tightly tracked display and section headings. **Commissioner** provides high-legibility humanist body copy and UI labels. **Source Code Pro** renders IP addresses, API endpoints, server specs, and tabular currency figures (`tabular-nums`).

```yaml
typography:
  display-lg:
    fontFamily: "Mulish"
    fontSize: 48px
    fontWeight: 800
    lineHeight: 56px
    letterSpacing: -0.96px
  display-lg-mobile:
    fontFamily: "Mulish"
    fontSize: 32px
    fontWeight: 800
    lineHeight: 40px
    letterSpacing: -0.64px
  headline-lg:
    fontFamily: "Mulish"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 44px
    letterSpacing: -0.72px
  headline-lg-mobile:
    fontFamily: "Mulish"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 36px
    letterSpacing: -0.4px
  headline-md:
    fontFamily: "Mulish"
    fontSize: 24px
    fontWeight: 700
    lineHeight: 32px
    letterSpacing: -0.36px
  headline-sm:
    fontFamily: "Mulish"
    fontSize: 20px
    fontWeight: 700
    lineHeight: 28px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Commissioner"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: 0px
  title-md:
    fontFamily: "Commissioner"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0px
  body-lg:
    fontFamily: "Commissioner"
    fontSize: 16px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0px
  body-md:
    fontFamily: "Commissioner"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-sm:
    fontFamily: "Commissioner"
    fontSize: 12px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0.1px
  label-lg:
    fontFamily: "Commissioner"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "Commissioner"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "Commissioner"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.3px
  mono-md:
    fontFamily: "Source Code Pro"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "Source Code Pro"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
```

## Layout & Spacing

CloudCampus uses a **Fixed-Max-Width 12-Column Grid** (`max-w-7xl`, 1280px) for the marketing landing page with generous vertical section rhythm, and a **Fluid Dashboard Shell** (256px persistent left navigation rail + fluid main content area) for the customer and admin dashboards. Every spacing value follows a strict `4px`/`8px` base grid so cards, tables, and controls align cleanly with abundant breathing room.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 64px
  page-margin: 32px
```

## Elevation & Depth

Visual hierarchy relies on **Tonal Separation + Diffuse Ambient Shadows**:
- The base canvas uses `light-surface` (`#F8F9FF`) on dashboards and pure white (`#FFFFFF`) on landing page bands.
- Primary cards sit on `light-surface-container-lowest` (`#FFFFFF`) with a subtle `1px` `light-outline-variant` hairline border and a soft diffuse shadow (`0 4px 20px -2px rgba(11, 28, 48, 0.05)`).
- Never use heavy drop shadows or harsh dark borders. Nested elements inside cards use `light-surface-container-low` (`#EFF4FF`) without additional shadows.

## Shapes

Generously rounded corners give the technical cloud infrastructure an approachable, modern student-friendly feel. Outer cards use `lg` (`16px`) or `xl` (`24px`), inner containers and inputs step down to `md` (`12px`), and action buttons and status badges use `full` (`9999px`) or `md` (`12px`).

```yaml
rounded:
  sm: 6px
  DEFAULT: 10px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Interactions are crisp and responsive without distracting from telemetry or billing tasks. Hover transitions on cards and buttons settle within `150ms`, while panels and tab transitions decelerate smoothly over `220ms`. Nothing loops or pulses unless indicating active server provisioning.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 220ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 150ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Language:** All UI labels, navigation, headings, table headers, and calls to action are written in natural, concise Vietnamese tailored to university students and developers (e.g., *Máy ảo đang chạy*, *Nạp tiền vào ví*, *Khởi tạo ngay*).
- **Tone of voice:** Clear, encouraging, and technical without jargon overload.
- **Numbers & Currency:** Use Vietnamese Dong (`₫` / `VNĐ`) with dot thousand separators (e.g., `120.000₫/tháng`, `450.000₫`) and `tabular-nums` on all metrics, balances, and resource percentages.
- **Action Labels:** Verb-first Vietnamese labels (*Tạo máy ảo*, *Nạp tiền*, *Xem chi tiết*, *Khởi động lại*).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Badge** → `@components/badge.html` — `badge-numeric`, `badge-dot`
- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Table** → `@components/table.html` — `table-standard`, `table-interactive`, `table-selectable`
- **Tabs** → `@components/tabs.html` — `tabs-horizontal`, `tabs-with-icon`
