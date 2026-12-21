---
name: "EchoDesk Design System"
description: "Editorial Slate-Cobalt design system for EchoDesk, an enterprise Android voice-based task delegation and tracking app."
---

## Overview

**EchoDesk** is an internal enterprise Android application built for voice-first task delegation, forwarding chains, and accountability tracking. Designed for employees who previously lost track of assignments in WhatsApp voice threads, EchoDesk feels calm, structured, and immediately actionable.

The visual language pairs an **Editorial Slate-Cobalt** light palette with **Sharp Editorial** geometry (`8px` cards, `6px` inputs, `1px` crisp borders) and **Balanced Operational** density. Surfaces stay cool and legible (`#F8F9FB` canvas, `#FFFFFF` elevated task cards), anchored by deep cobalt-indigo (`#1E40AF`) for primary actions and crisp crimson (`#E11D48`) reserved for urgent priorities, active recording states, and unread badges.

## Colors

The palette uses deep cobalt-indigo for primary delegation actions and navigation focus, paired with slate neutrals for structured hierarchy and crimson for urgent priorities and live voice recording indicators. Semantic status tokens (`success`, `warning`, `info`, `error`) are strictly reserved for task statuses, priority indicators, and system feedback.

```yaml
colors:
  accent: "#E11D48"
  success: "#15803D"
  on-success: "#FFFFFF"
  success-container: "#DCFCE7"
  on-success-container: "#14532D"
  warning: "#B45309"
  on-warning: "#FFFFFF"
  warning-container: "#FEF3C7"
  on-warning-container: "#78350F"
  info: "#0369A1"
  on-info: "#FFFFFF"
  info-container: "#E0F2FE"
  on-info-container: "#0C4A6E"
  light:
    primary: "#00288E"
    on-primary: "#FFFFFF"
    primary-container: "#1E40AF"
    on-primary-container: "#FFFFFF"
    secondary: "#525C87"
    on-secondary: "#FFFFFF"
    secondary-container: "#E1E5F8"
    on-secondary-container: "#191B26"
    tertiary: "#920028"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFEDEC"
    on-tertiary-container: "#68001A"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#F8F9FB"
    on-background: "#191C1E"
    surface: "#F8F9FB"
    surface-dim: "#D9DADC"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F2F4F6"
    surface-container: "#EDEEF0"
    surface-container-high: "#E7E8EA"
    surface-container-highest: "#E1E2E4"
    on-surface: "#191C1E"
    surface-variant: "#E1E1F2"
    on-surface-variant: "#444653"
    outline: "#757684"
    outline-variant: "#C4C5D5"
    inverse-surface: "#2E3132"
    inverse-on-surface: "#F0F1F3"
    inverse-primary: "#B8C4FF"
  dark:
    primary: "#B8C4FF"
    on-primary: "#002584"
    primary-container: "#1E40AF"
    on-primary-container: "#DDE1FF"
    secondary: "#BBC4F6"
    on-secondary: "#242E56"
    secondary-container: "#3B446E"
    on-secondary-container: "#DDE1FF"
    tertiary: "#FFB3B6"
    on-tertiary: "#68001A"
    tertiary-container: "#9A002B"
    on-tertiary-container: "#FFDADA"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#111415"
    on-background: "#E1E2E4"
    surface: "#111415"
    surface-dim: "#111415"
    surface-bright: "#37393B"
    surface-container-lowest: "#0C0F10"
    surface-container-low: "#191C1E"
    surface-container: "#1D2022"
    surface-container-high: "#282A2C"
    surface-container-highest: "#323537"
    on-surface: "#E1E2E4"
    surface-variant: "#444653"
    on-surface-variant: "#C4C5D5"
    outline: "#8E909F"
    outline-variant: "#444653"
    inverse-surface: "#E1E2E4"
    inverse-on-surface: "#2E3132"
    inverse-primary: "#3755C3"
```

## Typography

EchoDesk uses a three-font editorial hierarchy: **Outfit** for screen titles and metric numbers, **DM Sans** for body copy, task notes, and controls, and **IBM Plex Mono** for Task IDs (`TSK-4092`), audio durations (`01:24`), and timestamps. Numeric values always use `tabular-nums` so durations and counts align cleanly.

```yaml
typography:
  display-lg:
    fontFamily: "Outfit"
    fontSize: 36px
    fontWeight: 700
    lineHeight: 42px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Outfit"
    fontSize: 28px
    fontWeight: 700
    lineHeight: 34px
    letterSpacing: -0.4px
  headline-lg:
    fontFamily: "Outfit"
    fontSize: 24px
    fontWeight: 600
    lineHeight: 30px
    letterSpacing: -0.3px
  headline-md:
    fontFamily: "Outfit"
    fontSize: 20px
    fontWeight: 600
    lineHeight: 26px
    letterSpacing: -0.2px
  title-lg:
    fontFamily: "Outfit"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: -0.1px
  title-md:
    fontFamily: "DM Sans"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 22px
    letterSpacing: 0px
  body-lg:
    fontFamily: "DM Sans"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 22px
    letterSpacing: 0px
  body-md:
    fontFamily: "DM Sans"
    fontSize: 14px
    fontWeight: 400
    lineHeight: 20px
    letterSpacing: 0px
  body-sm:
    fontFamily: "DM Sans"
    fontSize: 13px
    fontWeight: 400
    lineHeight: 18px
    letterSpacing: 0px
  label-lg:
    fontFamily: "DM Sans"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 18px
    letterSpacing: 0.1px
  label-md:
    fontFamily: "DM Sans"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.2px
  label-sm:
    fontFamily: "DM Sans"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
  mono-md:
    fontFamily: "IBM Plex Mono"
    fontSize: 13px
    fontWeight: 500
    lineHeight: 18px
    letterSpacing: 0px
  mono-sm:
    fontFamily: "IBM Plex Mono"
    fontSize: 12px
    fontWeight: 500
    lineHeight: 14px
    letterSpacing: 0.2px
```

## Layout & Spacing

EchoDesk is designed for modern Android smartphones (`390px` viewport width) using a fluid single-column grid with `16px` horizontal page margins and a strict `4px`/`8px` spacing rhythm. Top app bars sit at `56px` height, and primary destination screens share a persistent `64px` 5-tab bottom navigation bar (`Home`, `Inbox`, `Sent`, `My Tasks`, `Profile`).

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 12px
  gutter-lg: 16px
  gutter-xl: 24px
  section: 24px
  page-margin: 16px
```

## Elevation & Depth

Hierarchy relies on **tonal surface steps** (`surface` `#F8F9FB` canvas with `surface-container-lowest` `#FFFFFF` cards) paired with **crisp `1px` `outline-variant` borders** (`#C4C5D5`). Cards never use heavy drop shadows. Only floating primary actions (such as the Record Voice Task FAB) and bottom sheets/dialogs use a subtle tinted ambient shadow (`0 8px 24px -4px rgba(0, 40, 142, 0.16)`).

## Shapes

Sharp editorial geometry gives EchoDesk a crisp, accountable enterprise feel: `8px` (`md`) for task cards and audio players, `6px` (`sm`) for text inputs and search fields, `8px` (`md`) for primary/secondary buttons, and `9999px` (`full`) reserved for status badges, priority pills, avatars, and circular audio play/record controls.

```yaml
rounded:
  xs: 4px
  sm: 6px
  DEFAULT: 8px
  md: 8px
  lg: 12px
  xl: 16px
  full: 9999px
```

## Motion & Micro-interaction

Motion is crisp and functional. Button presses and tab switches respond in `100ms`; bottom sheets and confirmation dialogs enter in `220ms` with an ease-out decelerate curve; audio waveform bars animate smoothly during active playback or recording without shifting surrounding layout.

```yaml
motion:
  state-change:
    duration: 100ms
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

- **Tone**: Calm, direct, and accountable—never chatty or filled with buzzwords.
- **Capitalisation**: Sentence case for headings, buttons, and empty-state copy; uppercase only for compact `mono-sm` Task IDs if needed.
- **Terminology**: Always use "voice task" (not "audio memo"), "forward" (not "reassign" or "share"), and "additional note" (not "comment").
- **Action Labels**: Verb-first outcome labels (`Send Voice Task`, `Forward Task`, `Acknowledge Task`, `Mark In Progress`, `Mark Completed`).
- **Timestamps & Durations**: Use `IBM Plex Mono` with `tabular-nums` for durations (`01:18`) and Task IDs (`TSK-2841`).

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Chip** → `@components/chip.html` — `chip-action`, `chip-input`, `chip-with-icon`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
