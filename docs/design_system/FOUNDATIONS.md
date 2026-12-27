# Foundations

This document defines the tokens and rules behind Lockin 2.0. Values here are the source of truth for later implementation modules.

## 1. Brand attributes

| Attribute | What it means in the interface |
| --- | --- |
| Mature | No playful mascots, emoji, exclamation marks, confetti, or gamified badges |
| Focused | One primary action per screen and one clear reading order |
| Modern | Editorial type, precise spacing, flat surfaces, restrained motion |
| Minimal | No decoration; colour only for state; no repeated containers |
| Polished | Consistent 4/8 rhythm, aligned edges, carefully tuned light and dark values |
| Serious | Direct language; numbers and dates are precise; errors explain what to do |

## 2. Colour

### 2.1 Principles

- **Monochrome foundation.** Ink, paper, and graphite carry the interface. The primary action is ink, not a hue.
- **Semantic tokens only.** Widgets consume `ColorScheme` roles and `LockinColors` extension tokens. Raw hex values and palette constants live only in the theme layer; feature code never imports a palette value.
- **Functional colour only.** Success, warning, danger, and info appear only when they communicate a state. They are never used as decoration, section markers, gradients, or ambient backgrounds.
- **No gradients.** Gradients are not part of the identity. This includes panel backgrounds, buttons, progress rings, charts, and selected navigation states.
- **State is layered, not improvised.** Hover, press, and drag use neutral alpha state layers. Persistent selection uses `surfaceSelected` or an ink fill with an ink indicator. Disabled controls use `disabledSurface`, `inkDisabled`, and `borderDisabled`. Focus uses a 2px `focusRing` with a 2px offset.
- **No colour-only meaning.** Every state colour is paired with an icon, label, shape, or pattern. Selection and disabled states also differ by fill, foreground contrast, indicator, and semantics.
- **Dark mode is tuned, not inverted.** Dark surfaces are neutral graphite with a slight lift; light text is off-white to reduce glare. Functional dark variants are lightened for contrast on dark neutral surfaces.
- **Flat elevation.** `surfaceElevated` is a colour step for overlays, paired with a scrim and a 1px border. It is not a licence to reintroduce shadows or tonal Material elevation.

#### Notation

Six-digit values use `#RRGGBB`. Eight-digit values use `#AARRGGBB`, where `AA` is the alpha byte: for example, `#66000000` is black at 40% opacity in light mode, and `#99000000` is black at 60% opacity in dark mode. `#00000000` is fully transparent.

### 2.2 Neutral and structural tokens

This is the finalized palette. It refines the Module 1.1 paper/graphite values into a complete semantic system with explicit surfaces, content roles, borders, interaction states, input and navigation tokens.

#### 2.2.1 Complete light and dark palette

**Surfaces and overlays**

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `canvas` | `#F6F6F3` | `#0C0D0E` | Page background; app bar and bottom navigation background. |
| `surface` | `#FCFCFA` | `#141618` | Primary surface: distinct tool surfaces, sheet content, and any retained card. Not a default row wrapper. |
| `surfaceElevated` | `#FFFFFF` | `#202427` | Elevated overlay surface: dialogs, menus, bottom sheets, dropdowns. Always paired with `scrim` and a 1px border. |
| `surfaceMuted` | `#EDEDE8` | `#1B1E20` | Secondary/recessed surface: tracks, skeletons, quiet wells (same value as `inputBackgroundDisabled`). |
| `surfaceSelected` | `#E5E5E0` | `#25292C` | Persistent selected row/list/segment background when selection is not an ink fill. |
| `surfaceInverse` | `#16181A` | `#F1F1ED` | Snackbar and inverse controls. |
| `onSurfaceInverse` | `#F6F6F3` | `#0C0D0E` | Text and icons on `surfaceInverse`. |
| `scrim` | `#66000000` | `#99000000` | Modal barrier behind dialogs, sheets, and menus: 40% black light, 60% black dark. |

**Text and content**

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `ink` | `#151719` | `#F1F1ED` | Primary text, titles, icons, and the fill for primary actions. |
| `inkSecondary` | `#53585C` | `#A6ABAF` | Supporting text, metadata, unselected icons and navigation labels. |
| `inkTertiary` | `#62676B` | `#8B9195` | Quiet but readable text: context labels, timestamps, counters, non-essential captions. Passes 4.5:1 on every active neutral surface. |
| `inkDisabled` | `#858B90` | `#70767A` | Disabled control text/icons only. Exempt from body contrast; never used for readable content. |
| `onPrimary` | `#F6F6F3` | `#0C0D0E` | Text/icons on `ink` and primary filled actions (same value as `canvas`). |
| `focusRing` | `#151719` | `#F1F1ED` | 2px keyboard/switch focus outline on neutral surfaces, with a 2px offset. |
| `focusRingOnInverse` | `#F6F6F3` | `#0C0D0E` | Focus outline when the adjacent surface is `surfaceInverse`. |

**Borders and dividers**

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `border` | `#DEDED8` | `#292C2F` | 1px hairline dividers and non-interactive separators. |
| `borderStrong` | `#C4C5BE` | `#3B3F43` | Group rules, sheet handles, chart axes. Not for active control boundaries. |
| `borderInteractive` | `#7C817B` | `#6D7377` | Input, secondary button, checkbox, switch outline, and inactive slider track boundaries. Meets 3:1 on every active neutral surface. |
| `borderDisabled` | `#C4C5BE` | `#3B3F43` | Disabled control boundaries, paired with `disabledSurface` or `inputBackgroundDisabled`. |

**Interaction state tokens**

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `stateHover` | `#0F151719` | `#14F1F1ED` | ARGB hover overlay on neutral surfaces: `ink` at 5.88% light / 7.84% dark. |
| `statePressed` | `#1A151719` | `#1FF1F1ED` | ARGB pressed overlay: `ink` at 10.20% light / 12.16% dark. |
| `stateDragged` | `#24151719` | `#29F1F1ED` | ARGB dragged/swipe overlay: `ink` at 14.12% light / 16.08% dark. |
| `disabledSurface` | `#D9DAD4` | `#2C3033` | Fill for disabled filled buttons and filled controls. Never used for enabled content. |

**Input tokens**

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `inputBackground` | `#FCFCFA` | `#141618` | Resting input fill (same value as `surface`). |
| `inputBackgroundDisabled` | `#EDEDE8` | `#1B1E20` | Disabled input fill (same value as `surfaceMuted`). |
| `inputBorder` | `#7C817B` | `#6D7377` | Resting 1px input border (same value as `borderInteractive`). |
| `inputBorderFocus` | `#151719` | `#F1F1ED` | Focused 2px input border (same value as `focusRing`). |
| `inputBorderError` | `#B3261E` | `#FF8A80` | Error input border (same value as `danger`); error helper text uses `danger`. |
| `inputPlaceholder` | `#53585C` | `#A6ABAF` | Placeholder and hint text (same value as `inkSecondary`; meets 4.5:1). |

**Navigation tokens**

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `navBackground` | `#F6F6F3` | `#0C0D0E` | Flat bottom navigation background (same value as `canvas`). |
| `navBorder` | `#DEDED8` | `#292C2F` | 1px top border of the navigation bar (same value as `border`). |
| `navSelectedForeground` | `#151719` | `#F1F1ED` | Selected icon and label (same value as `ink`). |
| `navUnselectedForeground` | `#53585C` | `#A6ABAF` | Unselected icon and label (same value as `inkSecondary`). |
| `navIndicator` | `#151719` | `#F1F1ED` | 2px selected indicator above the item (same value as `ink`). |
| `navHoverOverlay` | `#0F151719` | `#14F1F1ED` | Hover overlay for a navigation item (same value as `stateHover`). |
| `navPressedOverlay` | `#1A151719` | `#1FF1F1ED` | Pressed overlay for a navigation item (same value as `statePressed`). |

Alias tokens are intentional: component code reads intent (`inputBorder`, `navIndicator`) while the theme layer keeps the value in one place. All aliases resolve to the same value within a theme.

#### 2.2.2 Neutral contrast validation

Ratios are measured against each background token. The column order is `canvas / surface / surfaceElevated / surfaceMuted / surfaceSelected`.

| Foreground | Light ratios | Dark ratios |
| --- | --- | --- |
| `ink` | 16.60 / 17.50 / 17.97 / 15.30 / 14.22 | 17.18 / 16.02 / 13.81 / 14.80 / 12.95 |
| `inkSecondary` | 6.65 / 7.01 / 7.20 / 6.13 / 5.69 | 8.40 / 7.83 / 6.75 / 7.23 / 6.33 |
| `inkTertiary` | 5.28 / 5.57 / 5.72 / 4.87 / 4.53 | 6.10 / 5.69 / 4.90 / 5.25 / 4.60 |
| `borderInteractive` (non-text, 3:1 target) | 3.67 / 3.87 / 3.97 / 3.38 / 3.15 | 4.05 / 3.77 / 3.25 / 3.49 / 3.05 |
| `focusRing` (2px outline, 3:1 target) | 16.60 / 17.50 / 17.97 / 15.30 / 14.22 | 17.18 / 16.02 / 13.81 / 14.80 / 12.95 |

Additional pairs:

| Pair | Light | Dark |
| --- | --- | --- |
| `onSurfaceInverse` on `surfaceInverse` | 16.44:1 | 17.18:1 |
| `focusRingOnInverse` on `surfaceInverse` | 16.44:1 | 17.18:1 |
| `onPrimary` on `ink` | 16.60:1 | 17.18:1 |
| `inkDisabled` on `disabledSurface` (exempt; disabled only) | 2.45:1 | 2.89:1 |
| `inkDisabled` on `inputBackgroundDisabled` (exempt; disabled only) | 2.93:1 | 3.64:1 |

Rules:

- `inkTertiary` is readable tertiary text and passes 4.5:1 on every active neutral surface. Use `inkDisabled` for disabled text; do not conflate the two roles. This supersedes the earlier `inkTertiary` shorthand for disabled inputs.
- `border` and `borderStrong` are separators, not interactive boundaries. Anything a user must recognize as a control uses `borderInteractive`, `focusRing`, or a fill contrast of at least 3:1.
- `surface` is not a universal card fill. `surfaceElevated` is reserved for overlays; at most one `surface` tool block is allowed per screen.
- Never use opaque pure `#000000` or `#FFFFFF` for page backgrounds or body text. In light mode, `#FFFFFF` appears only as `surfaceElevated` and as the functional `on*` foregrounds on filled functional controls; `#000000` appears only as the base of the translucent `scrim` and the required Material `shadow` value.
- Disabled states are exempt from contrast minimums, but must remain visibly disabled: muted fill, lower-contrast foreground, `borderDisabled`, no selection indicator, and no hover/press feedback.

#### 2.2.3 Hover, pressed, dragged, selected, and disabled behaviour

State layer tokens are alpha overlays. The table below shows exact ARGB values and their reference composites over the three resting neutral surfaces. Flutter composites the alpha value directly; the solid hex values are for verification and golden tests, not separate hardcoded colours.

| State token | Light (alpha) | Dark (alpha) | Light composite on canvas / surface / surfaceElevated | Dark composite on canvas / surface / surfaceElevated |
| --- | --- | --- | --- | --- |
| `stateHover` | `#0F151719` (5.88%) | `#14F1F1ED` (7.84%) | `#E9E9E6` / `#EEEFED` / `#F1F1F1` | `#1E1F1F` / `#252729` / `#303437` |
| `statePressed` | `#1A151719` (10.20%) | `#1FF1F1ED` (12.16%) | `#DFDFDD` / `#E4E5E3` / `#E7E7E8` | `#282929` / `#2F3132` / `#393D3F` |
| `stateDragged` | `#24151719` (14.12%) | `#29F1F1ED` (16.08%) | `#D6D7D4` / `#DBDCDA` / `#DEDEDF` | `#313232` / `#38393A` / `#424547` |

Rules:

- Use `stateHover`, `statePressed`, and `stateDragged` directly as neutral `overlayColor` values on canvas, surface, selected rows, and navigation items.
- On filled ink or functional controls, apply the same alpha byte to the button's foreground token (`onPrimary`, `onDanger`, and so on) instead of `ink`; an ink overlay on an ink fill is invisible.
- Hover, press, and drag overlays are transient. Persistent selection uses `surfaceSelected` or an ink fill with an ink indicator; never use a hover tint as the selected state.
- Disabled controls receive no hover, press, or focus overlay and no selection indicator.
- Interactive row labels use `ink`; metadata on interactive rows uses `inkSecondary`. Do not place `inkTertiary` text on a pressed or dragged surface (its contrast can drop below 4.5:1); reserve it for resting surfaces. In dark mode, `inkSecondary` on a dragged layer over `surfaceElevated` also drops below 4.5:1 (4.17:1 on `#424547`); keep dragged rows on `canvas` or `surface`, or use `ink` for metadata on that layer.

Selected and disabled states are deliberately different in more than hue:

| State | Light | Dark | Distinguishing cues and contrast |
| --- | --- | --- | --- |
| Selected row/surface | `surfaceSelected` `#E5E5E0`; `ink` `#151719` | `surfaceSelected` `#25292C`; `ink` `#F1F1ED` | 2px `ink` indicator, 1px `ink` outline, or check icon; `ink` on fill is 14.22:1 light / 12.95:1 dark; selected semantics. |
| Selected control (chip, segment, ink fill) | `ink` fill `#151719`; `onPrimary` `#F6F6F3` | `ink` fill `#F1F1ED`; `onPrimary` `#0C0D0E` | Selected fill + check or indicator; 16.60:1 light / 17.18:1 dark; selected semantics. |
| Disabled filled control | `disabledSurface` `#D9DAD4`; `inkDisabled` `#858B90`; `borderDisabled` `#C4C5BE` | `disabledSurface` `#2C3033`; `inkDisabled` `#70767A`; `borderDisabled` `#3B3F43` | No indicator, no overlay, no focus ring; muted fill and lower-contrast label; disabled semantics. Contrast is 2.45:1 light / 2.89:1 dark and exempt from text minimums. |
| Disabled input | `inputBackgroundDisabled` `#EDEDE8`; `inkDisabled` `#858B90`; `borderDisabled` `#C4C5BE` | `inputBackgroundDisabled` `#1B1E20`; `inkDisabled` `#70767A`; `borderDisabled` `#3B3F43` | Muted fill, low-contrast label, muted border, no focus ring; disabled semantics. Contrast is 2.93:1 light / 3.64:1 dark and exempt. |

Never use `inkDisabled` for selected content; never use `surfaceSelected` as a disabled fill. A selected item always has a readable `ink` label and a visible indicator; a disabled item never does.

### 2.3 Functional tokens

Functional colour is the only chromatic colour in the system. It is reserved for meaning and must always be paired with an icon or text label. Values are tuned separately for paper and graphite, and every functional token passes 4.5:1 on every active neutral surface, on its matching tint, and with its paired `on*` foreground on a filled button or badge.

| Token | Light | Dark | Meaning | Intended usage |
| --- | --- | --- | --- | --- |
| `success` | `#1B7446` | `#6FD39A` | Completed, connected, saved, healthy | Completion confirmation, connected sync, completed habit day, goal met, income amount with sign/label. |
| `warning` | `#8A5A00` | `#E6B45C` | Due soon, at risk, needs attention | Approaching deadline, medium priority with flag and label, review prompt, budget near limit. |
| `danger` | `#B3261E` | `#FF8A80` | Error, destructive action, failure | Validation errors, delete actions, failed sync, overdue tasks, high priority with flag and label, expense amount with sign/label. |
| `info` | `#1B5FA8` | `#8DBBF0` | Active, running, syncing, neutral information | Focus running, sync in progress, informational notices, low-emphasis status icons. |
| `onSuccess` | `#FFFFFF` | `#0C0D0E` | Foreground on a filled success surface | Filled success buttons and badges. |
| `onWarning` | `#FFFFFF` | `#0C0D0E` | Foreground on a filled warning surface | Filled warning buttons and badges. |
| `onDanger` | `#FFFFFF` | `#0C0D0E` | Foreground on a filled danger surface | Confirmed destructive buttons. |
| `onInfo` | `#FFFFFF` | `#0C0D0E` | Foreground on a filled info surface | Filled info buttons and badges. |
| `successTint` | `#E6F4EC` | `#10261A` | Low-emphasis success surface | Compact status badges and inline notices only. |
| `warningTint` | `#F7EFE0` | `#2A2112` | Low-emphasis warning surface | Compact status badges and inline notices only. |
| `dangerTint` | `#FBE9E7` | `#2A1513` | Low-emphasis danger surface | Compact error notices and destructive swipe background only. |
| `infoTint` | `#E7F0FA` | `#101F2E` | Low-emphasis info surface | Compact informational notices only. |

#### Functional contrast validation

`Active neutral surfaces` means `canvas`, `surface`, `surfaceElevated`, `surfaceMuted`, and `surfaceSelected`. The minimum row is the lowest ratio across those five backgrounds; this is why light `success` was refined from `#1E7A4B` to `#1B7446`.

| Pair | Light | Dark |
| --- | --- | --- |
| `success` on `canvas` / `surface` | 5.34:1 / 5.63:1 | 10.62:1 / 9.90:1 |
| `success` minimum over active neutral surfaces | 4.57:1 | 8.00:1 |
| `success` on `successTint` | 5.10:1 | 8.72:1 |
| `onSuccess` on `success` | 5.78:1 | 10.62:1 |
| `warning` on `canvas` / `surface` | 5.47:1 / 5.77:1 | 10.23:1 / 9.54:1 |
| `warning` minimum over active neutral surfaces | 4.69:1 | 7.71:1 |
| `warning` on `warningTint` | 5.19:1 | 8.34:1 |
| `onWarning` on `warning` | 5.93:1 | 10.23:1 |
| `danger` on `canvas` / `surface` | 6.04:1 / 6.36:1 | 8.52:1 / 7.95:1 |
| `danger` minimum over active neutral surfaces | 5.17:1 | 6.42:1 |
| `danger` on `dangerTint` | 5.58:1 | 7.57:1 |
| `onDanger` on `danger` | 6.54:1 | 8.52:1 |
| `info` on `canvas` / `surface` | 5.97:1 / 6.29:1 | 9.73:1 / 9.07:1 |
| `info` minimum over active neutral surfaces | 5.11:1 | 7.33:1 |
| `info` on `infoTint` | 5.61:1 | 8.35:1 |
| `onInfo` on `info` | 6.46:1 | 9.73:1 |

Tint surfaces are subtle by design: their contrast against `canvas` is only 1.05–1.08:1 in light mode and 1.13–1.23:1 in dark mode. A tint must never be the only signal that a state exists. Pair it with its functional icon and text (or a border). `ink` on every tint passes at least 15.33:1 light / 14.00:1 dark if neutral text is needed inside a tinted badge.

Rules:

- State colours are used for text, icons, 1px borders, small fills, progress fills, chart thresholds, and compact badges. They are never full-width page or section backgrounds.
- Functional colour must not become decorative: no coloured panels, no accent headings, no gradient endpoints, no decorative icons, no coloured chips for categories.
- A state is never communicated by colour alone. For example:
  - Completed: checkbox fill + check icon + strikethrough + label.
  - Overdue: danger text + warning icon + "Overdue" label.
  - Sync error: danger icon + error text + retry action.
  - Focus running: info dot/icon + "Focus active" label + moving timer.
  - Income/expense: explicit `+`/`−` sign and category label, not colour alone.
- Tints are for compact badges and inline notices only. Do not use them for large panels or full screens.
- No additional decorative hues are introduced for features. If a feature needs a new meaning, map it to one of these four states or to neutral ink, and document the mapping before implementation.

### 2.4 Data visualisation, charts, and progress

Charts and heatmaps use a monochrome foundation so activity reads as intensity, not as brand colour. Functional colour appears only for thresholds, exceptions, or semantic series that are also labelled.

#### 2.4.1 Neutral data-visualisation scale

| Token | Light | Dark | Meaning |
| --- | --- | --- | --- |
| `dataViz0` | `#DEDED8` | `#292C2F` | No activity / empty (same value as `border`) |
| `dataViz1` | `#D9DAD4` | `#2A2E30` | Low |
| `dataViz2` | `#B9BBB4` | `#3D4245` | Moderate |
| `dataViz3` | `#8B8F88` | `#6B7175` | High |
| `dataViz4` | `#3A3D3B` | `#D6D8D4` | Peak |

Scale validation:

| Check | Light | Dark |
| --- | --- | --- |
| `dataViz0` on `canvas` | 1.25:1 | 1.39:1 |
| `dataViz4` on `canvas` | 10.15:1 | 13.55:1 |
| `dataViz3` on `canvas` (supports the 3:1 secondary-chart threshold) | 3.04:1 | 3.93:1 |
| Adjacent step contrast (0–1 / 1–2 / 2–3 / 3–4) | 1.20 / 1.38 / 1.70 / 3.34 | 1.22 / 1.35 / 2.06 / 3.45 |

Levels 0–2 are intentionally quiet overview steps and fall below 3:1; heatmaps therefore always include a text summary, a legend, 3px gaps between cells, and per-cell semantics/focus detail. Bars and lines that carry a required comparison use `chartPrimary` or `chartSecondary`, both of which meet the 3:1 non-text contrast target on `canvas` and `surface` in both themes.

#### 2.4.2 Chart and progress tokens

| Token | Light | Dark | Intended usage |
| --- | --- | --- | --- |
| `chartPrimary` | `#151719` | `#F1F1ED` | Default bars, lines, rings, and sparklines (same value as `ink`). |
| `chartSecondary` | `#8B8F88` | `#6B7175` | Second neutral series (same value as `dataViz3`); meets 3:1 on canvas. |
| `chartGrid` | `#DEDED8` | `#292C2F` | Non-essential grid lines (same value as `border`). |
| `chartAxis` | `#C4C5BE` | `#3B3F43` | Baseline and axis rules (same value as `borderStrong`). |
| `chartTrack` | `#EDEDE8` | `#1B1E20` | Empty progress or comparison track (same value as `surfaceMuted`). |
| `chartPositive` | `#1B7446` | `#6FD39A` | Positive delta/income marker, always paired with `+` or a label (same value as `success`). |
| `chartNegative` | `#B3261E` | `#FF8A80` | Negative delta/expense marker, always paired with `−` or a label (same value as `danger`). |
| `chartWarning` | `#8A5A00` | `#E6B45C` | Warning threshold marker, always labelled (same value as `warning`). |
| `chartInfo` | `#1B5FA8` | `#8DBBF0` | Informational threshold/series marker, always labelled (same value as `info`). |
| `progressTrack` | `#EDEDE8` | `#1B1E20` | Linear and circular progress track (same value as `surfaceMuted`). |
| `progressFill` | `#151719` | `#F1F1ED` | Default linear/circular progress fill and indeterminate indicator (same value as `ink`). |
| `progressComplete` | `#1B7446` | `#6FD39A` | Fill only when progress represents an explicitly completed goal or habit state; pair with check icon/label. |

Rules:

- Bars, lines, rings, and progress fills use `chartPrimary`, `chartSecondary`, `progressFill`, or a `dataViz` step. No gradient fills, glows, 3D effects, or multi-colour rings.
- Functional colour appears in charts only when it marks a threshold or exception; always include a legend, direct label, or text summary.
- Every chart has a text summary and accessible labels. Heatmap cells expose date and count through semantics and a tap/focus detail.
- Adjacent heatmap levels remain distinguishable through the 3px gap and the scale above. Do not shrink cells below 10px or rely on colour alone.
- Progress indicators expose a label and value through semantics. `progressComplete` is not decoration; it marks only an explicitly completed goal and still includes a text/icon cue.
- Empty charts show a text empty state ("No activity in this period.") rather than zero-height bars without explanation.

### 2.5 Category and priority colour

- **Category colour** is user-selected data stored with the category. It appears only as a 6px solid dot next to the category name. It is never a chip fill, text colour, border, or background surface. The category name is always present, so the dot is never the only identifier.
- **Priority colour** uses the functional palette and is always paired with a flag icon and a text label:
  - None: no flag or label.
  - Low: `inkSecondary` flag + "Low priority".
  - Medium: `warning` flag + "Medium priority".
  - High: `danger` flag + "High priority".
- Category and priority labels use `inkSecondary`; the dot or flag icon carries the colour. The old 3px coloured rail is removed.
- The category picker/editor may continue to show swatches, but selection check marks must meet 3:1 against every swatch and selection must also be shown by a border or check shape, not colour alone.

### 2.6 Material `ColorScheme` mapping

The Material 3 colour roles must be filled explicitly from the semantic tokens. Do not use `ColorScheme.fromSeed`: it generates a tonal palette and reintroduces a hue into unoverridden roles. Do not use `ColorScheme.light()` or `ColorScheme.dark()` with only a few `copyWith` overrides; every role, including the fixed roles, is mapped below so no role falls back to a Material default.

| Material role | Light | Dark |
| --- | --- | --- |
| `primary` | `ink` `#151719` | `ink` `#F1F1ED` |
| `onPrimary` | `onPrimary` `#F6F6F3` | `onPrimary` `#0C0D0E` |
| `primaryContainer` | `surfaceMuted` `#EDEDE8` | `surfaceMuted` `#1B1E20` |
| `onPrimaryContainer` | `ink` `#151719` | `ink` `#F1F1ED` |
| `primaryFixed` | `ink` `#151719` | `ink` `#F1F1ED` |
| `primaryFixedDim` | `inkSecondary` `#53585C` | `inkSecondary` `#A6ABAF` |
| `onPrimaryFixed` | `onPrimary` `#F6F6F3` | `onPrimary` `#0C0D0E` |
| `onPrimaryFixedVariant` | `onPrimary` `#F6F6F3` | `onPrimary` `#0C0D0E` |
| `secondary` | `inkSecondary` `#53585C` | `inkSecondary` `#A6ABAF` |
| `onSecondary` | `onPrimary` `#F6F6F3` | `onPrimary` `#0C0D0E` |
| `secondaryContainer` | `surfaceMuted` `#EDEDE8` | `surfaceMuted` `#1B1E20` |
| `onSecondaryContainer` | `ink` `#151719` | `ink` `#F1F1ED` |
| `secondaryFixed` | `surfaceMuted` `#EDEDE8` | `surfaceMuted` `#1B1E20` |
| `secondaryFixedDim` | `surfaceSelected` `#E5E5E0` | `surfaceSelected` `#25292C` |
| `onSecondaryFixed` | `ink` `#151719` | `ink` `#F1F1ED` |
| `onSecondaryFixedVariant` | `inkSecondary` `#53585C` | `inkSecondary` `#A6ABAF` |
| `tertiary` | `info` `#1B5FA8` | `info` `#8DBBF0` |
| `onTertiary` | `onInfo` `#FFFFFF` | `onInfo` `#0C0D0E` |
| `tertiaryContainer` | `infoTint` `#E7F0FA` | `infoTint` `#101F2E` |
| `onTertiaryContainer` | `info` `#1B5FA8` | `info` `#8DBBF0` |
| `tertiaryFixed` | `infoTint` `#E7F0FA` | `infoTint` `#101F2E` |
| `tertiaryFixedDim` | `infoTint` `#E7F0FA` | `infoTint` `#101F2E` |
| `onTertiaryFixed` | `info` `#1B5FA8` | `info` `#8DBBF0` |
| `onTertiaryFixedVariant` | `info` `#1B5FA8` | `info` `#8DBBF0` |
| `error` | `danger` `#B3261E` | `danger` `#FF8A80` |
| `onError` | `onDanger` `#FFFFFF` | `onDanger` `#0C0D0E` |
| `errorContainer` | `dangerTint` `#FBE9E7` | `dangerTint` `#2A1513` |
| `onErrorContainer` | `danger` `#B3261E` | `danger` `#FF8A80` |
| `surface` | `surface` `#FCFCFA` | `surface` `#141618` |
| `onSurface` | `ink` `#151719` | `ink` `#F1F1ED` |
| `onSurfaceVariant` | `inkSecondary` `#53585C` | `inkSecondary` `#A6ABAF` |
| `surfaceDim` | `surfaceMuted` `#EDEDE8` | `canvas` `#0C0D0E` |
| `surfaceBright` | `surfaceElevated` `#FFFFFF` | `surfaceElevated` `#202427` |
| `surfaceContainerLowest` | `surfaceElevated` `#FFFFFF` | `canvas` `#0C0D0E` |
| `surfaceContainerLow` | `surface` `#FCFCFA` | `surface` `#141618` |
| `surfaceContainer` | `canvas` `#F6F6F3` | `surface` `#141618` |
| `surfaceContainerHigh` | `surfaceMuted` `#EDEDE8` | `surfaceMuted` `#1B1E20` |
| `surfaceContainerHighest` | `surfaceSelected` `#E5E5E0` | `surfaceElevated` `#202427` |
| `outline` | `borderInteractive` `#7C817B` | `borderInteractive` `#6D7377` |
| `outlineVariant` | `border` `#DEDED8` | `border` `#292C2F` |
| `surfaceTint` | transparent `#00000000` | transparent `#00000000` |
| `shadow` | `#000000` | `#000000` |
| `scrim` | `scrim` `#66000000` | `scrim` `#99000000` |
| `inverseSurface` | `surfaceInverse` `#16181A` | `surfaceInverse` `#F1F1ED` |
| `onInverseSurface` | `onSurfaceInverse` `#F6F6F3` | `onSurfaceInverse` `#0C0D0E` |
| `inversePrimary` | `#F1F1ED` (light `ink` tone for inverse) | `#151719` (dark `ink` tone for inverse) |

Important rules for the mapping:

- **Explicit construction.** Build both schemes with the `ColorScheme(...)` constructor from `LockinColors`. Never use `ColorScheme.fromSeed`. If a future Flutter release adds a new role, map it explicitly to a neutral or functional token and update this table; do not leave it to fallback.
- **Transparent tint.** `surfaceTint` is always `#00000000`. Material 3 elevation tinting must not shift neutral surfaces toward any hue.
- **`secondary` is neutral.** It is mapped to `inkSecondary` for Material components, but feature code must never use `colorScheme.secondary` to mean success, info, progress, or brand accent. Use `LockinColors` functional tokens instead.
- **Functional Material roles.** `tertiary` maps to `info` and `error` maps to `danger`. They are functional names only; never use them decoratively.
- **Base surface vs overlays.** `ColorScheme.surface` is the base `surface` token. Dialogs, menus, and bottom sheets use `surfaceElevated` from `LockinColors` explicitly in their component themes (and the semantic `surface` description in component guidance includes overlays). `surfaceContainer*` roles are neutral fallbacks for Material widgets; prefer the named semantic tokens in custom code.
- **Scrim alpha.** `scrim` already contains the correct alpha byte (`#66000000` light, `#99000000` dark). Pass it directly to `DialogTheme.barrierColor`, `BottomSheetTheme.modalBarrierColor`, and `DrawerTheme.scrimColor`; do not apply opacity a second time.
- **Deprecated roles.** Do not use `background`, `onBackground`, or `surfaceVariant`. Use `surface`/`onSurface` and the surface container roles for Material widgets, or the explicit `LockinColors` tokens for custom UI.
- **Shadow.** `ColorScheme.shadow` remains `#000000` because Material requires a colour, but component elevation is zero and shadows are not used for cards, rows, buttons, or navigation. A minimal overlay shadow is allowed only if a platform menu cannot read as floating without one.

### 2.7 Flutter architecture and component mapping

#### 2.7.1 Three-layer token architecture

Colour flows through three layers; feature widgets only see the top two semantic layers.

1. **Reference palette (private).** The exact hex values live in private constants inside the theme package, grouped as light paper, dark graphite, and functional values. Nothing under `lib/features/` imports these constants.
2. **Semantic tokens (`LockinColors`).** A `ThemeExtension<LockinColors>` exposes every token from sections 2.2–2.4 with intent-revealing names. `LockinColors.light` and `LockinColors.dark` are the only instances used by `AppTheme`. Implement `copyWith` and `lerp` (using `Color.lerp` for every colour and for each `dataViz` entry) so theme transitions and tests behave correctly.
3. **Material adapters.** `buildLockinColorScheme(Brightness, LockinColors)` creates the explicit `ColorScheme` from section 2.6. `buildLockinTheme(Brightness)` creates `ThemeData` with `colorScheme`, `extensions: [lockin]`, `scaffoldBackgroundColor: lockin.canvas`, `canvasColor: lockin.canvas`, and the component themes in section 2.7.2.

`LockinColors` fields, grouped by purpose:

- Surfaces and overlays: `canvas`, `surface`, `surfaceElevated`, `surfaceMuted`, `surfaceSelected`, `surfaceInverse`, `onSurfaceInverse`, `scrim`.
- Content and focus: `ink`, `inkSecondary`, `inkTertiary`, `inkDisabled`, `onPrimary`, `focusRing`, `focusRingOnInverse`.
- Borders and interaction: `border`, `borderStrong`, `borderInteractive`, `borderDisabled`, `stateHover`, `statePressed`, `stateDragged`, `disabledSurface`.
- Inputs: `inputBackground`, `inputBackgroundDisabled`, `inputBorder`, `inputBorderFocus`, `inputBorderError`, `inputPlaceholder`.
- Navigation: `navBackground`, `navBorder`, `navSelectedForeground`, `navUnselectedForeground`, `navIndicator`, `navHoverOverlay`, `navPressedOverlay`.
- Functional: `success`, `onSuccess`, `successTint`, `warning`, `onWarning`, `warningTint`, `danger`, `onDanger`, `dangerTint`, `info`, `onInfo`, `infoTint`.
- Data and progress: `chartPrimary`, `chartSecondary`, `chartGrid`, `chartAxis`, `chartTrack`, `chartPositive`, `chartNegative`, `chartWarning`, `chartInfo`, `progressTrack`, `progressFill`, `progressComplete`, `dataViz` (ordered five-step list, index 0 = empty, index 4 = peak).

Implementation shape:

```dart
// Explicit scheme from semantic tokens; no fromSeed, no uncontrolled roles.
final scheme = ColorScheme(
  brightness: Brightness.light,
  primary: tokens.ink,
  onPrimary: tokens.onPrimary,
  // ...every role from the section 2.6 table, including fixed roles...
  surfaceTint: const Color(0x00000000),
  scrim: tokens.scrim,
);

final theme = ThemeData(
  useMaterial3: true,
  colorScheme: scheme,
  extensions: [tokens],
  scaffoldBackgroundColor: tokens.canvas,
  canvasColor: tokens.canvas,
);
```

Widget access rules:

- Use `Theme.of(context).colorScheme` for standard Material component roles and `Theme.of(context).extension<LockinColors>()!` for extended tokens. A small `BuildContext` extension may expose `context.lockin` and `context.colors`, but it must not add new colours.
- Feature code never writes raw `Color(0x...)`, `#RRGGBB`, `AppColors.*`, or `Colors.*` for brand, surface, text, border, or state colours. `Colors.transparent` is replaced by the transparent token/explicit transparent elevation where needed.
- Apply text colour at the usage site (`ink`, `inkSecondary`, `inkTertiary`, or a functional token). `TextTheme` carries family, size, weight, and tracking only; it must not bake in `inkSecondary`.
- Use `surfaceElevated` only for overlay surfaces (dialogs, menus, sheets, dropdowns). Use `surface` for a distinct tool block, and `canvas` for the page and rows.
- Use state tokens directly for neutral overlays. For filled ink or functional buttons, apply the same alpha byte as `stateHover`/`statePressed`/`stateDragged` to the button's foreground token (`onPrimary`, `onDanger`, and so on). Never layer `ink` over an `ink` fill.
- `LockinColors.lerp` and `copyWith` are required for the `ThemeExtension` contract and tests. `dataViz` must be an immutable ordered list of five colours so index order cannot drift.
- `surfaceTint` must remain transparent in both themes. Tests must assert this and assert that the neutral surface/chrome roles are not blue-seeded.

#### 2.7.2 Component theme mapping

Every component theme is derived from `ColorScheme` and `LockinColors`. A component must not introduce a local colour default that bypasses these mappings.

| Component / theme | Token mapping and rules |
| --- | --- |
| `Scaffold` / base | `scaffoldBackgroundColor: canvas`; `canvasColor: canvas`; `primaryColor: ink`; `dividerColor: border`; `splashColor`/`highlightColor` use state overlays or transparent where custom ink responses handle them. |
| `AppBarTheme` | `backgroundColor: canvas`; `foregroundColor: ink`; `surfaceTintColor: transparent`; `elevation: 0`; `scrolledUnderElevation: 0`; `shadowColor: transparent`; divider, when scrolled, uses `border`. |
| `CardThemeData` | `color: surface`; `surfaceTintColor: transparent`; `shadowColor: transparent`; `elevation: 0`; shape: 8px radius with 1px `border`; margin zero. Reserved for a genuine tool surface, not rows. |
| `DividerThemeData` | `color: border`; `thickness: 1`; `space: 1`; row-level insets set by the row. |
| `DialogThemeData` | `backgroundColor: surfaceElevated`; `surfaceTintColor: transparent`; `elevation: 0`; `barrierColor: scrim`; shape: 12px radius with 1px `border`. |
| `BottomSheetThemeData` | `backgroundColor: surfaceElevated`; `modalBackgroundColor: surfaceElevated`; `modalBarrierColor: scrim`; `surfaceTintColor: transparent`; `elevation: 0`; `modalElevation: 0`; top radius 16; `dragHandleColor: borderStrong`. |
| `MenuThemeData` / `PopupMenuThemeData` | Background `surfaceElevated`; `surfaceTintColor: transparent`; elevation 0; 8px radius with 1px `border`; item text `ink`; destructive item `danger` with icon/label; divider `border`. |
| `SnackBarThemeData` | `backgroundColor: surfaceInverse`; content, action, and close icon `onSurfaceInverse`; `elevation: 0`; 8px radius. |
| `FilledButtonThemeData` | Enabled background `ink`, foreground `onPrimary`; disabled background `disabledSurface`, foreground `inkDisabled`; overlay uses `onPrimary` with the `stateHover`/`statePressed` alpha bytes; elevation 0; 8px radius; minimum height 48. Destructive filled style overrides background `danger`, foreground `onDanger`, hover/press overlay `onDanger` alpha; same disabled tokens. |
| `OutlinedButtonThemeData` | Background transparent; foreground `ink`; side 1px `borderInteractive`; disabled foreground `inkDisabled`, side `borderDisabled`; overlay `stateHover`/`statePressed`; elevation 0; 8px radius; minimum height 48. |
| `TextButtonThemeData` | Foreground `ink`; disabled `inkDisabled`; overlay `stateHover`/`statePressed`; 8px radius; minimum height 48. Destructive text action uses `danger`, disabled `inkDisabled`. |
| `IconButtonThemeData` | Foreground `ink` (or `inkSecondary` in muted contexts); disabled `inkDisabled`; overlay `stateHover`/`statePressed`; minimum 48x48; icon size 24. |
| `FloatingActionButtonThemeData` | Create actions are retired from the UI. If a legacy FAB remains temporarily: background `ink`, foreground `onPrimary`, elevation 0, 8px radius. |
| `CheckboxThemeData` | Checked fill `ink`, check `onPrimary`; unchecked transparent with 1.5px `borderInteractive`; disabled fill `disabledSurface`, check `inkDisabled`, border `borderDisabled`; overlay `stateHover`/`statePressed`. |
| `RadioThemeData` | Selected `ink`; unselected `borderInteractive`; disabled `inkDisabled`/`borderDisabled`; overlay `stateHover`/`statePressed`. |
| `SwitchThemeData` | Selected track `ink`, selected thumb `onPrimary`; unselected track `surfaceMuted`, outline `borderInteractive`, thumb `ink`; disabled `disabledSurface`/`inkDisabled`/`borderDisabled`; overlay `stateHover`/`statePressed`. The selected thumb uses `onPrimary` so it remains visible on the ink track. |
| `SegmentedButtonThemeData` | Selected background `ink`, foreground `onPrimary`; unselected transparent with foreground `ink` and side `borderInteractive`; disabled `disabledSurface`/`inkDisabled`/`borderDisabled`; overlay state layers; 8px radius. |
| `ChipThemeData` | Background transparent; foreground `ink`; side `borderInteractive`; selected background `ink`, selected foreground `onPrimary`; disabled tokens above; 8px radius; filter chips only, no category chip fills. |
| `InputDecorationTheme` | `filled: true`; fill `inputBackground`; disabled fill `inputBackgroundDisabled`; enabled border 1px `inputBorder`; focused border 2px `inputBorderFocus`; error border 1px `inputBorderError` (focused error 2px `inputBorderError`); disabled border 1px `borderDisabled`; hint `inputPlaceholder`; label and helper `inkSecondary`; error text `danger`; prefix/suffix icons `inkSecondary`; 8px radius. |
| `TextSelectionThemeData` | Cursor `ink`; selection `surfaceSelected`; selection handle `ink`. Selected text uses `ink` (14.22:1 light / 12.95:1 dark). |
| `NavigationBarThemeData` | Background `navBackground`; elevation 0; `surfaceTintColor: transparent`; indicator transparent (use the 2px `navIndicator` line/indicator); selected icon/label `navSelectedForeground`; unselected `navUnselectedForeground`; overlay `navHoverOverlay`/`navPressedOverlay`; height 64; label style `labelM`. If the custom bar remains, consume the same tokens and remove the unused `navigationBarTheme`. |
| `ProgressIndicatorThemeData` | `color: progressFill`; `linearTrackColor: progressTrack`; `circularTrackColor: border`; `refreshBackgroundColor: surface`. Use `progressComplete` only for an explicitly completed goal with a label/check; no gradient. |
| `SliderThemeData` | Active track and thumb `ink`; inactive track `borderInteractive` (not `border`, which is a separator token); overlay `stateHover`/`statePressed`; disabled active/thumb `inkDisabled`, disabled inactive `borderDisabled`. |
| `ListTileThemeData` | Tile background transparent; text `ink`; icon `inkSecondary`; selected text/icon `ink`; selected tile `surfaceSelected`. |
| `TabBarThemeData` | Selected label/icon and indicator `ink`; unselected label/icon `inkSecondary`; divider `border`. |
| `TooltipThemeData` | Background `surfaceInverse`; text `onSurfaceInverse`; 4px radius; no decorative shadow. |
| `ScrollbarThemeData` | Thumb `inkTertiary`; track transparent; 4px thickness; no default Material blue. |
| `DrawerThemeData` | Background `surfaceElevated`; scrim `scrim`; `surfaceTintColor: transparent`; elevation 0. |
| Date/time pickers and other Material defaults | Inherit the explicit neutral `ColorScheme`; never rely on seeded tonal roles. Set `surfaceTintColor: transparent` on any wrapper. |

Widget rules that follow from the mapping:

- `ColorScheme` is the source for standard Material controls; `LockinColors` is the source for success, warning, danger, info, state layers, selected/disabled states, inputs, navigation, charts, progress, and refined borders. Do not read both for the same decision unless the mapping table above defines it.
- `surfaceTint` is transparent everywhere. Do not use `elevation` to create surface steps; use `surface`, `surfaceElevated`, `surfaceMuted`, and `border`.
- Text colours are applied at the usage site; no text style bakes in a colour. Replacing the theme must not leave feature code referencing old blue/cyan palette constants or raw hex values.

## 3. Typography

Status: finalized in Module 1.3 as an approved design specification. Implementation is pending in the UI foundations phase described in `IMPLEMENTATION_CONSTRAINTS.md` section 4.

### 3.1 Families and weights

| Role | Family | Bundled static weights | Use |
| --- | --- | --- | --- |
| Editorial display | **Newsreader** (OFL) | 400, 500, 600 | Page titles, the Today greeting, auth titles, weekly review prompts, and large reflective statements. |
| UI, body, and controls | **Archivo** (OFL) | 400, 500, 600 | Body copy, titles, metadata, labels, buttons, navigation, inputs, ledger rows, and ALL operational headings. |
| Numerals | **Archivo** (OFL) | 500, 600 with tabular figures | Stats, timers, counters, money amounts, progress values, and dates in tables. |
| Development fallback | Platform default sans (`SF Pro` / `Roboto`) | Platform default | Temporary fallback only if bundled assets are missing during development; never a release style. |

Weight assignments:

| Weight | Archivo uses | Newsreader uses |
| --- | --- | --- |
| 400 Regular | `bodyL`, `bodyM`, `bodyS`, input values, helper copy, and all sentence-case descriptive text. | Optional lighter weight for a long reflective prompt or pull quote set at `displayM` or larger. Never used for UI, controls, rows, or body prose. |
| 500 Medium | `labelM`, `timer`, navigation labels, chips, tabs, compact neutral controls, and quiet label/action text where specified. | Default display weight for `displayXL`, `displayL`, `displayM`, the wordmark, page titles, Today greeting, auth titles, and weekly review prompts. |
| 600 SemiBold | `titleL`, `titleM`, `titleS`, `labelL`, `overline`, `numericL`, `numericM`. | Rare emphasis inside a reflective moment only (for example, the active single-line Weekly review prompt or a focus completion summary title). Never used for operational headings or body copy. |

Rules:

- Bundle the three static files per family locally with their `OFL.txt` licences. Do not fetch fonts at runtime; Lockin is offline-first.
- Bundle static weights only. Avoid variable-font axes that may behave differently across platforms.
- Do not use weights 700–900. Do not rely on synthetic bold or synthetic italic; if an italic style is ever needed, bundle an explicit italic asset and update this specification first.
- Do not add a third family. Do not use monospace for the focus timer; use Archivo tabular figures.
- Newsreader is a display face, not a body face. Use it only for page titles, the Today greeting, auth titles, weekly review prompts, focus completion summaries, and large reflective statements.
- Operational titles, buttons, labels, inputs, rows, tables, and data use Archivo.
- The wordmark "Lockin" uses the `displayL` token (Newsreader 500, 32/38, tracking -0.6), sentence case, ink on paper or paper on ink. No gradient, outline, or icon lockup required.

### 3.2 Type scale

All sizes, line heights, and tracking values are fixed tokens. Sizes, line heights, and tracking are logical pixels; Flutter `TextStyle.height` is the line-height multiplier (`line px / size px`), rounded to four decimal places below. The px pair is the target line height.

| Token | Family / weight | Size / line (px) | Flutter `height` | Tracking (px) | OpenType / case | Use |
| --- | --- | --- | --- | --- | --- | --- |
| `displayXL` | Newsreader 500 | 40 / 44 | 1.1 | -1.0 | Default case | Today greeting; one hero reflective moment per screen. |
| `displayL` | Newsreader 500 | 32 / 38 | 1.1875 | -0.6 | Default case | Top-level page titles: Today, Tasks, Habits, Stats, Settings, Weekly review; auth wordmark. |
| `displayM` | Newsreader 500 | 26 / 32 | 1.2308 | -0.4 | Default case | Auth titles, focus completion summary title, weekly review prompts. |
| `titleL` | Archivo 600 | 20 / 26 | 1.3 | -0.2 | Default case | Section titles, dialog titles, form section headings. |
| `titleM` | Archivo 600 | 16 / 22 | 1.375 | 0 | Default case | Row titles, detail app-bar titles, dialog/menu headings where compact. |
| `titleS` | Archivo 600 | 14 / 20 | 1.4286 | 0 | Default case | Compact row titles, card/tool headings, menu items using a title style. |
| `bodyL` | Archivo 400 | 16 / 24 | 1.5 | 0 | Default case | Primary body copy, task titles, habit titles, input values. |
| `bodyM` | Archivo 400 | 14 / 22 | 1.5714 | 0 | Default case | Secondary body copy, descriptions, context lines, dialog body, snackbar text. |
| `bodyS` | Archivo 400 | 13 / 18 | 1.3846 | 0 | Default case | Metadata, timestamps, helper and error text, schedule, streak, field labels, chart labels. |
| `labelL` | Archivo 600 | 14 / 18 | 1.2857 | 0.1 | Default case | All button labels, primary actions, text actions, inline actions. |
| `labelM` | Archivo 500 | 12 / 16 | 1.3333 | 0.2 | Default case | Bottom navigation labels, chips, segmented controls, tabs, compact labels. |
| `overline` | Archivo 600 | 11 / 16 | 1.4545 | 1.2 | Uppercase | Real context labels only: date on Today, week range, settings group label. |
| `numericL` | Archivo 600 | 40 / 44 | 1.1 | -0.5 | Tabular figures | Headline stats and the primary balance/net figure. |
| `numericM` | Archivo 600 | 24 / 28 | 1.1667 | -0.2 | Tabular figures | Metric values, counters, and compact numeric summaries. |
| `timer` | Archivo 500 | 64 / 64 | 1.0 | -2.0 | Tabular figures | Focus timer. Expanded screens may use 72/72, tracking -2.2, height 1.0. |

Tracking rationale:

- Large Newsreader display sizes use progressive negative tracking (`-1.0`, `-0.6`, `-0.4`) to keep serif titles compact and editorial.
- Archivo titles use `0` tracking, except `titleL` at `-0.2` to balance its 20px semibold weight.
- Body styles use `0` tracking. Never add positive tracking to lowercase body text.
- Small control labels use slight positive tracking (`+0.1`, `+0.2`) for clarity at 12–14px. `overline` uses `+1.2` because it is uppercase.
- Large numeric styles tighten tracking like display type; `timer` is tightest at `-2.0` to keep the fixed-width digit rhythm compact.

### 3.3 Hierarchy and usage

Use the hierarchy in this order: page title, section title, row/item title, body, metadata/control. A screen uses one primary page title and one dominant action.

| Surface / area | Typography assignment |
| --- | --- |
| Standard top-level page header | Optional context `overline` (only when real context exists), page title `displayL` in `ink`, optional context line `bodyM` in `inkSecondary`. |
| Today | Date `overline`; greeting `displayXL`; one-line context `bodyM`; section headers `titleL`; Top 3 row titles `bodyL`; progress values `numericM` or `labelL`; metadata `bodyS`. No second hero display size. |
| Tasks and Habits | Page title `displayL`; filter chips/segmented control `labelM`; section/group titles `titleL`; row titles `bodyL`; metadata `bodyS`; streak/progress values `bodyS` or `numericM`; group labels `overline` only when needed. |
| Stats | Page title `displayL`; headline metric values `numericL`; secondary metrics `numericM`; metric labels and chart labels `bodyS`; chart overline labels only for short context; observations section `titleL`; body `bodyM`. |
| Settings | Page title `displayL`; group labels `overline` in `inkSecondary`; row titles `bodyL` or `titleM`; subtitles `bodyS`; values `bodyS` or `numericM`. |
| Weekly review | Page title `displayL`; reflection prompts `displayM` (Newsreader); week/support text `bodyS`/`bodyM`; metric values `numericM`; field values `bodyL`; actions `labelL`. |
| Focus | Timer `timer`; task context `bodyM`; status and blocking summary `bodyS`; completion summary title `displayM`; completion details `bodyM`; controls `labelL`. |
| Auth | Wordmark `displayL`; title `displayM`; subtitle `bodyM` in `inkSecondary`; input values `bodyL`; field labels/helpers/errors `bodyS`; primary action `labelL`. |
| Detail and form pages | App-bar title `titleM` or `titleL` (Archivo), no duplicate body page title; form section headings `titleL`; field text `bodyL`; labels/helpers/errors `bodyS`; bottom save action `labelL`. |
| Rows and lists | Row title `bodyL` (task/habit) or `bodyL`/`titleM` (settings); row metadata `bodyS` in `inkSecondary`; trailing values `bodyS` or `numericM`; section action `labelL`. |
| Dialogs, sheets, menus | Dialog title `titleL`; dialog body `bodyM`; sheet/page section headings `titleL`/`titleM`; menu items `bodyM` or `titleS`; dialog actions `labelL`; snackbar text `bodyM` with `labelL` action. |

Rules:

- **One display tier per screen** as the normal case: choose `displayXL` or `displayL` for the page title. Weekly review is the deliberate exception: `displayL` page title plus `displayM` reflection prompts. Do not use Newsreader in rows, buttons, navigation, inputs, or data.
- **Two weights per screen, three sizes per section.** Archivo 400 carries body and metadata; Archivo 600 carries titles and emphasis; 500 is reserved for labels/navigation/timer. If a section needs more hierarchy than that, simplify the content instead of adding styles.
- **Colour is not baked into type roles.** `TextTheme` styles define family, size, weight, line height, tracking, and features only. Apply `ink`, `inkSecondary`, `inkTertiary`, or a functional colour at the usage site. `bodyMedium` and `bodySmall` must not default to muted text.
- **Completed rows** keep `bodyL` with `inkSecondary` and a strikethrough applied at the usage site; metadata stays `bodyS` in `inkSecondary`. Completion also has the checkbox/check mark and semantics, never colour alone.
- **Sentence case everywhere**, except `overline` and acronyms such as XP or URL. Uppercase is applied to the string at usage; the type token only carries the tracking and size.
- **No decorative overlines on every screen.** Use `overline` only when it carries real context: the date on Today, the week range on Weekly review, a group label in Settings. Do not pair an overline with every page title.
- **Line length:** 45–75 characters for body text. Constrain reading content to 720px; data views to 960px; forms to 560px; dialogs to 480px.
- **Truncation:** titles may wrap to two lines. Metadata wraps before truncating. Never clip text with a fixed-height container. App-bar detail titles are single-line and ellipsize with an accessible full label/tooltip if space is insufficient.
- **No letter-spacing on lowercase body text.** Keep tracking at 0 for body, `titleM`, and `titleS`; use negative tracking only on large display and numeric styles, and the small positive values listed for labels and overline.

### 3.4 Numeric typography

- **Always use tabular figures** (`FontFeature.tabularFigures()`) for stats, timers, counters, progress values, money amounts, dates in tables, and aligned numeric columns. Never use a monospace family for numbers.
- `numericL` is for one headline value or balance per screen region. `numericM` is for grid metrics, counters, and compact summaries. Ledger and table cells use `bodyM`/`bodyS` with the tabular font feature so rows keep body rhythm.
- Right-align money amounts, table numbers, and trailing numeric values. Align decimal points where columns allow. Always include units, signs, or labels ("12 days", "48 min", "+$120.00", "−$18.50"); never rely on colour alone for positive/negative values.
- Use an explicit minus sign `−` (U+2212) rather than a hyphen for negative values where typography is controlled, and state a leading `+` for positive deltas. Round percentages and averages unless precision is meaningful; state the period explicitly.
- **Focus timer:** use `timer` (Archivo 500, 64/64, tracking -2.0, tabular) in `ink`, formatted as `25:00`. On expanded screens the timer may step to 72/72, tracking -2.2, height 1.0. Keep it inside `FittedBox(fit: BoxFit.scaleDown)` within the maximum 320px ring so large text scales never clip digits. Do not use monospace, a gradient, or a glow.

### 3.5 Controls, buttons, and navigation typography

| Context | Token | Rules |
| --- | --- | --- |
| Primary, secondary, text, and destructive buttons | `labelL` (14/18, 600, +0.1) | Sentence case, no uppercase, no italic. One line preferred; never clip at 200% scale. Use `minHeight: 48` and let the button grow with text. |
| Icon buttons and app-bar actions | Icon only; tooltip/label text `bodyS` in the tooltip surface | Keep the 48x48 target. Labeled app-bar actions use `labelL`. |
| Bottom navigation | `labelM` (12/16, 500, +0.2) | Labels always visible, one line. Selected and unselected use the same weight; state is carried by `ink`/`inkSecondary` colour, filled icon pairing, and the 2px indicator. Use `minHeight: 64` plus safe area and allow the bar to grow with text scale rather than clipping. |
| Chips and filter controls | `labelM` (12/16, 500, +0.2) | Sentence case. Selected and unselected keep the same weight. Height is minimum 32 and grows with text; filter chip rows scroll horizontally on narrow screens. |
| Segmented controls and tabs | `labelM` (12/16, 500, +0.2) | Sentence case, no uppercase. Minimum height 40. On narrow screens or at 200% text, scroll horizontally or move to a menu instead of squeezing labels. |
| Text fields and inputs | Value `bodyL` (16/24, 400); label, helper, and error `bodyS` (13/18, 400) | Placeholder uses `bodyL` with `inputPlaceholder`. Labels stay visible; placeholders never replace labels. Error helper uses `danger` plus error icon/semantics. |
| Menus and popup items | `bodyM` (14/22, 400) or `titleS` (14/20, 600) | Destructive items use `danger` text with an icon/label; no coloured icons by default. |
| Overline / group label | `overline` (11/16, 600, +1.2, uppercase) | Context only. Never use it for buttons, navigation, or repeated page names. |

Rules:

- Do not introduce a separate "button" font family or weight; all controls use Archivo from the same token table.
- Do not use letter-spaced uppercase for navigation or buttons. Only `overline` is uppercase and tracked.
- All interactive text remains a 48x48 minimum target; compact chips may be visually 32 high but sit inside a 48px touch area where the layout allows.
- App bars on standard pages hold actions only; the page title is the content header (`displayL`). Detail pages may show a single `titleM`/`titleL` app-bar title and never a two-line eyebrow plus title.

### 3.6 Line height, line length, and text spacing

- Display styles are tight (`1.10–1.23`) for editorial headlines. Titles use `1.30–1.43`. Body styles use comfortable reading ratios (`1.38`, `1.50`, `1.57`). Labels stay compact (`1.29–1.33`); overline is `1.45`; timer is `1.0`.
- Do not override line height locally to tighten multi-line body copy. If a single-line context needs optical centring, use alignment/padding rather than changing `height`.
- Reading text is capped at 720px and 45–75 characters per line. On wide screens, constrain the text column rather than enlarging the font.
- Use the spacing tokens in section 4 for separation between text blocks. Do not use extra line breaks instead of layout spacing.
- Never remove the built-in line height to make a fixed row fit; let the row grow using `minHeight` and padding.

### 3.7 Text scaling, accessibility, and responsive behaviour

Text scaling:

- Use Flutter's automatic `MediaQuery.textScalerOf(context)` support and test at 100% and 200%. Do not disable, clamp, or override system text scaling.
- Support text scaling up to **200%** without clipping, overlap, or loss of function. At 200%, titles may wrap to two lines; metadata wraps before truncating; buttons and navigation grow in height; segmented controls scroll or become a menu; chip rows scroll.
- Use `minHeight` rather than fixed heights on text rows, buttons, navigation, and chips. Use `Wrap`, `Flexible`, and `Expanded` instead of unbounded `Row` text.
- `FittedBox(fit: BoxFit.scaleDown)` is allowed only for the focus timer digits or a large numeric readout that cannot wrap. Never shrink body copy, labels, or titles with `FittedBox` to force fit.
- Keep `overline` for short context labels only (11px is the smallest style). Never use `overline` for sentences, body copy, or interactive labels.
- Expose page and section titles with heading semantics (`Semantics(header: true)` or the appropriate Material heading role). Screen-reader order follows page title, primary action, then content sections.
- Meet the contrast targets in section 7.1 (body/readable text at least 4.5:1; large text at least 3:1). Never bake muted colours into `TextTheme`.
- Preserve meaning when text is bolded by accessibility settings: avoid fixed heights that clip bold glyphs, and test with both bold text and 200% scaling.
- All interactive text and controls keep 48x48 touch targets even when visual typography is compact.

Responsive behaviour:

| Window class | Typography behaviour |
| --- | --- |
| Compact (<600) | Default phone layout. Use the base tokens without shrinking type. Page margin 20. Display titles may wrap to two lines at 320px width. Bottom navigation uses `minHeight` 64 + safe area. Focus timer uses `timer` 64/64. |
| Medium (600–1023) | Same type sizes. Centre content and cap widths (reading 720, data 960, form 560, dialog 480, sheet 640). Data views may use two columns; no automatic font enlargement. |
| Expanded (≥1024) | Same type sizes. Centre and cap content. Focus timer may step to 72/72 (w500, tracking -2.2, height 1.0) when the ring has room. Data views use 2–3 columns (4 for summary metrics). Do not stretch body lines beyond 720px. |

- Do not introduce fluid font sizes or per-breakpoint text scales. Typography stays constant; layout and line wrapping respond.
- Test every migrated screen at 320x640 logical pixels with 100% and 200% text scale, in both light and dark themes.
- Respect reduced-motion and haptics rules in section 6 independently of typography; text never animates except for the allowed colour/strikethrough transitions on completion.

### 3.8 Flutter `TextTheme` mapping and custom tokens

Implementation contract (planned `lib/core/theme/lockin_typography.dart`, created in the UI foundations phase; no Dart files were changed in Module 1.3):

1. **Single source of styles.** `LockinTypography extends ThemeExtension<LockinTypography>` exposes all 15 tokens from section 3.2 as colour-free `TextStyle` values. It implements `copyWith` and `lerp` and is registered in `ThemeData.extensions` alongside `LockinColors`. Access via `Theme.of(context).extension<LockinTypography>()!` or a small `BuildContext` helper such as `context.lockinType`.
2. **Colour-free definitions.** Every token sets only `fontFamily`, `fontSize`, `fontWeight`, `height`, `letterSpacing`, and (for numeric tokens) `fontFeatures: const [FontFeature.tabularFigures()]`. No token sets `color`, `backgroundColor`, `decoration`, or `decorationColor`. The same metrics apply in light and dark themes.
3. **Font declarations.** Declare `Archivo` (weights 400, 500, 600) and `Newsreader` (weights 400, 500, 600) under `flutter: fonts:` in `pubspec.yaml`, with local asset files and `OFL.txt` licences. Use the existing `package:material_ui/material_ui.dart` import convention (`IMPLEMENTATION_CONSTRAINTS.md` C18).
4. **Material `TextTheme`.** `buildLockinTextTheme(LockinTypography type)` returns a `TextTheme` mapped from the same token instances:

| Material `TextTheme` role | Lockin token | Family | Notes |
| --- | --- | --- | --- |
| `displayLarge` | `displayXL` | Newsreader | Today greeting / hero reflection. |
| `displayMedium` | `displayL` | Newsreader | Top-level page title; wordmark. |
| `displaySmall` | `displayM` | Newsreader | Auth title; focus completion title; weekly review prompts. |
| `headlineLarge` | `displayM` | Newsreader | Semantic alias for reflective headings. |
| `headlineMedium` | `titleL` | Archivo | Preferred Material role for section headings. |
| `headlineSmall` | `titleM` | Archivo | Dialog and compact detail headings. |
| `titleLarge` | `titleL` | Archivo | Material title role alias. |
| `titleMedium` | `titleM` | Archivo | Row/detail titles. |
| `titleSmall` | `titleS` | Archivo | Compact titles and menu items. |
| `bodyLarge` | `bodyL` | Archivo | Primary body, task/habit titles, input values. |
| `bodyMedium` | `bodyM` | Archivo | Secondary body, descriptions, dialog body. |
| `bodySmall` | `bodyS` | Archivo | Metadata, helper text, labels. |
| `labelLarge` | `labelL` | Archivo | Buttons and primary/inline actions. |
| `labelMedium` | `labelM` | Archivo | Navigation, chips, segmented controls, tabs. |
| `labelSmall` | `labelM` | Archivo | Deliberately mapped to `labelM`, not `overline`, so Material widgets never inherit accidental uppercase. |

5. **Custom tokens.** `overline`, `numericL`, `numericM`, and `timer` have no dedicated Material `TextTheme` slot. Feature code reads them from the `LockinTypography` extension (for example `context.lockinType.timer`, `context.lockinType.numericL`). They remain available there alongside all other tokens. Do not encode `overline` as `labelSmall` or rely on a global uppercase text transform.
6. **Component theme wiring.** Component themes set their text styles from the mapped tokens: `NavigationBarThemeData` label `labelM`, buttons `labelL`, inputs value `bodyL` with label/helper/error `bodyS`, dialog title `titleL` and body `bodyM`, app-bar detail title `titleM`/`titleL`, and snackbar `bodyM`/`labelL`. Feature widgets consume `TextTheme`/`LockinTypography` and apply colour at the usage site.
7. **Example token definition:**

```dart
// Shape of a custom numeric token; colour is never set here.
const TextStyle(
  fontFamily: 'Archivo',
  fontSize: 24,
  fontWeight: FontWeight.w600,
  height: 1.1667,
  letterSpacing: -0.2,
  fontFeatures: [FontFeature.tabularFigures()],
)
```

8. **Migration contract.** The current `AppTextStyles.createTextTheme` is system-font-only, bakes muted colours into body roles, and the Focus timer uses a monospace family (`IMPLEMENTATION_CONSTRAINTS.md` C7). Phase 1 replaces it with this token system, bundles the fonts, and adds token tests for colour-free styles, exact metrics, transparent `surfaceTint`, and text scaling before screen migration begins.

Acceptance checks for typography implementation:

- [ ] Only Archivo and Newsreader appear as `fontFamily` values in the app theme; no monospace and no feature-level font overrides.
- [ ] All 15 tokens match section 3.2 exactly, including `height`, `letterSpacing`, and tabular features.
- [ ] `TextTheme` roles map as in the table above; no `color` is baked into any token.
- [ ] `overline` is used only for real context; no decorative uppercase eyebrows remain.
- [ ] Navigation, buttons, chips, inputs, and dialogs use the control typography in section 3.5.
- [ ] Light/dark, 320px width, and 200% text scale show no clipping or overlap.
- [ ] Focus timer is Archivo tabular, not monospace, and scales safely inside the ring.

## 4. Spacing, dimensions, and layout

Status: finalized in Module 1.4 as an approved design specification (spacing scale, page layout, component dimensions, touch targets, responsive rules, screen-specific layouts, and the Flutter layout contract). Implementation is pending in the UI foundations phase (`IMPLEMENTATION_CONSTRAINTS.md` section 4). All values in this section are logical pixels. Spacing and dimensions are separate from colour (section 2) and typography (section 3).

### 4.1 Spacing scale

Base unit: **4px**. Rhythm: **8px**. Ten tokens cover every recurring gap; do not add tokens that duplicate an existing step.

| Token | Value | Class | Intended use | Examples |
| --- | --- | --- | --- | --- |
| `space1` | 4 | Micro / icon-to-label | Tight inline gaps where elements read as one unit | Overline → page title; field label → field; helper/error gap below a field; 16px inline glyph → label; task checkbox target → title. |
| `space2` | 8 | Compact component | Gaps between compact controls and within small stacks | Chip gap; metadata wrap gap; title → context line; icon/label gap in 20px controls; list line gap (title → metadata). |
| `space3` | 12 | Compact component padding | Internal padding and close stacks | Button vertical padding; field padding; divider-free stack gap; row metadata gaps; section header → content. |
| `space4` | 16 | Standard component | Standard stacks, field groups, list/detail gaps | Between form fields; dialog title → body; dialog actions gap; icon-only spacing inside overlays; inline action gap. |
| `space5` | 20 | Standard / screen edge | Phone page margin, surface padding, wide button padding | Compact page horizontal margin; surface padding; dialog and bottom-sheet side padding; primary/secondary button horizontal padding. |
| `space6` | 24 | Section | Page header bottom gap; dialog padding; navigation clearance base | Page header → content; dialog padding; clear gap below a filter bar; bottom padding added to navigation clearance. |
| `space8` | 32 | Section / large separation | Gap between major sections; form section separation; full-screen route bottom padding | Before a section header; between form sections; destructive action separation; full-screen page bottom padding. |
| `space10` | 40 | Large section separation | Rare large break between distinct page blocks on full-screen editorial layouts | Only where a 32 gap would compress two statement blocks (for example Focus completion, Weekly review reflective block on expanded widths). Never between ordinary rows or controls. |
| `space12` | 48 | Screen-level breathing | Full-page empty/error vertical padding; generous screen breathing room | Empty/error state vertical padding; minimum bottom breathing room on roomy full-screen states. |
| `space16` | 64 | Screen-level / hero | Maximum page-level breathing on medium/expanded centered states | Large centered empty/error, auth, or Focus completion blocks on expanded widths; bottom navigation minimum height token (section 4.3). Never used inside rows, forms, or controls. |

When to use a token and when a one-off value is justified:

- Use a spacing token for every gap, padding, margin, and stack that repeats, aligns content, or separates sections.
- A raw one-off value is justified only for: (a) component geometry fixed in section 4.3 (icon sizes, heatmap cells, calendar grid, timer ring, chart plot heights, book cover ratio, switch/checkbox visual geometry); (b) optical/hairline values of 1–2px (1px border/divider, 2px focus ring/indicator/progress rule, 3px heatmap gap); (c) breakpoints and maximum content widths in section 4.5; (d) platform/system insets from `MediaQuery`.
- Every other value must use a token. Raw 10, 14, 18, 22, 26, 36, 44, 54, 56, 68 as layout spacing or padding is not allowed; map it to the nearest approved token or listed component dimension.
- 2px is allowed only for hairlines, indicators, focus rings, and optical alignment, never as layout spacing.
- Do not use spacing to fake hierarchy when type scale or a divider would do it better.
- Use `space4`/`space5` consistently for horizontal content padding; do not mix 12, 16, and 20 on the same screen.

### 4.2 Screen layout and page margins

**Standard page scaffold** (top-level tabs and primary destinations):

- App bar: 56 high, background `canvas`, elevation 0; the page title lives in content, not the app bar; the app bar holds back/leading and actions only.
- Top content padding: 20 (`space5`) below the app bar on compact; 24 (`space6`) on medium/expanded. The app bar consumes the top status-bar inset; do not add status-bar padding to the body.
- Page header: optional context `overline`; 4 (`space1`) overline → title; title `displayL` (or `displayXL` for the Today greeting); 8 (`space2`) title → optional context line; optional trailing action aligned with the title row.
- Header bottom gap: 24 (`space6`) to the first content, filter bar, or section header.
- Horizontal page margin: 20 compact, 24 medium, 32 expanded. Full-bleed rows and dividers extend edge to edge; row text and controls align to the page margin.
- Content column: capped per content type (reading 720, data 960, form 560) and centered on medium/expanded; left aligned within the page margins on compact.
- Bottom padding: bottom-navigation clearance on tab screens; safe-area bottom + 32 (`space8`) on full-screen routes; a sticky bottom action footer carries its own height plus spacing and safe/keyboard inset.

**Detail/form page**:

- App bar 56: back/close 48×48, detail title `titleM`/`titleL`, actions 48×48; no duplicate page header in the body.
- Body top padding: 16 (`space4`) compact, 20 (`space5`) medium/expanded below the app bar.
- Form column: max width 560 (auth forms use the narrow 400 cap), centered, single column; one column on compact at all text scales.
- Field group spacing: 16 (`space4`) between fields; 32 (`space8`) between form sections; label → field 4 (`space1`); field → helper/error 4 (`space1`).
- Primary save action at the bottom or in the app bar; full width on compact; destructive action separated by 32 (`space8`).
- Sticky footer (if used): 1px `border` top edge, horizontal padding equal to page margin, vertical padding 12 (`space3`), bottom safe inset; grows with text scale; scroll content padding includes footer height + 16.

**Header, section, and group spacing**:

- Page header → first section header: 24 (`space6`).
- Before any subsequent section header: 32 (`space8`); after a section header: 12 (`space3`).
- Section internal gap: 0 with 1px dividers between rows, or 8 (`space2`) between uncarded sibling blocks; 12 (`space3`) between a label and its control.
- Group label (`overline`, used only for real groups): 24 (`space6`) above, 8 (`space2`) below. The first group after a page header uses the page header gap only; do not double it.
- Full-page empty/error vertical padding: 48 (`space12`); large centered states on expanded widths may use 64 (`space16`). Use 40 (`space10`) only for the rare large editorial block separation described in 4.1.
- List padding: rows own horizontal padding equal to the page margin; lists start below the header/filter with 0 top padding unless a group label precedes them; dividers inset to the text start; list bottom padding equals the navigation clearance or safe-area + 32.
- Grouped settings/content: group label + flat rows separated by hairlines; optional 1px top/bottom rule on a group; 32 between groups.

**Safe areas, scrolling, navigation clearance, and keyboard**:

- Edge-to-edge Android and notched iOS: system bars are transparent/edge-to-edge; consume top/bottom insets through `Scaffold`, `AppBar`, and `SafeArea`/`MediaQuery.paddingOf(context)`. Never hardcode status-bar heights or add manual status-bar padding.
- The shell owns the bottom navigation; tab screens do not add a second bottom `SafeArea` or nested `Scaffold` bottom bar. Full-screen routes outside the shell use `SafeArea` top/bottom and never show bottom navigation.
- **Bottom navigation clearance:** every scrollable tab view includes bottom padding equal to the rendered bottom-navigation height (minimum 64 + bottom safe inset, growing with text scale) + 24 (`space6`). Do not hardcode 80, 100, or 64 + 24; derive clearance from the shell/shared `LockinPage` value so 200% text scale cannot hide the last row. Sticky actions and snackbars sit 8 (`space2`) above the bar plus safe inset.
- Scrollable content: one primary scroll view per page; never nest same-axis scroll views. Content scrolls beneath the app bar; a 1px `border` divider appears only when content is scrolled under it. Do not put text in fixed-height containers. Add bottom padding to every list/grid/scroll view even when content fits.
- Keyboard-visible layouts: let `Scaffold` resize for `MediaQuery.viewInsetsOf(context).bottom`; scrollable forms use `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`; the focused field scrolls above the keyboard; a sticky footer lifts above the keyboard inset and scroll content gains extra bottom padding equal to footer height + 16. The bottom navigation does not cover the keyboard; fields and primary actions remain reachable. Never hide required content behind the keyboard.
- Dialogs, bottom sheets, and snackbars include bottom safe inset; dialogs and sheets respect top/bottom safe insets and remain scrollable when height is constrained.

### 4.3 Component dimensions

**Buttons and actions**

| Component | Default | Minimum | Internal padding | Icon | Element spacing | Text-scale / wrap behaviour |
| --- | --- | --- | --- | --- | --- | --- |
| Primary button | Height 48, width content or full width on forms | 48×48 | 20 horizontal (`space5`), 12 vertical (`space3`) | Optional 20, leading/trailing | Icon ↔ label 8 (`space2`) | `labelL`, sentence case; grows vertically; full-width buttons may wrap to 2 lines at 200%; never fixed height |
| Secondary button | Same as primary, 1px `borderInteractive` | 48×48 | 20 / 12 | Optional 20 | 8 | Same as primary; outlined boundary remains visible when wrapping |
| Text/tertiary button | 48-high tap lane, content width | 48×48 | 12 horizontal (`space3`), 12 vertical (`space3`) | Optional 20 | 8 | `labelL`; inline; tap area 48 high even when visual text is smaller; wraps in footers/dialogs |
| Destructive button / destructive text | Same dimensions as primary / text | 48×48 | 20 / 12 (filled); 12 / 12 (text) | Optional 20 | 8 | Same as corresponding button; never placed within 16 of a primary action without separation |
| Icon-only button | 48×48 | 48×48 | 0 (icon centred) | 24 app bar/primary; 20 row/compact | — | Target never shrinks; tooltip + semantics required |
| Floating action button | Not used (retired) | — | — | — | — | Creation lives in the app bar and empty states |

**Inputs, selection, and filters**

| Component | Default | Minimum | Internal padding | Icon | Element spacing | Text-scale / wrap behaviour |
| --- | --- | --- | --- | --- | --- | --- |
| Text field (single-line) | Height 48, radius 8, 1px border | 48 high; grows with text | 12 horizontal, 12 vertical (`space3`) | Leading/trailing 20, 12 inset | Label above: 4 (`space1`); helper/error: 4 below; field gap 16 | `bodyL` value; label/helper/error `bodyS`; field grows vertically; never fixed height if text is large |
| Multiline text field | Min 3 lines (~96), radius 8 | 96 high; grows | 12 / 12 | Optional 20 | 4 to label/helper | Grows with content and 200% text; no fixed height; scrolls internally only beyond max height |
| Search field | Height 48, radius 8 | 48 high | Start 12, end 4 | Leading search 20 (12 inset); clear icon 20 inside 48 target | Icon ↔ text 8; results 16 below | `bodyL`; clear button is a 48×48 target; grows with text scale |
| Dropdown | Closed field 48, radius 8 | 48 high | 12 / 12 | Trailing chevron 20 | 8 to trailing | Menu items min 48 high, 12 horizontal; menu width at least field width, max 320; grows with text |
| Segmented control | Visual height 40, radius 8, 1px border | Visual 40; interactive target 48 high | 12 horizontal per segment | Optional 16 | Icon ↔ label 4; segments contiguous | `labelM`; grows vertically; horizontally scrolls or becomes a menu on narrow screens/200% text; never squeezes labels |
| Filter chip | Visual height 32, radius 8, 1px border | Visual 32; 48-high touch lane | 12 horizontal (`space3`) | Optional 16 | Icon ↔ label 4; chips gap 8 | `labelM`; grows vertically (min 32); horizontal row scrolls when needed; tap lane remains 48 high |
| Checkbox | 20×20 box, radius 4, 1.5px border | 48×48 target | 0 (box centred in target) | Check 16 | Target ↔ row title 4 (task rows); 8 standalone | Box size fixed; row/control grows with text; label belongs to row |
| Switch | Material 3 switch (~52×32 visual) | 48×48 target | 0 | — | 8 before/after | Row grows with text; row tap toggles; switch itself remains 48 target |
| Slider | Track 4 high, thumb 20 | 48-high touch band; thumb ≥48 hit area | Track inset 10 at both ends | Optional value label | Label ↔ slider 8 | Geometry fixed; value label `bodyS` tabular; wraps/grows above slider |
| Calendar day cell | Width = content width / 7; min height 48 | Width 40 at 320px (documented exception); height 48; grows with text | 4 (`space1`) | Activity markers 2–6 | Cells separated by 1px hairlines | Cell numbers `bodyS`/`bodyM`; height grows at 200% text; full cell is the target |
| Menu item | Min height 48 | 48 high | 12 horizontal, 12 vertical | Optional 20 | Icon ↔ label 8 | `bodyM`/`titleS`; menu min width 160, max 320 or field width; grows with text |

**Rows and navigation**

| Component | Default | Minimum | Internal padding | Icon / control | Element spacing | Text-scale / wrap behaviour |
| --- | --- | --- | --- | --- | --- | --- |
| Default list row | Height 64 | 64 high | Horizontal = page margin (20/24/32); vertical 12 | Trailing 20 inside 48 target | Vertical 4; 48-target → text 4; leading icon 20 → text 8 | Grows vertically; title may wrap to 2 lines; subtitle max 2 lines; metadata wraps before truncating |
| Task row | Height 64, divider 1px | 64 high | Horizontal = page margin; vertical 8 | Checkbox 20 in 48×48 target; trailing focus icon 20 in 48×48 target | Checkbox target → text 4; title ↔ metadata 4; metadata wrap gap 8 | Title `bodyL` wraps to 2 lines; metadata `bodyS` wraps; trailing target stays 48; row grows |
| Habit row | Height 72, divider 1px | 72 high | Horizontal = page margin; vertical 12 | Category dot 6; stepper minus/plus 20 icons in 48×48 targets | Dot ↔ name 8; title ↔ metadata 4; stepper targets adjacent to count min width 32 | Title `bodyL`; schedule/streak `bodyS`; row grows; stepper targets never shrink below 48; metadata wraps before stepper squeezes |
| Settings row | Height 64, divider 1px | 64 high | Horizontal = page margin; vertical 12 | Optional leading 20 in `inkSecondary`; trailing chevron 20 or switch in 48 target | Leading icon ↔ text 8; title ↔ subtitle 4; divider inset 48 with leading icon, page margin without | Title `bodyL`/`titleM`; subtitle `bodyS` max 2 lines; grows vertically; trailing control stays ≥48 |
| Link row | Same as settings row | 64 high | Same | Trailing chevron 20 in 48 target | Same | Title may wrap; trailing chevron centred vertically |
| App bar | Height 56 | 56 | Leading/actions 48×48; 4 inset at screen edges | Icons 24; back/close 48 target | Actions gap 8; title ↔ actions 8 | Detail title single-line ellipsises with accessible tooltip/label; standard pages have no title; no two-line title |
| Navigation destination / bottom navigation | Bar min height 64 + bottom safe inset; 5 items | Item ≥48 high × full item width; bar grows | Item horizontal padding 4; vertical 8 | Icon 24; indicator 24×2 at top | Icon ↔ label 4 (`space1`) | `labelM` one line, always visible; selected/unselected same weight; bar grows vertically at 200%; if labels cannot fit, destinations scroll horizontally with the selected item in view; never shrink, ellipsise, or hide labels |

**Overlays, feedback, and states**

| Component | Default | Minimum | Internal padding | Icon | Element spacing | Text-scale / wrap behaviour |
| --- | --- | --- | --- | --- | --- | --- |
| Dialog | Max width 480; radius 12; 1px border | Min side inset 20 compact / 24 medium+ | 24 (`space6`) | Optional 24; close 48 target | Title → body 12; actions gap 8 | Title `titleL`, body `bodyM`; body scrolls when height is constrained; actions Wrap/stack when labels do not fit; width never exceeds available width minus safe insets |
| Bottom sheet | Compact full width; medium/expanded max width 640 centered; top radius 16; drag handle 32×4 | Content height; max available height minus top safe | 20 sides, 20 top (before handle spacing), bottom safe + 20 | Close/dismiss 48 target where present | Handle top 8, handle → content 16; field gap 16; sections 32 | Content scrolls when taller than available height; lifts with keyboard inset; grows with text scale |
| Snackbar | Min height 48; radius 8 | 48 high | 16 horizontal, 12 vertical | Optional 20 | Text ↔ action 8; action min 48×48 | `bodyM` + `labelL` action; grows vertically at 200%; side margin 20 compact / 24 medium+, max width 560 centered on expanded; bottom offset 8 above nav/safe area or 16 above bottom safe with no nav |
| Linear progress | Height 2 in rows; 4 for summary/hero | Height 2 | — | — | Label outside bar, 8 above | Fixed geometry; label `bodyS`/value separate; semantics label + value |
| Circular progress | Initial load 24 diameter; action loading 16; stroke 4 (max 6) | 16 inside button | — | — | Label 8 below/inside as specified | Focus ring is a special case: diameter = clamp(min(content width, available height × 0.48), 160, 320), max 320, stroke 4, inner padding 16 |
| Timer controls | Primary 56 high, min width 160, max width 280; secondary 48 high | Primary 56; secondary 48; both ≥48 wide | Primary 24 horizontal; secondary 20 | Optional 20 | Icon ↔ label 8; control stack gap 12 | `labelL`; centred; grow with text; primary/secondary labels stay single-line and can wrap to 2 lines if constrained |
| Full-page empty state | Centered, max width 360 | Content width | Vertical padding 48 (`space12`); horizontal 0 | 32 outlined `inkSecondary` | Icon → title 16; title → message 8; message → action 24 | Title `titleL`, message `bodyM`; message wraps freely (no fixed line cap); action min 48; scrolls with page when taller than viewport |
| Inline empty/error state | Left aligned at page margin | — | Vertical 8–12 | 20 `inkSecondary`/`danger` | Icon → message 8; message → action 8 | Message `bodyM`; inline text action min 48 high; wraps |
| Loading placeholder (skeleton) | Block radius 8, `surfaceMuted`; text bar 16 title / 12 meta tall | Row skeleton height matches target row minimum | Matches target row pad | Book cover 40×56; metric cell min 88 | Bars gap 8 (`space2`); rows separated by real dividers or 12 | Static or 1.2s opacity pulse; static under reduced motion; no shimmer; placeholders grow with row |

- Rows grow with text scale. Never set a fixed height on a row that contains text; use `ConstrainedBox(minHeight: ...)` / `BoxConstraints(minHeight: ...)`.
- Dividers align with the text start, not the screen edge.
- Component dimension constants are tokens of the layout system, not arbitrary one-off literals in feature code (section 4.8).

### 4.4 Touch targets and accessible spacing

Every interactive element has a minimum hit area of **48×48 logical pixels**, even when its visual mark is smaller. Compact visuals sit inside a 48-high tap lane; targets never shrink with visual density or text scaling.

| Interactive element | Minimum target | Visual size | Spacing rules |
| --- | --- | --- | --- |
| Primary, secondary, text, destructive buttons | 48×48 | Height 48 (primary/secondary/destructive); text-only visual label may be smaller | ≥8 between independent buttons; ≥16 separation before a destructive action near a primary one; forms use 32 before destructive blocks |
| Icon-only action / app-bar action | 48×48 | Icon 20–24 | ≥8 between actions; 4 inset from screen/app-bar edge; tooltip and semantics required |
| Close / dismiss (dialog, sheet, overlay) | 48×48 | Icon 20–24 | 4 inset from overlay edge or 12 from safe edge; never smaller |
| Navigation destination | Item full width × ≥48 high; bar ≥64 + bottom safe | Icon 24, label `labelM` | 5 equal items; bar grows with text; labels never hidden; horizontal scroll only when labels cannot fit |
| Checkbox | 48×48 | 20×20 box, radius 4 | 4 from row title inside task rows; 8 from label standalone; whole box centred in target |
| Switch | 48×48 | Material 3 switch (~52×32) | 8 before/after; row tap toggles; switch retains its own 48 target |
| Filter chip | 48-high lane × ≥48 width | 32 high, radius 8 | 8 horizontal gap between chips; scroll row if needed |
| Segmented control | ≥48 high effective target; ≥48 per segment where labels allow | Visual height 40, radius 8 | Segments contiguous; switches to scroll/menu on narrow/200% text |
| List-row interaction | Whole row ≥64/72 high | Flat row with hairline | Independent controls in a row (checkbox, stepper ±, trailing action) are separate 48×48 targets; ≥8 gap between independent actions where geometry allows; task row checkbox toggles completion and the rest of the row opens detail |
| Stepper (− / +) | Each button 48×48 | Icons 20; count min width 32 | Minus and plus separated by the read-only count (≥32 wide), preventing adjacent taps |
| Slider | 48-high touch band; thumb hit area ≥48 | Track 4, thumb 20 | Track inset 10 at both ends; value label is not interactive |
| Text field, search, dropdown | 48 high × 48+ wide | Border/fill radius 8 | 16 between fields; trailing clear button is 48×48 inside the row |
| Calendar day cell | Full cell ≥48 high | Cell width = content / 7; min 40 at 320px (documented exception) | 1px hairlines between cells; no other control within 8 of the grid; see open decision in `IMPLEMENTATION_CONSTRAINTS.md` section 7 |

Spacing that prevents accidental taps:

- Keep at least **8 logical px** between the hit areas of independent adjacent controls (buttons, icon actions, chips, dialog actions, snackbar action, inline text actions).
- Keep destructive actions away from ordinary actions: 16 minimum in a menu/dialog, 32 in forms.
- Do not place a small action directly beside a large tappable row region without a distinct boundary; controls at the trailing edge use a 48×48 target with the row tap region ending at the target edge.
- Chips and segmented controls may have 32/40 visual height, but their tap lanes are 48 high and gaps are ≥8; do not let hit regions overlap.
- Disabled controls are not focusable and have no hit response, but preserve layout space so adjacent targets do not shift.
- At 200% text scale and with bold-text accessibility settings, targets never shrink; rows, chips, segments, nav bar, dialog actions, and footers grow or wrap instead of clipping. Never use compact visual density or scale-down transforms to meet a target-size issue (the only scale-down exception remains the focus timer digits).
- Focus indication is a 2px `focusRing` outline with 2px offset; it never replaces the target size and must remain visible on inverse surfaces.

### 4.5 Responsive layout rules

Official breakpoints use window width in logical pixels and match the typography rules in section 3.7. Do not add breakpoints per device model.

| Window class | Width (logical px) | Practical devices | Page margin | Navigation | Content widths |
| --- | --- | --- | --- | --- | --- |
| Compact | < 600 | Small phone 320–359; standard phone 360–479; large phone 480–599 | 20 | Bottom navigation, full width | Single column; content width = available width minus margins |
| Medium | 600–1023 | Compact tablet, unfolded foldable, large phone landscape | 24 | Bottom navigation, max width 720 centered | Centered; reading 720, data 960, form 560, dialog 480, bottom sheet 640 |
| Expanded | ≥ 1024 | Tablet landscape, desktop/Admin-sized window | 32 | Bottom navigation, max width 720 centered | Centered; reading 720, data 960, form 560, dialog 480, bottom sheet 640 |

Practical device rules:

- **Small phone (320–359):** minimum supported layout. Base tokens only; never shrink type. Page margin 20; content width 280. Display titles may wrap to 2 lines; four-segment controls scroll or move to a menu; chip rows scroll; calendar cells use the 40-wide minimum exception; no horizontal overflow at 100% or 200% text.
- **Standard phone (360–479):** default compact layout; 20 margin; all rows/list patterns as specified.
- **Large phone (480–599):** still compact: 20 margin, single-column lists, 2-column metric grid (unless text scale ≥1.5). Use extra width for breathing room, not wider line lengths or extra columns.
- **Foldables (unfolded/inner screens):** use the current window width to choose the window class; do not assume a hinge or posture. Preserve tab/route state across fold/unfold. Keep single-column content on compact; at medium (≥600) center content with 24 margins and allow only the data-view columns listed below. Avoid placing a primary/destructive action across a hinge where the layout exposes one; keep content inside safe insets.
- **Tablets (medium/expanded):** center and cap content; never stretch rows or lines edge to edge. Bottom navigation stays (max 720 centered); no navigation rail in this pass. Dialogs max 480, sheets max 640 centered. Forms remain single column; on expanded, labels may sit left of fields with a 24 gap.
- **Landscape:** never lock orientation. When available height is short (< 480 logical px), compact vertical spacing may step down one token (20 → 16, 24 → 20, 48 → 32) to keep primary content above the fold; app bar 56 and bottom navigation remain; content scrolls. Dialogs/sheets use available height and scroll internally. The Focus ring is constrained by height as well as width (section 4.3). Bottom navigation stays visible.
- **Multi-column policy:** lists, ledgers, book rows, settings, forms, and reading content remain single column at every window class. Multi-column is limited to: the Stats metric grid (2 columns compact/medium, 4 columns expanded; falls back when text scale ≥1.5×), the Weekly review metric summary (2 columns compact, up to 4 on expanded), and the Money Manager income/expense summary row (2 columns; stacks at 200% text). Calendar month grid is always 7 columns within its capped content width.
- **Dialogs and sheets:** dialogs remain ≤480 with minimum side inset 20 compact / 24 medium+; bottom sheets are full width on compact and centered ≤640 on medium/expanded. Both clamp height to available space minus safe insets, scroll content, and lift above the keyboard inset.
- **Navigation adaptation:** five-item bottom navigation at all window classes; max width 720 centered on medium/expanded; no rail, no floating bar. Bar height grows with text scale; labels stay visible; destinations scroll only when labels cannot fit.
- **Content width tokens:** reading 720, data 960, form 560 (auth forms 400), dialog 480, bottom sheet 640, bottom nav 720. On compact, actual width is the available width minus page margins.
- Use `LayoutBuilder` or `MediaQuery.sizeOf` for layout decisions; never hardcode device widths.
- Use `Wrap` for metadata that can exceed the row width. Do not use a `Row` of unbounded text without `Expanded`/`Flexible`.
- Test every screen at 320×640 logical pixels and at 200% text scale.

### 4.6 Screen-specific layout specifications

These measurements extend the target screen patterns in `COMPONENTS.md`. They describe spacing and dimensions only; screen structure, behaviour, and content are unchanged from the design direction.

**1. Today dashboard**

- **Margins:** horizontal 20 compact / 24 medium / 32 expanded; content and rows capped at 720 and centered.
- **Header:** no app-bar title (56-high actions-only top bar). Content top padding 20/24; date `overline` → greeting `displayXL` gap 4; greeting → context line gap 8; context → status block (XP line, progress line) gap 16; each status line → 2px progress rule gap 8; 12 between status lines; header bottom 24 to first section.
- **Sections:** 32 before each section header (`Top 3`, `Habits`, `Tasks`), 12 after; no surfaces/cards; sections separated by spacing/hairlines only.
- **Rows:** Top 3 ledger rows min 56 high: number column 32 wide, gap 8, checkbox 48-target with 20 visual box, gap 4, title `bodyL`; divider 1px inset 112 (20 margin + 32 + 8 + 48 + 4); row grows with text. Habit rows reuse the 72-high habit row; task rows reuse the 64-high task row.
- **Bottom clearance:** bottom navigation clearance + 24; list never sits under the bar.
- **Responsive:** single column at all classes; no multi-column metrics; 200% text wraps titles and grows rows; no horizontal overflow at 320px.

**2. Tasks**

- **Margins:** 20/24/32; single column capped 720 centered; rows full-bleed to screen edge with text aligned to the margin.
- **Header:** standard page title `displayL`, content top 20/24, optional count/context line 8 below; header bottom 24.
- **Filter bar:** one horizontal filter bar below the header: chips 32 visual in a 48-high lane, gap 8, padding aligned to page margin; optional filter/sheet icon button 48×48; 24 from filter bar to first group label or list; no stacked fixed-height filter rows; scrolls horizontally on overflow; at 200% chips grow or open a filter sheet.
- **Sections/grouping:** due-date group labels `overline` in `inkSecondary`: 24 above, 8 below (the first label follows the filter bar); tasks grouped under plain labels with no cards.
- **Rows:** task rows min 64, horizontal padding = page margin, vertical 8, divider inset 72, trailing focus target 48, swipe action reveals `dangerTint`; metadata wraps at 8 gap.
- **Empty/loading/error:** full-page empty/error centered max width 360 with 48 vertical padding; skeleton rows min 64; create action in app bar (48×48 `+`) and empty-state action; no FAB.
- **Bottom clearance:** bottom navigation clearance + 24.
- **Responsive:** single column capped 720; header, filter bar, and rows share the same left edge; filter bar does not widen rows; 200% text wraps titles/metadata and grows rows.

**3. Habits**

- **Margins:** 20/24/32; single column capped 720 centered.
- **Header:** standard page title `displayL`, top 20/24, optional context line 8 below; header bottom 24.
- **Filter bar:** chips 32 visual in a 48-high lane, gap 8, aligned to page margin; horizontal scroll; 12 below to consistency block.
- **Consistency block:** flat text row (e.g., "2 of 3 today", `bodyS`/`labelM`) with trailing value, 4 top / 12 bottom; 8 gap to a 2px progress rule on `surfaceMuted`; 24 below to list; no panel/card.
- **Rows:** habit rows min 72, horizontal padding = page margin, vertical 12; title → metadata 4; category dot 6 with 8 gap; trailing stepper uses two 48×48 targets with a centered count min width 32 (`numericM`/`titleM`); divider 1px inset 20.
- **Empty/loading/error:** full-page empty max width 360, vertical padding 48; skeleton rows min 72 with vertical padding 12; create action in app bar + empty state; no FAB.
- **Bottom clearance:** bottom navigation clearance + 24.
- **Responsive:** single column capped 720; 200% text wraps title/metadata before compressing the stepper; stepper targets stay 48; row grows vertically.

**4. Focus**

- **Margins:** horizontal 20/24/32; single centered column max width 560; ring max 320.
- **Header/top bar:** 56-high top bar with close/back + overflow (48×48 targets), no title, respects top safe area; content top 16/20 below bar.
- **Timer block:** task context `bodyM` centered; 16 to ring. Ring diameter = `clamp(min(content width, available height × 0.48), 160, 320)`; stroke 4; inner padding 16; timer inside `FittedBox(scaleDown)`; status row 16 below ring.
- **Controls:** primary Pause/Resume min height 56, width 160–280, 24 horizontal padding; secondary End session min height 48, same max width; 12 between controls; 24 from status/timer block to controls; blocking summary 24 below controls with a 48-high link row; completion summary max width 360 with 24 gaps and a 48-high Done button.
- **Grouping:** one centered vertical stack; no cards; no bottom navigation (full-screen route). Scrolls when content or 200% text exceeds height.
- **Bottom clearance:** bottom safe inset + 24.
- **Responsive:** max width 560 centered on all classes; ring shrinks from height in short landscape; timer may step to 72/72 on expanded; no two-column layout.

**5. Calendar**

- **Margins:** 20/24/32; single column capped 720 centered at all classes.
- **Header:** app-bar 56 back/actions with page title `displayL` in content, top 20/24; title bottom 16 to month navigation row. Month navigation row min 48: previous/next 48×48 icon buttons, month/year `titleM` centered, "Today" text action min 48 high; 8 below to weekday labels (16 high, `overline`/`bodyS`), 8 below to grid.
- **Month grid:** 7 equal columns spanning the content column; 1px hairlines; cells min height 48, width = content/7 (min 40 at 320px, documented exception); padding 4; activity markers 2–6px; cell content grows vertically at 200% text.
- **Day agenda:** 24 below grid; selected-day section header `titleL` with 12 below; task rows min 64 and habit rows min 72 reuse row specs; inline empty state icon 20 with 8 gap and 16 vertical padding; dividers inset to text start.
- **Bottom clearance:** full-screen route (no bottom nav) → bottom safe inset + 32; scrollable; no FAB; if later placed inside the shell, add navigation clearance + 24.
- **Responsive:** single column at all window classes; grid cells widen to the 720 cap and never exceed 720; no multi-column split in this pass; 200% text grows cell height and rows.

**6. Statistics (Stats)**

- **Margins:** 20/24/32; data content capped 960 centered; observation/reading blocks capped 720 within it.
- **Header:** standard page title `displayL`, top 20/24, optional context line 8 below; header bottom 24; period segmented control visual height 40 (48-high tap lane), then 24 to metric grid; control scrolls or becomes a menu on narrow/200% text.
- **Metric grid:** 2 columns compact and medium, 4 columns expanded; falls back to 1 column (compact) / 2 columns (medium/expanded) when text scale ≥1.5×; cells separated by 1px hairlines, no cards; cell padding 12 vertical / 12 horizontal, min height 88, value → label gap 4, label → detail gap 4.
- **Sections:** 32 before section header, 12 after; bar/line chart plot height min 160, full content width, 1px baseline, labels `bodyS`/`overline`; heatmap cells 10–12px, gap 3, radius 2, horizontal scroll lane on compact with 8 bottom padding, legend row 24 high; observations `bodyM` with 12 between items; gamification as quiet metadata line + 2px rule (8 gap).
- **Bottom clearance:** bottom navigation clearance + 24.
- **Responsive:** 960 data cap centered; charts scale width; heatmap scrolls rather than shrinking cells below 10px; metric grid reduces columns at large text; no horizontal page overflow at 320px.

**7. Money Manager**

- **Margins:** 20/24/32; ledger single column capped 720 centered; add/edit forms capped 560.
- **Header:** app bar 56 with back + create action 48×48; page title `displayL` in content, top 20/24; header bottom 24.
- **Summary header:** flat block: "Balance" label `bodyS`, 4 gap, value `numericL` tabular, 16 gap, income/expense two-column row (column gap 16; label `bodyS`, value `numericM` tabular), 24 below to first section; no surface/card.
- **Sections:** 32 before section header (`Transactions`, `Budgets`, `Savings goals`), 12 after; sections flat.
- **Rows:** transaction row min 64, horizontal padding = page margin, vertical 8; description `bodyL`, date/category `bodyS` gap 4; amount right-aligned tabular with explicit sign and label/colour, never truncated; divider 1px inset page margin. Budget/savings row min 72, vertical 12; text block, 8 gap to 4px progress bar, trailing value `bodyS`/`numericM`.
- **Empty/loading/error:** full-page empty max width 360 vertical 48; skeleton rows 64; create action in app bar + empty state; no FAB.
- **Bottom clearance:** full-screen route → bottom safe inset + 32; scrollable; forms reachable above keyboard.
- **Responsive:** single column capped 720; income/expense summary stacks to one column at 200% text or 320px if needed; rows grow with text; amounts remain right-aligned and never wrap mid-number.

**8. Study Hub**

- **Margins:** 20/24/32; content capped 720 centered; search field capped 560 and aligned to content start.
- **Header:** app bar 56 with back/actions; page title `displayL` in content, top 20/24; header bottom 24; search field 48 directly beneath, 16 below to tabs/results; if tabs/segmented are present, visual height 40 with 48 tap lane and 16 gap to results.
- **Rows:** result and saved book rows min 72, horizontal padding = page margin, vertical 8; cover 40×56 with 1px border radius 4; cover → text gap 16; title `bodyL` max 2 lines, author/metadata `bodyS` gap 4; trailing save/remove action 48×48 (or text action 48 high); divider 1px inset 76 (20 margin + 40 cover + 16 gap).
- **Sections:** saved-library/search section header `titleL` with 32 before (first section after search 16) and 12 after; book detail page (if shown) content max 720, cover 96×140, 16 gap to details, 24 between detail sections.
- **Empty/loading/error:** full-page empty max width 360, vertical padding 48; inline search-empty message `bodyM` + 48-high clear action; loading 24px indicator or skeleton rows 72.
- **Bottom clearance:** full-screen route → bottom safe inset + 32; scrollable; no FAB.
- **Responsive:** single column all classes; search ≤560; covers stay fixed 40×56 while titles/metadata wrap and rows grow; 200% text does not overlap covers or actions.

**9. Accountability**

- **Margins:** 20/24/32; single column capped 720 centered.
- **Header:** app bar 56 with back + create action 48×48; page title `displayL` in content, top 20/24; header bottom 24.
- **Sections:** 32 before section header (`Groups`, `Challenges`), 12 after; flat rows with hairlines; no cards.
- **Rows:** group row min 72, horizontal padding = page margin, vertical 12; name `bodyL`, metadata/challenge status `bodyS` gap 4; member avatars 32 diameter with 8 gap, wrap/overflow rather than shrink; trailing chevron 20 in 48×48 target; divider 1px inset page margin. Challenge row min 72: title `bodyL`, metadata `bodyS` gap 4, 8 gap to 4px progress bar and text ("2 of 5") `bodyS`; optional trailing value `numericM`/`bodyS`; grow with text.
- **Empty/loading/error:** full-page empty max width 360, vertical padding 48; skeleton rows 72; create action in app bar + empty state; no FAB.
- **Bottom clearance:** full-screen route → bottom safe inset + 32; scrollable.
- **Responsive:** single column capped 720 at all classes; avatars remain 32 and top-align at 200% text; rows grow; no horizontal overflow.

**10. Profile and Settings**

*Profile (full-screen route):*

- **Margins:** 20/24/32; form column max 560 centered, single column.
- **Header:** app bar 56 with back + save action 48; detail title `titleM`/`titleL` in app bar (no duplicate body title); body top 16/20. Identity block: avatar 72 diameter with 1px border, 16 gap to edit text action (≥48 high), 24 below to first form section.
- **Sections:** Identity, Goals, Focus preferences; 32 before section header, 12 after; field gap 16; label/helper gaps 4; goals as plain rows/tags with 8 gap wrap; primary save full width on compact at bottom (or sticky footer per 4.2); destructive none; unsaved warning dialog.
- **Bottom clearance:** full-screen route → bottom safe inset + 32; if sticky save footer is used, content padding includes footer height + 16 and footer lifts above keyboard.
- **Responsive:** form max 560; single column; on expanded labels may sit left with 24 gap; stacks at 200% text.

*Settings (top-level tab with bottom navigation):*

- **Margins:** 20/24/32; content capped 720 centered.
- **Header:** standard page title `displayL`, content top 20/24; header bottom 24.
- **Groups:** group label `overline` in `inkSecondary`, 0 above for the first group after the page header, 24 above for subsequent groups, 8 below; 32 between groups; optional 1px top/bottom group rule.
- **Rows:** settings/link rows min 64, horizontal padding = page margin, vertical 12; optional leading icon 20 with 8 gap; title `bodyL`/`titleM`, subtitle `bodyS` max 2 lines with 4 gap; trailing chevron 20 / switch / value in a 48×48 target; divider 1px inset 48 with leading icon or page margin without; theme segmented control visual 40 in a 48 tap lane, full content width up to the content cap, grows/scrolls at 200% text; about row 40×40 mark if present.
- **Bottom clearance:** bottom navigation clearance + 24.
- **Responsive:** single column capped 720; rows grow with text; trailing controls keep 48 targets; no cards; 200% text wraps title/subtitle rather than clipping.

### 4.7 Radius and elevation tokens

| Token | Value | Use |
| --- | --- | --- |
| `radius0` | 0 | Full-bleed surfaces, section rules, tables, list rows |
| `radius4` | 4 | Checkboxes, small badges, heatmap cells, book covers |
| `radius8` | 8 | Buttons, inputs, chips, segmented controls, menus, snackbars, compact surfaces |
| `radius12` | 12 | Dialogs, distinct tool surfaces |
| `radius16` | 16 | Bottom-sheet top corners only |
| `radiusFull` | 999 | Avatars, status dots, circular progress, platform switch |

- Do not use 16px or 24px radii on ordinary cards, rows, or buttons.
- Do not nest rounded containers inside rounded containers.
- Full-bleed rows and list groups use 0 radius, not a rounded card.

Elevation and borders:

- **Default elevation is 0.** No shadows on cards, buttons, navigation, inputs, panels, or progress bars.
- Structure uses: (1) whitespace and section spacing; (2) a 1px `border` hairline; (3) a surface step (`canvas` → `surface` → `surfaceMuted`); (4) a 1.5–2px `ink` or `focusRing` outline for active/focused controls.
- **Overlays** (dialogs, sheets, menus) use a scrim and a 1px border. If the platform requires a shadow for a menu to float, use one soft shadow at very low opacity and no more than 2dp; never coloured glows.
- **Dark mode** relies on borders and surface steps; do not add shadows to separate dark surfaces.

### 4.8 Flutter implementation contract

Implementation is planned for the UI foundations and shell phases (`IMPLEMENTATION_CONSTRAINTS.md` section 4); no Dart files were created or changed in Module 1.4. The contract keeps layout tokens separate from colour and typography and avoids duplicating Flutter's built-in capabilities.

1. **Central spacing tokens — planned `lib/core/theme/lockin_spacing.dart`.** `abstract final class LockinSpacing` with static const doubles for the ten scale values (`space1` = 4 through `space16` = 64) and optical constants used by the design (`hairline` = 1, `focusRingWidth` = 2, `indicatorHeight` = 2). No `BuildContext`, no colour, no typography. Feature code uses `LockinSpacing.space4` etc. instead of literals.
2. **Component dimension constants — planned `lib/core/theme/lockin_dimensions.dart`.** `abstract final class LockinDimensions` holds only repeated component measurements from section 4.3: `touchTarget = 48`, `appBarHeight = 56`, `bottomNavigationMinHeight = 64`, `minButtonHeight = 48`, `fieldHeight = 48`, `chipVisualHeight = 32`, `segmentedHeight = 40`, `taskRowMinHeight = 64`, `habitRowMinHeight = 72`, `settingRowMinHeight = 64`, `iconInline = 16`, `iconControl = 20`, `iconNavigation = 24`, `iconEmptyState = 32`, `emptyStateMaxWidth = 360`, `bookCoverWidth = 40`, `bookCoverHeight = 56`, `avatarSmall = 32`, `avatarLarge = 72`, `timerRingMax = 320`, `timerRingMin = 160`, `timerPrimaryControlHeight = 56`, `chartPlotMinHeight = 160`, `heatmapCellMin = 10`, `heatmapCellMax = 12`, `heatmapGap = 3`, `calendarCellMinWidth = 40`, `calendarCellMinHeight = 48`, `snackbarMinHeight = 48`. Component widgets may keep dimensions private when the value is used in one place; shared constants are preferred over a single monolithic class.
3. **Responsive helpers — planned `lib/core/theme/lockin_layout.dart`.** A pure `LockinLayout` value/helper with `compactBreakpoint = 600`, `expandedBreakpoint = 1024`, an enum `LockinWindowClass { compact, medium, expanded }`, `windowClassForWidth(double)`, page margins (20/24/32), and max widths (reading 720, data 960, form 560, dialog 480, bottom sheet 640, bottom nav 720). Expose a small `LockinLayout.of(context)` using `MediaQuery.sizeOf(context).width` for page-level decisions; use `LayoutBuilder` for local geometry (rings, charts, grids, available height). Do not add a responsive package or duplicate Flutter's `MediaQuery`/`LayoutBuilder`.
4. **Reusable page scaffold — planned `LockinPage` in `lib/core/widgets/lockin_page.dart` (Phase 2).** Owns the app bar configuration, page margin, header spacing (overline/title/context/action), content max-width, scroll behavior, and bottom padding/clearance. It receives or derives navigation clearance from the shell; it does not create a second `Scaffold` bottom bar, duplicate SafeArea padding, or own business logic. It supports a standard header, detail/form mode, and optional sticky footer. Until it lands, feature screens must not invent competing page-margin helpers.
5. **Safe-area conventions.** Rely on `Scaffold`, `AppBar`, `SafeArea`, `MediaQuery.paddingOf(context)` for top/bottom/left/right insets, and `MediaQuery.viewInsetsOf(context)` for the keyboard. Edge-to-edge system bars are configured at the platform/theme level, not per screen. The shell owns bottom navigation and its bottom safe inset; `LockinPage` adds navigation clearance (rendered bar height + 24) to scroll content. Full-screen routes outside the shell use `SafeArea` and safe bottom + 32. Never hardcode 100px list padding or status-bar heights.
6. **Bottom-navigation clearance helper.** The shell exposes its rendered navigation height (minimum 64 + text-scale growth + bottom safe inset) or a `ValueListenable`/layout measurement; `LockinPage` consumes it and adds `LockinSpacing.space6`. If sharing the exact bar height is impractical in Phase 1, compute a conservative minimum from the same token/style/textScaler used by the bar; the value must grow with text scale and must be verified by widget tests. Do not scatter a magic number across tab screens.
7. **Component-specific dimension tokens.** Shared row/control widgets own their minimum heights, internal padding, icon sizes, and divider insets from section 4.3 (for example task row 64/72 divider inset, habit row stepper 48 targets, dialog padding 24). Feature code does not repeat these literals; unique geometry (Focus ring, chart plot, heatmap, calendar grid) uses a named constant in the owning widget with a short comment referencing the approved dimension.
8. **Separation and dependencies.** Layout tokens are plain static constants and pure helpers, not a `ThemeExtension`; they contain no colour, no text styles, and no platform channel code. Colour remains `LockinColors`/`ColorScheme` (section 2.7), typography remains `LockinTypography`/`TextTheme` (section 3.8). Keep `package:material_ui/material_ui.dart`, `flutter_riverpod`, and existing conventions; do not add dependencies, generated code, or a custom window-management package.
9. **Test contract for layout implementation.** Token tests assert the exact spacing/dimension values and breakpoint thresholds. Widget/golden tests cover: page margins and header spacing; all row types; buttons, fields, chips, segmented controls, dialogs, sheets, snackbars; 320, 360, 600, and 1024 widths; text scale 1.0 and 2.0; light and dark; keyboard inset with a sticky footer; last list row reachable above the bottom navigation; 48×48 semantics targets; no overflow/clipping. Add the checks to the Phase 1/2 verification work in `IMPLEMENTATION_CONSTRAINTS.md` section 5.

### 4.9 Spacing and layout consistency checklist

Use this checklist when implementing or reviewing any screen:

- [ ] Every page uses the 20/24/32 page margin; headers, filter bars, section titles, rows, and bottom actions align to one left edge.
- [ ] Section spacing is 24 after the page header, 32 before a section header, 12 after it, and 24/8 around group labels; no ad-hoc section gaps.
- [ ] Component heights meet section 4.3 minimums; text-bearing rows, buttons, chips, fields, and navigation use `minHeight`/intrinsic sizing rather than fixed heights.
- [ ] No repeated arbitrary padding values; every one-off value matches documented component geometry or the justified exception list in section 4.1.
- [ ] No clipped, overlapped, or truncated text at 320px width and 200% text scale in light and dark themes.
- [ ] Last list row, sticky action, and snackbar clear the bottom navigation, system navigation inset, and keyboard; nothing is hidden behind system UI.
- [ ] Safe areas are correct on edge-to-edge Android and notched iOS with no double padding and no nested bottom bars/scaffolds.
- [ ] Touch targets are at least 48×48 (except the documented calendar-cell width exception) and independent adjacent controls have at least 8px between hit areas.
- [ ] Keyboard-visible layouts scroll focused fields above the keyboard, lift sticky footers, and keep primary actions reachable.
- [ ] Small-phone (320px) layout is usable; medium/expanded layouts center and cap content; landscape scrolls without overflow; foldable width changes preserve state.
- [ ] Light and dark themes use identical spacing and dimensions; only colour tokens change.
- [ ] No cards, FABs, arbitrary radii, gradients, glows, or decorative shadows were introduced; rows remain flat with hairlines.

## 5. Iconography and imagery

- Use Material outlined icons at 16px (inline metadata glyphs such as a priority flag), 20px (controls, inline actions, leading row icons, chevrons), 24px (navigation, primary actions, app bar), and 32px (full-page empty/error states). Keep stroke weight consistent; do not mix filled and outlined icons in the same context.
- Selected navigation may use the filled variant only if the filled and outlined forms are visually paired.
- Icons inherit text colour by default. Functional colour is allowed only when the icon communicates state.
- No emoji, no decorative stickers, no illustrated mascots, no abstract 3D blobs.
- **Content imagery** is allowed where it is the content: book covers in Study Hub, profile photos in Profile, app icons in Focus app selection. UI chrome around images stays monochrome. Give images a 1px border so bright covers do not bleed into the surface.
- **Wordmark:** "Lockin" set in Newsreader Medium, sentence case, ink on paper (or paper on ink). No gradient, outline, or icon lockup required.
- **App icon / splash (later polish):** monochrome monogram or wordmark; no blue gradient. Audit existing platform assets before release.

## 6. Motion and haptics

### 6.1 Duration and easing tokens

| Token | Duration | Use |
| --- | --- | --- |
| `motionFast` | 120ms | Hover/press, checkbox fill, strikethrough |
| `motionBase` | 180ms | Row state change, tab switch, small fade |
| `motionSlow` | 240ms | Sheet/dialog enter, page transition |
| `motionHero` | 300ms | Focus timer entry, large content reveal |

Easing:

- Enter: `Curves.easeOutCubic`
- Exit: `Curves.easeInCubic`
- State change: `Curves.easeInOutCubic`
- No `easeOutBack`, no spring, no elastic, no bounce.

### 6.2 Allowed motion

- Fade and small vertical/ horizontal translation (4–12px).
- Checkbox fill and check mark draw.
- Title strikethrough and colour transition on completion.
- Progress bar/ring value changes.
- Skeleton opacity pulse (static under reduced motion).
- Content cross-fade when a filter changes.

### 6.3 Forbidden motion

- Confetti, particles, glow pulses, gradient shimmer.
- Scale pops above 1.02 (the current 1.12 completion pop is removed).
- Bounce or overshoot on achievement unlocks.
- Parallax, 3D tilt, animated backgrounds.
- Decorative looping animation.

### 6.4 Completion feedback

Completing a task or habit:

1. Haptic selection click (if haptics are enabled).
2. Checkbox fills in 120ms.
3. Title moves to `inkSecondary` with a strikethrough in 120ms.
4. Row does not jump, pop, or flash.

Completing a focus session may show a calm summary with a single entrance fade. No celebratory confetti.

### 6.5 Reduced motion and haptics

- Honour both `MediaQuery.disableAnimationsOf(context)` and the user's "Reduce motion" setting. When either is true, all durations become zero and no decorative motion plays.
- Haptics are opt-in through the existing "Meaningful haptics" setting. Never make haptics the only confirmation of an action.
- The "Reduce motion" switch must remain disabled when the OS-level animation setting is already on, with the current explanatory subtitle.

## 7. Accessibility

### 7.1 Contrast targets

- Body and readable text: 4.5:1 minimum against its active neutral surface.
- Large text (≥24px regular or ≥19px bold): 3:1 minimum.
- Interactive boundaries, focus indicators, icons, and meaningful chart marks: 3:1 minimum.
- Disabled controls are exempt from contrast minimums but must remain visibly disabled and distinguishable from selected and enabled controls.
- All functional tokens meet 4.5:1 on every active neutral surface (`canvas`, `surface`, `surfaceElevated`, `surfaceMuted`, `surfaceSelected`), on their matching tint, and with their `on*` foreground on a filled fill.

Final palette validation summary:

| Check | Light | Dark |
| --- | --- | --- |
| `ink` minimum over active neutral surfaces | 14.22:1 | 12.95:1 |
| `inkSecondary` minimum over active neutral surfaces | 5.69:1 | 6.33:1 |
| `inkTertiary` minimum over active neutral surfaces | 4.53:1 | 4.60:1 |
| `success` minimum / tint / on-fill | 4.57 / 5.10 / 5.78:1 | 8.00 / 8.72 / 10.62:1 |
| `warning` minimum / tint / on-fill | 4.69 / 5.19 / 5.93:1 | 7.71 / 8.34 / 10.23:1 |
| `danger` minimum / tint / on-fill | 5.17 / 5.58 / 6.54:1 | 6.42 / 7.57 / 8.52:1 |
| `info` minimum / tint / on-fill | 5.11 / 5.61 / 6.46:1 | 7.33 / 8.35 / 9.73:1 |
| `borderInteractive` minimum over active neutral surfaces | 3.15:1 | 3.05:1 |
| `focusRing` on `canvas` / `surfaceSelected` | 16.60 / 14.22:1 | 17.18 / 12.95:1 |
| `focusRingOnInverse` on `surfaceInverse` | 16.44:1 | 17.18:1 |
| `chartPrimary` on `canvas` / `chartSecondary` on `canvas` | 16.60 / 3.04:1 | 17.18 / 3.93:1 |

Detailed pair-by-pair tables are in sections 2.2.2, 2.3, and 2.4.1.

Token usage reminders:

- `ink` for primary text and actions.
- `inkSecondary` for metadata, supporting text, and unselected navigation (passes in both themes).
- `inkTertiary` for readable quiet text/captions on resting surfaces (passes in both themes). Do not place it on pressed/dragged state layers; use `inkSecondary` there.
- `inkDisabled` only for disabled controls; never for readable content or selected labels.
- `surfaceSelected` for persistent selection; `disabledSurface` for disabled filled controls. Never substitute one for the other.
- `borderInteractive` for control boundaries; `border` and `borderStrong` for separators only.

### 7.2 Touch, focus, and text scaling

- Every interactive element has a 48x48 touch target, even if the visual icon is 20–24px.
- Visible focus: 2px `focusRing` outline with 2px offset on neutral surfaces; 2px `focusRingOnInverse` on inverse surfaces. Do not remove focus indicators.
- Focus is not shown on disabled controls, and a selection indicator is not used as a disabled cue.
- Support text scaling up to 200% without clipping or overlap. Use `minHeight` rather than fixed heights for text rows.
- App bar actions remain 48x48 and do not contain a two-line title.
- Segmented controls with four segments must adapt on narrow screens (scroll or use a menu) rather than squeeze labels into unreadable widths.

### 7.3 Colour independence and colour-vision deficiencies

- Functional states always pair colour with an icon, shape, and text label:
  - Success: check icon (or check mark drawing) + "Completed", "Connected", or "Saved".
  - Warning: warning icon + "Due soon", "At risk", or the specific limit label.
  - Danger: error/delete icon + "Overdue", "Couldn't load", or "Delete" and an explanation.
  - Info: info icon or dot + "Focus active", "Syncing", or the informational label.
- Completed tasks use checkbox state, check mark, and strikethrough, not colour alone.
- Priority uses a flag icon and label ("Low priority", "Medium priority", "High priority"), not a coloured rail. Low uses neutral `inkSecondary`; medium uses `warning`; high uses `danger`.
- Overdue uses danger text, a warning icon, and the word "Overdue".
- Income and expense use an explicit `+` or `−` sign, amount alignment, and a label in addition to `chartPositive`/`chartNegative` or ledger colours.
- Selected and disabled states are distinguishable without hue:
  - Selected rows use `surfaceSelected` (or an ink fill), readable `ink`/`onPrimary` labels, and a 2px ink indicator, outline, or check icon. Selected semantics are announced.
  - Disabled controls use `disabledSurface` or `inputBackgroundDisabled`, `inkDisabled`, and `borderDisabled`; they have no indicator, no focus ring, no hover/press response, and disabled semantics.
  - The foreground contrast gap is large (selected `ink` 14.22:1 light / 12.95:1 dark versus disabled foreground 2.45:1 / 2.89:1), and the shape/indicator difference is explicit.
- Hover, press, and drag overlays are transient redundant cues; they never serve as the only selected state.
- Inputs: focus is a 2px border change plus focus semantics; errors use a danger border, error icon, inline helper text, and error semantics, not colour alone.
- Heatmap activity uses a neutral intensity scale with 3px gaps, a "Less → More" legend, a text summary, and per-cell date/count semantics and detail. It remains meaningful without hue perception.
- Category colour is decorative identification only; the category name is always present.
- Charts use monochrome ink steps, text summaries, legends, direct labels for thresholds, and per-item semantics. A chart never depends on distinguishing red from green or blue from grey.

Because structure, selection, and state are carried by neutral ink, hairlines, text, icons, and shape before hue, the system remains usable under protanopia, deuteranopia, tritanopia, and achromatopsia. Functional hues are never the sole carrier of meaning. Verify both themes in grayscale and with simulated colour-vision-deficiency filters during golden/widget test review, in addition to the contrast checks in this document.

### 7.4 Semantics and screen readers

- Checkboxes announce the task/habit title and state ("Complete Write report", "Completed").
- Progress indicators expose a label and value where meaningful.
- Charts expose a concise summary plus per-item labels on focus/tap.
- Custom navigation items expose button, selected, and label semantics. Prefer Material `NavigationBar` for built-in semantics if the visual treatment can be achieved.
- Custom chips, segmented controls, and list rows announce selected/disabled state explicitly; disabled items are not actionable and are skipped or announced as disabled appropriately.
- Error messages and snackbar confirmations are announced through live regions/semantics; form errors are associated with their field.
- Decorative icons are excluded from semantics.
- Screen-reader order follows: page title → primary action → content sections.

### 7.5 Dark mode accessibility

- Dark surfaces are neutral graphite, not blue-tinted and not pure black: `#0C0D0E` canvas, `#141618` surface, `#202427` elevated overlay reduce halation and OLED smearing.
- Text is `#F1F1ED`, not pure white; `inkSecondary` `#A6ABAF` and `inkTertiary` `#8B9195` pass 4.5:1 on every active dark neutral surface.
- Borders remain visible on low-quality displays: `border` `#292C2F` separates, while `borderInteractive` `#6D7377` meets 3:1 on every active dark neutral surface (minimum 3.05:1 on `surfaceSelected`, 3.25:1 on `surfaceElevated`). Do not rely on shadow.
- Dark functional variants are lightened for dark surfaces and pass 4.5:1 on every active neutral surface, their tints, and their filled controls: `success` `#6FD39A`, `warning` `#E6B45C`, `danger` `#FF8A80`, `info` `#8DBBF0`.
- `surfaceTint` is transparent, so elevation never shifts graphite toward a hue. Hierarchy comes from surface steps, 1px borders, and the scrim.
- Focus uses `focusRing` `#F1F1ED` with a 2px offset on neutral dark surfaces, and `focusRingOnInverse` `#0C0D0E` on inverse surfaces.

## 8. Content and voice

### 8.1 Voice

Lockin speaks like a calm, competent coach who respects the user's time:

- Serious, direct, and specific.
- Never childish, hype-driven, or judgmental.
- No exclamation marks. No "Let's crush it", "You got this", "Oops", or "Uh oh".
- No anthropomorphism ("Lockin thinks..."). The app states facts.
- Sentence case for labels, buttons, titles, and messages.
- Use numerals for 2 and above; use "1" for one.
- Dates: "Sun, Dec 20" in compact contexts; full date in headers. Times: 24-hour timer format "25:00".
- Percentages: whole numbers unless precision matters.

### 8.2 Labels and actions

- Buttons use verbs: "New task", "Start focus", "Save review", "Add habit", "Retry".
- Section titles are nouns: "Top 3", "Habits", "Tasks", "Observations".
- Settings groups are plain nouns: "Account", "Appearance", "Motion & feedback", "About".
- Remove decorative overlines that only restate the page name.

### 8.3 Copy replacements

| Current | Target |
| --- | --- |
| "Command center / Today" | Date overline + "Today" or greeting; no eyebrow |
| "Mission control" | Remove; page title "Tasks" |
| "Consistency system" | Remove; page title "Habits" |
| "Performance analytics" | Remove; page title "Stats" |
| "Personalize" | Remove; page title "Settings" |
| "Lockin cloud" | "Account" |
| "Interface" | "Appearance" |
| "Interaction" | "Motion & feedback" |
| "Additional tools" | "More tools" |
| "Deterministic insights" | "Observations" |
| "Performance report" | "Weekly review" |
| "A steady day starts with one clear next step." | "One clear next step." or remove |
| "Check your connection to local storage and try again." | "Try again. Your data is stored on this device." |
| "Could not load this section. Retry" | "Couldn't load this section." + "Retry" action |

### 8.4 Empty states and errors

- Empty state = what is true + what to do next. Example: "No tasks yet." / "Create a task to plan your day." / "New task".
- Error = what failed + what to do. Example: "Tasks couldn't load." / "Try again." / "Retry".
- Do not blame the user. Do not use technical storage language in the main message.
- Preserve existing factual details where they help (for example, "Only scheduled days count toward consistency").

### 8.5 Numbers and data

- Use tabular figures for aligned numbers.
- Label metrics with units ("12 days", "48 min", "3 of 7").
- Avoid false precision: round percentages and averages unless the detail is meaningful.
- In stats, state the period explicitly ("This week", "Last 30 days").
