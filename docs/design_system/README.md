# Lockin 2.0 Design Direction

Status: approved visual direction for Module 1.1; complete semantic colour systems through Module 1.2; typography through 1.3; spacing/layout through 1.4; UI foundation through 1.5; shared `LockinPage` scaffold implemented and recovery-verified in 1.6; shared components (`LockinPanel`, `LockinSectionHeading`, `LockinEyebrow`) migrated in 1.7; Today screen migrated in 1.8 with preference-aware haptics (11 focused widget tests passed, focused analyzer clean; broader suite 104 passed with one pre-existing migration failure; full analyzer at the 88-issue pre-existing baseline); Tasks list and create/edit form migrated in 1.9 with preference-aware haptics (14 focused widget tests passed, focused analyzer clean); Habits list and create/edit form migrated in 1.10 with preference-aware haptics (14 focused widget tests passed, focused analyzer clean); daily-experience consistency and polish applied in 1.11 across Today, Tasks, Habits, and shared components (47 focused widget tests passed across component/Today/Tasks/Habits, focused analyzer clean; full suite/analyzer not rerun); Statistics screen migrated in 1.12 with preference-aware haptics (10 focused widget tests passed, focused analyzer clean; full suite/analyzer not rerun; pre-existing stale `test/widget_test.dart` AppBar expectations observed failing); runtime recovery and build stability in 1.13 fixed guest/local Firebase startup, shell bottom-navigation height consumption, and migration upgrade defects (verified 24 December 2026: full `flutter test` 145/145, focused analyzers clean, full `flutter analyze` 69 pre-existing issues outside changed files, debug APK verified on a headless Pixel_4 Android 17 emulator); Settings screen migrated in 1.14 to Quiet Ledger grouped flat rows with preference-aware haptics, OS/persisted reduce-motion handling, and 10 focused widget tests (verified 24 December 2026: full `flutter test` 155/155, focused analyzer clean, full `flutter analyze` 69 pre-existing issues outside changed files, debug APK and Settings rows/routes/controls verified on a headless Pixel_4 Android 17 emulator after relaunch)
Last updated: 2026-12-24
Scope: identity, complete semantic colour tokens, finalized typography, finalized spacing/dimensions/layout tokens and screen layout specs, component rules, and implementation constraints.
Modules 1.5-1.12 changed theme, page scaffold, shared component, Today screen, Tasks and Habits lists/forms, and Statistics code plus tests/docs; Module 1.13 changed cloud-sync startup gating, shell navigation layout, database migration index/upgrade guards, and tests/docs; Module 1.14 changed only the Settings screen, new Settings-only row/group widgets, and Settings tests/docs. No other feature screen, business logic, route structure, dependency, or schema version changed.

## The idea

Lockin should feel like a well-made paper planner or a serious publication that happens to be software. It is a private workspace for deliberate work: calm, precise, adult, and confident enough to be quiet.

The working name for the direction is **The Quiet Ledger**: an editorial monochrome system built from ink, paper, hairlines, and strong typographic hierarchy. Colour is information, not atmosphere. Structure comes from alignment and spacing, not from stacked cards, gradients, or glow.

This is deliberately not a "productivity dashboard". There are no decorative hero panels, no floating glass surfaces, no blue-purple gradients, no confetti, and no oversized rounded containers around every row.

## Design thesis

1. **The content is the interface.** Titles, tasks, habits, dates, and numbers carry the screen. Chrome recedes.
2. **Monochrome first.** A neutral ink-and-paper palette carries almost every surface. Functional colour appears only when it communicates a state.
3. **Editorial hierarchy.** A serif display face marks the page; a sturdy grotesque carries operational UI. Scale, weight, and spacing do the work that colour used to do.
4. **Flat by default.** Hairlines, surface steps, and whitespace define structure. Shadows are reserved for transient overlays, and even then are minimal.
5. **One pattern, reused.** Lists look like lists everywhere. Forms look like forms everywhere. The user learns the system once.
6. **Density with air.** Rows are compact enough for real use, but sections breathe. The app should feel balanced, not crowded and not empty.

## Core principles

1. **Content before decoration.** Remove any element that does not help the user understand, decide, or act.
2. **Every element has a purpose.** A border separates. A colour signals. A label names. Nothing is ornamental.
3. **Important information is immediately discoverable.** Today's priorities, due work, streaks, and the primary action are visible without hunting.
4. **Secondary features remain accessible.** Focus, weekly review, calendar, profile, Study Hub, Money Manager, and accountability stay reachable, but do not compete with the daily loop.
5. **Reuse consistent patterns.** One row, one form field, one section header, one empty state.
6. **Accessibility and responsiveness are part of the design.** Contrast, text scaling, touch targets, reduced motion, and narrow layouts are acceptance criteria, not polish.
7. **Preserve every existing feature and its functionality.** This is a visual and interaction-language change, not a feature reduction.

## What changes

| Area | Current identity | Target identity |
| --- | --- | --- |
| Palette | Blue/cyan seed, icy blue and midnight navy surfaces | Warm paper / graphite neutrals with functional state colours |
| Primary action | Electric blue | Ink (near-black in light, near-white in dark) |
| Typography | System sans, negative tracking, no display face | Archivo for UI/body/data; Newsreader limited to page titles and reflective moments |
| Type scale | Ad hoc sizes with colour baked into body roles and a monospace timer | 15 fixed colour-free tokens with exact size/line/weight/tracking; Archivo tabular figures for numbers and timer |
| Surfaces | Gradient panels, 16px radii, blue glow shadows | Flat surfaces, 1px hairlines, 8px radii, no shadows |
| Cards | 46 `Card` widget usages; most content is card-wrapped | Cards nearly eliminated; lists, rows, and dividers |
| Navigation | Floating rounded bar with a blue-cyan gradient pill | Edge-to-edge flat bar with an ink selected state |
| Page headers | Uppercase cyan eyebrow plus title inside the app bar | Large serif page title in the content; app bar holds actions |
| Data visualisation | Gradient bars and a blue-tinted heatmap | Monochrome ink steps; functional colour only for thresholds |
| Motion | Scale pops, glow, bounce easing | Short fades and small translations; no bounce |
| Copy | "Command center", "Mission control", "Performance analytics" | Plain labels: Today, Tasks, Habits, Stats, Settings |

## What does not change

- The five-tab structure and route paths: Today, Tasks, Habits, Stats, Settings.
- The full-screen Focus and Weekly Review routes.
- Every existing feature, including reminders, focus blocking, categories, priorities, gamification, calendar, profile, Study Hub, Money Manager, accountability, and cloud sync.
- The Drift schema, repository contracts, Riverpod providers, and business rules.
- The offline-first behaviour and optional cloud sync.
- The System / Light / Dark theme setting.

## Decision log

| Decision | Choice | Reason |
| --- | --- | --- |
| Foundation | Monochrome ink/paper | Makes content primary and avoids the generic blue dashboard look |
| Brand accent | No decorative accent | Colour is reserved for meaning; the brand is carried by type and layout |
| Primary action | Ink fill | Maximum contrast without introducing a decorative hue |
| Display type | Newsreader, limited to page titles and reflective moments | Editorial character without turning operational UI into a magazine |
| UI type | Archivo | Sturdy, legible, distinctive; avoids the default Inter/dashboard look |
| Typography scale | 15 tokens: displayXL/L/M, titleL/M/S, bodyL/M/S, labelL/M, overline, numericL/M, timer | Exact sizes, line heights, weights, and tracking cover every hierarchy and control role without improvisation |
| Typography colour | Colour-free `TextTheme`/`LockinTypography`; colour applied at usage | Prevents body roles from defaulting to muted text and keeps light/dark tokens semantic |
| Numeric typography | Archivo with tabular figures; no monospace timer | Stable alignment in stats, timers, counters, and ledgers while keeping one UI family |
| Typography implementation contract | `LockinTypography` ThemeExtension + mapped Material `TextTheme`, locally bundled static fonts, 200% scaling, custom `overline`/numeric/timer tokens | Single source for future UI modules and offline-safe font delivery |
| Surface language | Flat with hairlines | Premium through precision, not effects |
| Radius | 4 / 8 / 12 only, with 0 for full-bleed rules | Reduces the "everything is a rounded card" effect |
| Elevation | 0 by default | Dark mode and light mode both rely on borders and surface steps |
| Navigation | Flat bottom bar, ink selected state | Clear, accessible, and consistent with the rest of the system |
| Create action | App-bar action; retire the floating action button | Removes a floating decoration and keeps creation discoverable |
| Gamification | Quiet metadata, not a panel | Preserves the feature without letting it dominate the daily loop |
| Category colour | 6px dot only | Preserves user choice without adding coloured chips to every row |
| Priority colour | Icon/text plus label, no coloured rail | Keeps meaning while removing decorative bars |
| Functional colour | Success, warning, danger, info | Covers real states without a decorative palette |
| Complete colour system | Paper/graphite surfaces, ink hierarchy, borders, state layers, inputs, navigation, charts, progress, and functional tokens | Every UI state has an explicit token instead of an improvised colour |
| Material 3 mapping | Explicit `ColorScheme` from semantic tokens with transparent `surfaceTint`; no `ColorScheme.fromSeed` | Prevents seed-generated blue-tinted or uncontrolled default Material colours |
| Selection and disabled states | `surfaceSelected`/ink selection cues versus `disabledSurface`/`inkDisabled`/`borderDisabled`, never colour alone | Keeps selected, enabled, and disabled states distinguishable in both themes and for colour-vision deficiencies |
| Accessibility validation | Final light/dark contrast audited across active neutral surfaces, tints, fills, interactive borders, and focus rings | Text reaches 4.5:1, controls 3:1, and functional states remain legible |
| Spacing scale | Base 4, rhythm 8, ten tokens `space1` (4) through `space16` (64); 1–2px reserved for hairlines/rings/indicators | Covers every recurring gap without ad-hoc 10/14/18/22 values while leaving component geometry explicitly documented |
| Page layout and content widths | Page margins 20/24/32 (compact/medium/expanded); reading 720, data 960, form 560, auth 400, dialog 480, sheet 640, bottom nav 720 centered | Keeps editorial line lengths and tablet layouts capped and centered without stretching phone rows edge to edge |
| Component dimensions | Min heights app bar 56, buttons/inputs 48, segmented 40 (48 lane), chip 32 (48 lane), task row 64, habit row 72, settings/link row 64; text-bearing elements use minimums and grow | Gives every shared pattern one measurement source while preventing clipping at 200% text scale |
| Touch-target standard | Minimum 48×48 for every interactive element; compact visuals sit in a 48-high tap lane; ≥8 between independent adjacent hit areas; 16/32 before destructive actions | Meets accessibility targets without shrinking controls on dense layouts |
| Responsive breakpoints | Compact <600, Medium 600–1023, Expanded ≥1024 logical px; bottom navigation stays (max 720 centered); multi-column limited to metric/summary grids and the 7-column calendar | Uses window width instead of device models; avoids tablet complexity and navigation-rail work ahead of schedule |
| Screen-specific layout specs | Today, Tasks, Habits, Focus, Calendar, Stats, Money Manager, Study Hub, Accountability, and Profile/Settings specified in `FOUNDATIONS.md` section 4.6 | Gives implementation modules exact margins, header/section spacing, row dimensions, grouping, bottom clearance, and responsive behaviour without redesigning screens |
| Flutter layout contract | Implemented `LockinSpacing`, `LockinDimensions`, `LockinLayout` (Module 1.5) and `LockinPage` (Module 1.6); layout tokens separate from colour/typography; safe insets via `MediaQuery`; no new dependencies | Centralizes values and page ownership while avoiding unnecessary abstractions or duplicating Flutter capabilities |
| Shared components | `LockinPanel` is a flat `surface` with 1px border, 8px radius, 20px padding, and an optional 1.5px ink emphasis border (compatibility `accent` flag); `LockinSectionHeading` is typographic (`titleL`, optional context `bodyS` after title, 32/12 spacing, 48px text action); `LockinEyebrow` uses neutral `overline` (Module 1.7) | Removes legacy gradient/glow/cyan bar before screen migration while preserving existing constructor signatures; legacy call sites still need cleanup during screen modules |
| Today screen implementation | Migrated to `LockinPage` with editorial header, quiet XP/progress metadata and 2px rules, flat numbered Top 3 rows, 72px habit rows, 64px task rows, inline skeleton/empty/error states, and preference-aware haptics through the shared `lockinHaptic` helper; Top 3 picker and habit stepper restyled (Module 1.8) | First feature-screen adoption of the Quiet Ledger; a local responsive heading wrapper preserves 320px/200% scaling without changing shared `LockinSectionHeading`; no routes, providers, data, or business rules changed |
| Tasks screen implementation | List and create/edit form migrated to `LockinPage` (reading/form widths, measured clearance), grouped flat 64px task rows, single horizontally scrolling 48px filter lane, app-bar sort and `+` create actions, local full-page skeleton/empty/error states, restyled due-date/priority/category/reminder controls, and preference-aware haptics (Module 1.9) | Second feature-screen adoption; retired the Tasks FAB and eyebrow, fixed metadata wrapping at 320px/200% text, and fixed new-form dirty tracking so focus/selection changes do not trigger a discard prompt; no routes, providers, schema, or business rules changed |
| Habits screen implementation | List and create/edit form migrated to `LockinPage` (reading/form widths, measured clearance), single horizontally scrolling 48px filter lane, consistency line with 2px rule, flat 72px habit rows with metadata/streak/stepper, local full-page skeleton/empty/error states, restyled schedule/start-date/priority/category/reminder controls, consistency and recent-history sections, and preference-aware haptics (Module 1.10) | Third feature-screen adoption; retired the Habits FAB and eyebrow, fixed metadata wrapping at 320px/200% text, and fixed new-form dirty tracking so focus/selection changes do not trigger a discard prompt; no routes, providers, schema, or business rules changed |
| Daily-experience consistency and polish | 1.11 files: `lockin_components.dart` adds shared `LockinEmptyState` (full-page empty/error), `LockinFormSectionLabel`, and `lockinChoiceChip` (selected/unselected tokens) and aligns `LockinSectionHeading` horizontal padding to the content edge; Today/Tasks/Habits reuse these shared pieces; Today retries and the Top 3 picker retry now emit the same single selection haptic as Tasks/Habits; Today checkboxes expose complete/open semantics, habit streaks reuse `HabitStreakBadge`, group headers expose header semantics, and the Top 3 picker uses relative `dateLabel` copy (Module 1.11) | Consolidated verified duplication without changing layout specs or feature behavior; fixed accessibility/haptic/date inconsistencies; no routes, providers, schema, business rules, or other feature screens changed |
| Statistics screen implementation | 1.12 files: `lib/features/stats/presentation/stats_screen.dart` migrated to `LockinPage` (data width, measured navigation clearance), editorial `Stats` title, horizontally scrolling 48px-tap-lane period control and date range, 2/4-column hairline metric grid with 1/2-column fallback at >=1.5x text scale, quiet gamification metadata + 2px rule, flat monochrome bar charts for Focus/task/habit trends with text summaries/tooltips/semantics/empty copy, 5-level neutral 12-month heatmap with summary/legend/tap snackbar/semantics/scroll lane, 720-capped observations, flat 72px Smart Calendar/Weekly review rows, local skeleton and shared `LockinEmptyState` error/retry, and preference-aware haptics for period/retry/heatmap/navigation; `test/features/stats/presentation/stats_screen_test.dart` adds 10 focused tests (Module 1.12) | Fourth feature-screen adoption; removed Performance analytics/Deterministic insights decoration, cards, gradients, FAB, and passive chart animations; uses the injected `clockProvider` for Focus comparison/trend; preserved all calculations, copy, providers, routes, data, and business rules; no routes/providers/schema/dependency changes |
| Runtime recovery and stability | 1.13 files: `cloud_sync_service.dart` guards cloud sync on `firebaseStatusProvider.isConnected` and auth with lazy Firestore/Analytics resolution; `app_shell.dart` uses `Center(heightFactor: 1)` so bottom navigation does not consume body height; `app_database.dart` makes focus/money indexes idempotent and restricts currency-column migration to `from >= 11 && from < 12`; `widget_test.dart` asserts migrated `LockinPage` headers, navigation/body geometry, and real Firebase-unavailable startup; `daily_top_three_migration_test.dart` simulates a genuine v1 schema (Module 1.13) | Fixes the guest/local startup red screen and latent migration crash, restores tab content height, and gives the shell/migration regressions real coverage; no feature, route, provider architecture, schema version, dependency, or business-rule change |
| Settings screen implementation | 1.14 files: `lib/features/settings/presentation/settings_screen.dart` uses `LockinPage` reading width/measured navigation clearance with plain `Settings` title, plain group labels (`Account`, `Appearance`, `Motion & feedback`, `About`), and flat hairline groups; new Settings-only `lib/features/settings/presentation/widgets/settings_row.dart` provides `SettingsGroupLabel`/`SettingsDivider`/`SettingsGroup`/`SettingsRow`/`SettingsToggleRow` (min 64px rows, 20px leading icons, 48px trailing targets/chevron/switch, responsive trailing action stacking, merged toggle semantics, disabled row state); theme segmented control in a horizontal 48px lane; preference-aware single haptics using existing `interactionPreferencesProvider`; OS `disableAnimations` + persisted reduce-motion handling; all existing theme/haptics/reduce-motion keys, theme-save error snackbar, sync/Firebase status, guest/auth account rows, link/auth routes, and app name/version preserved; `test/features/settings/presentation/settings_screen_test.dart` adds 10 focused tests and `test/widget_test.dart` checks the `LockinPage` Settings header (Module 1.14) | Fifth feature-screen adoption; removes legacy card/decorative-copy settings treatment while preserving all settings, routes, providers, repositories, schema, and offline guest behaviour; no dependencies or other screens changed |
| Weekly Review screen implementation | 1.15 files: `lib/features/weekly_review/presentation/weekly_review_screen.dart` uses `LockinPage` reading width and `fullScreen` bottom clearance with editorial `Weekly review` Newsreader title, week navigation, flat hairline summary grid, Newsreader reflection prompts with persistent save/unsaved state, numbered next-week priorities with 48px targets, local skeletons and `LockinEmptyState` error/retry states, and preference-aware haptics; `test/features/weekly_review/presentation/weekly_review_screen_test.dart` adds 8 focused tests (163/163 full `flutter test`, 59 pre-existing `flutter analyze` issues outside changed files) (Module 1.15) | Sixth feature-screen adoption (completes Phase 3); removes legacy eyebrow/panels/cards while preserving all weekly review stats, reflections, priorities, week navigation, routes, providers, and offline guest behaviour; no dependencies or other screens changed |
| Focus screen implementation | 1.16 files: `lib/features/focus/presentation/focus_screen.dart` and Focus-only widgets (`focus_timer_display.dart`, `focus_controls.dart`, `focus_session_summary.dart`, `focus_blocking_summary.dart`) migrated to `LockinPage` form width and `fullScreen` bottom clearance with monochrome 4px `CustomPaint` ring inside `RepaintBoundary`, `LockinTypography.timer` tabular numerals in `FittedBox`, discrete reduced-motion updates, non-ticking screen-reader semantics, flat 56px/48px controls, calm completion summary, flat hairline blocking summary, `LockinEmptyState` history states, and preference-aware haptics; `test/features/focus/presentation/focus_screen_test.dart` adds 5 focused tests (168/168 full `flutter test`, 57 pre-existing `flutter analyze` issues outside changed files) (Module 1.16) | Seventh feature-screen adoption (Phase 4 start); removes sweep gradient, glow, monospace timer, `LockinEyebrow`, `LockinPanel`, and bounce/scale motion while preserving all focus session logic, providers, blocking status claims, and routes |
| Focus apps implementation | 1.17 file: `lib/features/focus/presentation/focus_apps_screen.dart` migrated to `LockinPage` reading width and `fullScreen` bottom clearance with flat hairline-grouped rows, `SliverList.separated` lazy app list, `LockinEmptyState` loading/error/unsupported/empty states, merged toggle semantics, and preference-aware haptics; `dart format` 0 changed and focused `flutter analyze` clean; no tests, build, or device/app-blocking verification run (Module 1.17) | Eighth feature-screen adoption (Phase 4); removes `LockinEyebrow`, `LockinPanel`, and card tiles while preserving all app-selection, permission, AccessibilityService, and route behaviour; app-blocking remains unverified on a physical device |

## Documents

- [FOUNDATIONS.md](FOUNDATIONS.md): complete semantic colour system (tokens, contrast validation, Material 3 mapping, accessibility), finalized typography system (families, weights, exact scale, numeric/control typography, scaling, responsive rules, Flutter `TextTheme` mapping and custom tokens), finalized spacing/dimensions/layout system (spacing scale, page margins, component dimensions, touch targets, responsive rules, per-screen layout specs, Flutter layout contract, consistency checklist), radius/elevation, motion, iconography, and voice.
- [COMPONENTS.md](COMPONENTS.md): page scaffolds, navigation, rows, buttons, forms, data display, overlays, states, and screen patterns with dimensions aligned to `FOUNDATIONS.md` section 4.
- [IMPLEMENTATION_CONSTRAINTS.md](IMPLEMENTATION_CONSTRAINTS.md): audit of the current codebase, constraints, migration order, and verification.
- [../LOCKIN_2_0_PROJECT_CONTEXT.md](../LOCKIN_2_0_PROJECT_CONTEXT.md): verified project context, architecture, backend/security/monetization status, known debt, and handoff for Lockin 2.0.

## How to use this specification

1. Read this document first. It defines intent.
2. Use `FOUNDATIONS.md` for token values and rules.
3. Use `COMPONENTS.md` when building or reviewing a screen.
4. Use `IMPLEMENTATION_CONSTRAINTS.md` before changing shared theme or widget code.
5. If a screen needs something the system does not cover, add the pattern to `COMPONENTS.md` and its measurements to `FOUNDATIONS.md` section 4 first, then implement it. Do not invent a one-off colour, spacing value, dimension, radius, or shadow.

## Definition of done for future UI modules

A UI module is not finished until:

- `flutter analyze` and `flutter test` pass, or any pre-existing baseline failures are clearly reported and not caused by the module.
- The screen works in light and dark mode.
- The screen works at 320px width and at 200% text scale without clipping.
- All interactive targets are at least 48x48, with at least 8px between independent adjacent hit areas.
- The screen uses the spacing tokens, page margins, section spacing, and bottom-navigation clearance in `FOUNDATIONS.md` section 4; no arbitrary repeated padding or fixed-height text containers.
- No raw hex colour, arbitrary spacing/dimension, arbitrary radius, or box shadow is added to feature code.
- Text uses only the approved Archivo/Newsreader tokens; no colour, font family, or size is improvised at the feature level.
- Colour is never the only cue for a state.
- The screen uses the shared page, row, form, and empty-state patterns.
- The feature's existing behaviour is unchanged.
