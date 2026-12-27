# Implementation constraints and migration notes

This document records what the current codebase does, what conflicts with the Lockin 2.0 direction, and what must change in later modules. It is an audit, not an implementation plan for Module 1.1. No application code was modified for this module.

## 0. Module 1.5-1.25 implementation status

**Confirmed/implemented in the mobile app:**

- `lib/core/theme/lockin_colors.dart` provides the exact light/dark neutral, functional, navigation, chart, heatmap, and progress tokens with `copyWith` and `lerp`.
- `lib/core/theme/lockin_typography.dart` provides all 15 approved typography tokens, tabular numeric/timer styles, expanded timer sizing, Material `TextTheme` mapping, and `copyWith`/`lerp`.
- `lib/core/theme/lockin_spacing.dart`, `lockin_dimensions.dart`, and `lockin_layout.dart` implement the approved spacing, component dimensions, breakpoints, page margins, and content caps.
- `lib/core/theme/app_theme.dart` now constructs explicit light/dark `ColorScheme` values and registers both ThemeExtensions without `ColorScheme.fromSeed` or a blue surface tint.
- `lib/features/shell/presentation/app_shell.dart` now uses Material `NavigationBar` with the flat Quiet Ledger navigation treatment.
- Official Archivo and Newsreader variable TTF assets were bundled with their OFL licences; static weight files could not be verified in the available download source, so this Module 1.5 implementation records that font-asset deviation rather than silently substituting a different family.
- `test/core/theme/lockin_foundations_test.dart` covers token values, copy/lerp behavior, typography metrics, spacing/dimension constants, breakpoint boundaries, content caps, contrast, and Material theme integration.

**Remaining implementation:** none — all feature screens are migrated to The Quiet Ledger through Module 1.24, and Module 1.25 applied the app-wide bug-fix master pass. Phase 4 (Focus, Focus apps, auth, Profile, Calendar) and Phase 5 (More Tools, Study Hub, Money Manager, Accountability) are complete. Modules 1.17-1.24 ran only `dart format` and focused `flutter analyze` (no full suite, build, or emulator run in those modules); the Module 1.241 no-change verification checkpoint recorded full `flutter analyze` at 43 pre-existing issues, full `flutter test` 168/168 passed, and a successful debug APK build. Module 1.25 recorded full `flutter analyze` 42 issues, full `flutter test` 197/197 passed, a successful debug APK build, and emulator spot checks (see its status below). Live Firebase auth, physical-device Focus/Focus apps app-blocking, and schema 11→12 migration on a real database copy remain unverified. No feature behavior, route, database, or navigation destination structure was changed.

**Module 1.6 implementation status (recovery-verified 22 December 2026):**

- `lib/core/widgets/lockin_page.dart` implements `LockinPage` and `LockinPageHeader` plus fluid, reading, data, form, and auth content-width modes. `LockinPage` renders one `Scaffold`/`AppBar`, an optional editorial header, scrollable or fixed content, optional footer, and optional `sections` widgets appended after `body` in the same content column. The trailing header action aligns with the title row rather than the overline.
- Navigation-tab clearance uses `LockinNavigationMetricsScope` and `LockinNavigationHeightReporter` in `AppShell`; the reporter measures the rendered bottom-navigation height (including its bottom safe inset) instead of scattering hardcoded clearance values. Pages outside the scope fall back to the 64 minimum plus the bottom inset.
- Full-screen clearance consumes the bottom system inset once through `SafeArea` and adds only `space8` (32) to scroll content; it no longer adds the inset to content padding a second time. Sticky footers use the page margin and `space3` vertical padding. `Scaffold.resizeToAvoidBottomInset` and scroll keyboard-dismiss behavior remain enabled. `AppShell` keeps the body above its `bottomNavigationBar`, so tab pages do not add a second bottom bar.
- No feature screen was migrated. `test/core/widgets/lockin_page_test.dart` verifies header wrapping and trailing alignment, margins, width caps, sections, scrolling, fixed content, footer/safe-area/keyboard behavior, text scaling, themes, navigation measurement, and derived navigation clearance.
- Focused verification: `flutter test test/core/widgets/lockin_page_test.dart` passed 10/10; `flutter analyze lib/core/widgets/lockin_page.dart lib/features/shell/presentation/app_shell.dart test/core/widgets/lockin_page_test.dart` reported no issues. Broader `flutter analyze` still reports 88 pre-existing issues; `flutter test` reports 87 passed, 1 failed (the pre-existing `daily_top_three_migration_test.dart` duplicate index).

**Module 1.8 implementation status (verified 22 December 2026):**

- Today is migrated to the Quiet Ledger in `lib/features/today/presentation/today_screen.dart` using `LockinPage` and themed tokens: editorial header, quiet XP/progress metadata with 2px rules, flat numbered Top 3 rows, 72px habit rows, 64px task rows, and inline skeleton/empty/error states. `TopThreePickerSheet` and `HabitCompletionButton` are restyled to Quiet Ledger tokens, with the habit stepper's completion bounce removed. Today uses the shared `lockinHaptic` helper (extended with selection/light/medium kinds) for completion, Top 3, habit stepper, refresh, and navigation actions while respecting the persisted haptic preference and avoiding duplicate triggers. `test/features/today/presentation/today_screen_test.dart` adds 11 focused widget tests (including single-haptic and disabled-preference coverage); `test/widget_test.dart` now asserts the migrated `TodayScreen`. No route, provider, database, business-logic, dependency, or other feature-screen change was made.

**Module 1.9 implementation status (verified 22 December 2026):**

- Tasks list and create/edit form are migrated to the Quiet Ledger in `tasks_screen.dart`, `task_form_screen.dart`, `widgets/task_tile.dart`, and `widgets/task_section_header.dart` using `LockinPage` (reading/form widths, measured clearance), flat grouped 64px task rows, a single horizontally scrolling 48px filter lane, app-bar sort and `+` create actions, local full-page skeleton/empty/error states, and restyled due-date, priority, category, and reminder controls. The Tasks FAB and decorative eyebrow are retired; all creation/editing, completion/uncompletion, deletion with confirmation, archive, categorization, priority, due date, filtering, sorting, focus launch, reminder-permission, discard, and offline persistence behaviour is preserved.
- Meaningful haptics use the existing shared `lockinHaptic` helper and persisted `interactionPreferencesProvider` preference for completion/uncompletion, open/focus, swipe, delete confirmation, task save/create, filter/sort/category/priority/due/reminder selection, archive, completion toggle, and discard actions, with no duplicate triggers and none on passive render/scroll. Form dirty tracking now compares controller text to the loaded baseline, fixing spurious discard prompts from focus/selection changes. `test/features/tasks/presentation/tasks_screen_test.dart` adds 14 focused widget tests covering themes/rows, filters/sorting, empty/error/loading states, completion/delete, navigation, form create/validate, form edit/actions, form loading/error, 320px/200% and width caps, and single-haptic/disabled-preference behavior.
- No database schema/migration, provider architecture, route, dependency, business-rule, shell, or other feature-screen change was made. Shared `EmptyState` and `LockinSectionHeading` remain unchanged (Tasks uses local Quiet Ledger layouts/states).

**Module 1.10 implementation status (verified 22 December 2026):**

- Habits list, habit row widgets, and create/edit form are migrated to the Quiet Ledger in `habits_screen.dart`, `habit_form_screen.dart`, `widgets/habit_tile.dart`, `widgets/habit_streak_badge.dart`, and `widgets/habit_schedule_label.dart` using `LockinPage` (reading/form widths, measured clearance), flat 72px habit rows, a single horizontally scrolling 48px filter lane, a consistency line with a 2px rule, an app-bar `+` create action, local full-page skeleton/empty/error/unavailable states, and restyled start-date, schedule, weekday, priority, category, reminder, consistency, and recent-history controls. The Habits FAB and decorative eyebrow are retired; all create/edit, daily completion/uncompletion, step progress, streaks, schedule/frequency/target, categories, reminders/permissions, filtering, archive, delete, discard, and offline persistence behaviour is preserved. The existing `HabitCompletionButton` was already migrated in Module 1.8 and was reused unchanged.
- Meaningful haptics reuse the existing shared `lockinHaptic` helper and persisted `interactionPreferencesProvider` preference for completion/uncompletion, habit stepper steps (stronger at target), open/navigation, create/save, filters, selection controls, reminder actions, archive/delete/discard actions, and back, with no duplicate triggers and none on passive render/scroll. Form loading now waits for the detail load before enabling dirty tracking, and dirty tracking compares controller text to the loaded baseline, so focus or selection changes do not trigger spurious discard prompts.
- `test/features/habits/presentation/habits_screen_test.dart` adds 14 focused widget tests covering light/dark list rows, filters/summary/streak semantics, completion/step/navigation haptics, loading skeleton, error/retry, empty/create, form create/validation/controls/haptics, edit/reminder/archive/delete flows, form loading skeleton, load errors/retry, unavailable state, permission denial, 320px/200% and width caps, and disabled-preference suppression.
- No database schema/migration, provider architecture, route, dependency, business-rule, shell, or other feature-screen change was made. Shared `EmptyState`, `LockinSectionHeading`, and `CategoryPicker` remain unchanged (Habits uses local Quiet Ledger layouts/states and the existing picker callback).

**Module 1.11 implementation status (verified 23 December 2026):**

- Daily-experience consistency audit and polish across Today, Tasks, Habits, their forms/picker, and the shared Quiet Ledger components; no route, provider, database/schema, business-rule, dependency, or other feature-screen change was made.
- `lib/core/widgets/lockin_components.dart`: `LockinSectionHeading` horizontal padding now starts at the content edge (`fromLTRB(0, 32, 0, 12)`) instead of the old 20px left / 12px right inset. Added shared `LockinEmptyState` (full-page Quiet Ledger empty/error state), `LockinFormSectionLabel` (header-semantics `titleL` form label), and `lockinChoiceChip` (single-select chip with selected/unselected tokens and 48px tap target).
- Tasks and Habits lists/forms now reuse `LockinEmptyState`, `LockinFormSectionLabel` (forms), and `lockinChoiceChip` instead of duplicated local `_FullPageState`, `_FormUnavailable`, `_FormSectionLabel`, and chip-styling code; chip keys remain directly on the `ChoiceChip`.
- Today: habit streak now reuses `HabitStreakBadge` (semantics preserved), task checkbox semantics use `Complete <title>` / `Mark <title> open`, group labels expose header semantics, all inline retries emit the shared selection haptic once, and the stacked section heading action aligns with content. `TopThreePickerSheet` uses shared relative `dateLabel` copy with a `No due date` fallback and selection haptic on retry.
- Focused verification: `flutter test test/core/widgets/lockin_components_test.dart test/features/today/presentation/today_screen_test.dart test/features/tasks/presentation/tasks_screen_test.dart test/features/habits/presentation/habits_screen_test.dart` passed **47/47** (components 8, Today 11, Tasks 14, Habits 14); focused `flutter analyze` on the changed source/test files reported no issues. Full `flutter test`/`flutter analyze` were not rerun in Module 1.11 (Module 1.8 baseline remains 104 passed, 1 pre-existing migration failure, 88 pre-existing analyzer issues). No device/emulator or visual verification was performed; haptic coverage uses a mocked platform channel only.

**Module 1.12 implementation status (verified 23 December 2026):**

- `lib/features/stats/presentation/stats_screen.dart` is migrated to the Quiet Ledger using `LockinPage` (data width, measured navigation clearance) and the approved Statistics spec in `FOUNDATIONS.md` section 4.6.6: editorial `Stats` page title; horizontally scrolling 48px-tap-lane period control and preserved en-dash date range; 2/4-column hairline metric grid with 1/2-column fallback at >=1.5x text scale and 320px; quiet gamification metadata plus a 2px ink-on-surfaceMuted rule; flat monochrome bar charts for Focus, task, and habit trends with text summaries, per-bar tooltips/semantics, and `No activity in this period.` empty copy; 5-level neutral 12-month heatmap with active-day summary, legend, per-cell semantics, tap snackbar, and horizontal scroll lane; 720-capped observations with functional icon colours; flat 72px Smart Calendar and Weekly review link rows; local `LockinSkeleton` loading state and shared `LockinEmptyState` error/retry state. The old "Performance analytics", "Deterministic insights", card, gradient, FAB, and passive chart animation treatments are retired; all existing calculations, providers, repositories, navigation destinations, copy (including observation strings), offline behaviour, and routes are preserved. Focus trend/bucket recency now reads the injected `clockProvider` rather than calling `DateTime.now()` inside the widget.
- Preference-aware haptics use the shared `lockinHaptic` helper and persisted `interactionPreferencesProvider` only for user interactions (period change, retry, heatmap tap, and navigation tap), with no passive-render haptics.
- `test/features/stats/presentation/stats_screen_test.dart` adds 10 focused widget tests covering light/dark themes and focus trend/observations, period switches and date ranges, loading skeleton, error/retry haptics, zero/empty states, heatmap/period/disabled haptics, navigation haptics and destinations, 320px/200% text, and responsive metric-grid/width caps.
- No route, provider, repository, database/schema, calculation, business-rule, dependency, other feature-screen, or shell change was made.

**Module 1.14 implementation status (verified 24 December 2026):**

- `lib/features/settings/presentation/settings_screen.dart` is migrated to the Quiet Ledger using `LockinPage` (reading width, measured navigation clearance) with the plain editorial `Settings` title and no decorative overline/eyebrow. Settings uses plain group labels (`Account`, `Appearance`, `Motion & feedback`, `About`) and flat hairline-bounded groups rather than cards, gradients, glowing panels, or decorative copy.
- New Settings-only widgets in `lib/features/settings/presentation/widgets/settings_row.dart` provide `SettingsGroupLabel` (header semantics, overline style), `SettingsDivider` (1px `border`, optional 48px leading-icon inset), `SettingsGroup` (top/bottom hairlines), `SettingsRow` (min 64px, optional 20px leading icon, title/subtitle, trailing chevron or control with 48px targets, optional whole-row tap semantics), and `SettingsToggleRow` (merged semantics, disabled state, 48px switch target, single row tap callback). Guest/authenticated account actions stack below row text below 360px content width or above 1.4 text scale.
- Preserved content and behaviour: local/cloud sync status and Firebase foundation status rows; guest `Local mode`, `Log in`, and `Sign up` rows; authenticated account name/email, `Authenticated account`, and `Log out`; `Profile & personalization`, `More Tools`, and `Accountability groups` links; `Theme` System/Light/Dark segmented control in a horizontally scrolling 48px lane (no-op selections skipped, theme save failure snackbar `Could not save the theme preference.` preserved); `Meaningful haptics` and `Reduce motion` switches; `Lockin` name and version. All routes (`/login`, `/sign-up`, `/profile`, `/more-tools`, `/accountability`), providers, repositories, SharedPreferences keys, and offline guest startup behaviour are unchanged.
- Meaningful haptics use the shared `lockinHaptic` helper and persisted `interactionPreferencesProvider` for theme selection, enabling haptics, reduce-motion changes, auth/guest buttons, and link navigation, with one trigger per interaction and suppression when the haptics preference is disabled. `Reduce motion` reflects the persisted preference and OS `disableAnimations`; when OS reduce motion is active the row shows on and is disabled, while a persisted-only preference remains editable.
- `test/features/settings/presentation/settings_screen_test.dart` adds 10 focused widget tests covering row/group/control rendering and semantics in light/dark themes, theme/haptics/reduce-motion persistence through existing providers and keys, theme-save failure, guest/authenticated account states and destinations, OS `disableAnimations` behaviour, mocked platform-channel haptics and disabled-preference suppression, 320px/200% text/reading-width cap, and full-app Firebase-unavailable guest startup. `test/widget_test.dart` now asserts the migrated `LockinPage` Settings header instead of the old `AppBar`.
- Verification actually run (24 December 2026): focused Settings test passed **10/10**; focused Settings + `widget_test.dart` passed **11/11**; full `flutter test` passed **155/155**; focused `flutter analyze` on the Settings screen, `settings_row.dart`, Settings test, and `widget_test.dart` reported no issues; `dart format` reported 0 changed; full `flutter analyze` reports the same **69 pre-existing issues** (1 error in `admin/test/widget_test.dart` `MyApp`, 5 warnings, 63 info) with none in changed files. `flutter build apk --debug` succeeded; a headless `Pixel_4` Android 17 emulator verified Settings rendering, every link/auth row destination, theme/haptics/reduce-motion persistence, and OS reduce-motion disabled state. The first fresh-boot emulator launch after install showed an Android ANR dialog under heavy emulator startup/background load after the app had rendered Today; after force-stop/relaunch on the idle emulator, Settings opened and all checks above passed with no `FATAL EXCEPTION`, `ProviderException`, `core/no-app`, or Flutter exceptions in logcat.

Remaining Module 1.14 limitations: no physical-device or golden/screenshot verification; haptics are verified via mocked platform channel only; the fresh-boot debug-launch ANR observation above is not root-caused and should be revisited with release/JIT-free startup checks; schema 11→12 still needs a real schema-11 copy test; full `flutter analyze` still reports the 69 pre-existing issues; remaining feature screens stay legacy.

**Module 1.16 implementation status (verified 25 December 2026):**

- **Focus (1.16):** `lib/features/focus/presentation/focus_screen.dart` and Focus-only widgets migrated to `LockinPage` form width and `fullScreen` bottom clearance with a monochrome 4px `CustomPaint` ring inside `RepaintBoundary`, `LockinTypography.timer` tabular numerals in `FittedBox`, discrete reduced-motion updates, non-ticking screen-reader semantics, flat 56px/48px controls, calm completion summary, flat hairline blocking summary, `LockinEmptyState` history states, and preference-aware haptics. Added 5 focused Focus tests; full `flutter test` 168/168 passed; `dart format` 0 changed; focused analyzer clean; full `flutter analyze` 57 pre-existing issues outside changed files. No routes, providers, repositories, schema, dependencies, or business rules changed; Focus app-blocking remains unverified on a physical device.

**Module 1.17 implementation status (verified 25 December 2026):**

- **Phase 4 progress:** Focus (Module 1.16), Focus apps (Module 1.17), auth (Module 1.18), Profile (Module 1.19), and Calendar (Module 1.20) are migrated to the Quiet Ledger; Phase 4 is complete. Focus and Focus apps app-blocking remains unverified on a physical device and live Firebase auth remains unverified; Modules 1.17-1.20 had no tests, build, or emulator run.
- **Focus apps (1.17):** `lib/features/focus/presentation/focus_apps_screen.dart` uses `LockinPage` reading width and `fullScreen` bottom clearance with flat hairline-grouped rows, a lazy `SliverList.separated` app list, shared `LockinEmptyState` loading/error/unsupported/empty states, merged toggle semantics, and preference-aware haptics. No other feature screen, route, provider, repository, schema, dependency, or business rule changed.
- **Focus apps (1.17) verification:** only `dart format` (0 changed) and focused `flutter analyze` (clean) were run. No tests, APK build, emulator run, or physical-device app-blocking verification was run for Module 1.17; Focus apps app-blocking remains unverified on a physical device, as does Focus app-blocking.

**Module 1.18 implementation status (verified 25 December 2026):**

- **Auth screens (1.18):** `login_screen.dart`, `signup_screen.dart`, `forgot_password_screen.dart`, `email_verification_screen.dart`, and auth-only `auth_shared.dart` migrated to `LockinPage` auth width and `fullScreen` bottom clearance with a plain-canvas editorial wordmark/title/subtitle, visible field labels, inline field/form errors with error icons and semantics, 48px controls, loading indicators, keyboard-safe scrolling, and preference-aware single haptics. Preserved auth providers/controllers, validation rules/messages, Firebase and guest/local flows, routes/redirects, autofill hints, keyboard actions, obscure/show-hide behaviour, and button/link states. No routes, providers, database, dependencies, or other feature screens changed.
- **Auth (1.18) verification:** only `dart format --output=none --set-exit-if-changed` (0 changed) and focused `flutter analyze` (clean) were run on the five changed auth files. No tests, APK build, emulator run, physical-device verification, or live Firebase auth verification was run for Module 1.18; live Firebase auth remains unverified.

**Module 1.19 implementation status (verified 26 December 2026):**

- **Profile (1.19):** `lib/features/profile/presentation/profile_screen.dart` uses `LockinPage` form width (max 560) and `fullScreen` bottom clearance with app-bar `Profile` detail title and no duplicate body title, body top 16/20, flat 72px monochrome avatar (`radiusFull`/circle, 1px `border`, approved image content or text-initial fallback), 16 gap to `Choose photo`/`Remove` text actions with 48px targets, and 24 below to the first form section. Sections use `titleL` `LockinFormSectionLabel` headers preserving existing copy (`Personal details`, `Personal goals`, `Focus preferences`) with 32 before/12 after for later sections and 16 between fields; visible field labels and inline validation errors include an error icon and semantics; Focus duration dropdown (15/25/45/60) and daily task goal Slider (1-10, 9 divisions) preserve existing values; full-width primary `Save profile` shows disabled/loading `Saving...` state. Gamification metadata uses flat hairline rows, 2px progress rules, outlined achievement/challenge icons, and preserved level/XP/achievement/challenge copy; load states use local skeletons and shared `LockinEmptyState` with preserved `Could not load profile.`/`Could not load preferences.` copy. Preference-aware single haptics cover image selection/removal, Focus duration changes, daily-goal changes (once at drag end), and save success. Preserved controllers initialization, provider calls, validation rules/messages, image picking/removal behaviour, offline/Firebase-unavailable and guest/authenticated states, routes, stored values/SharedPreferences keys, and snackbar copy `Profile and preferences saved.`. No Profile UI widget tests or selectors existed; no other feature screen, shared component, Settings widget, provider, domain model, repository, route, schema, dependency, or business rule changed.
- **Profile (1.19) verification:** only `dart format --output=none --set-exit-if-changed` (0 changed) and focused `flutter analyze` (clean) were run on the changed Profile Dart file. No tests, APK build, emulator run, or physical-device verification was run for Module 1.19.

**Module 1.20 implementation status (verified 26 December 2026):**

- **Calendar (1.20):** `lib/features/calendar/presentation/calendar_screen.dart` uses `LockinPage` reading width (max 720) and `fullScreen` bottom clearance with an editorial `Calendar` title, app-bar `Add task` action replacing the FAB, 48px `Previous`/`Next` navigation plus `Today`, the preserved Month/Week/Day segmented control in a horizontal 48px lane, a 180ms fade disabled by reduced motion, 7 equal day cells with full-cell targets and 1px hairlines, flat hairline week rows and 64/72px agenda rows, local skeleton and shared `LockinEmptyState` error/retry states, and preference-aware haptics. All date/scheduling logic, counts, providers, repositories, routes, schema, preferences, and copy are preserved.
- **Calendar (1.20) verification:** only `dart format --output=none --set-exit-if-changed` (0 changed) and focused `flutter analyze` (clean) were run; no Calendar UI tests existed and no full suite, full analyzer, APK build, emulator, or device verification was run.

**Module 1.21 implementation status (verified 26 December 2026):**

- **More Tools (1.21):** `lib/features/more_tools/presentation/more_tools_screen.dart` uses `LockinPage` reading width and `fullScreen` bottom clearance with a `More Tools` title and preserved intro copy as supporting text (eyebrow, intro panel, and cards removed). Study Hub (`/study-hub`) and Money Manager (`/money-manager`) remain in order as flat settings-style link rows with 48px targets, 1px hairlines, merged button semantics, 320px/200% wrapping, and preference-aware single light haptics. Copy, destinations, routes, providers, and order are preserved.
- **More Tools (1.21) verification:** only `dart format --output=none --set-exit-if-changed` (0 changed) and focused `flutter analyze` (clean) were run; no UI tests existed and no full suite, full analyzer, APK build, emulator, or device verification was run.

**Module 1.22 implementation status (verified 26 December 2026):**

- **Study Hub (1.22):** migrated to `LockinPage` reading width and `fullScreen` bottom clearance with scrollable `Study Hub` header, `Discover` / `My Library` segmented lane, horizontally scrolling search area, lazy `SliverList.separated` book rows with 1px cover borders and 48px targets, flat reading-goal section, shared `LockinEmptyState` states, local 72px skeletons, and preference-aware haptics; Study Hub presentation widgets split into `presentation/widgets/` (`study_hub_book_widgets.dart`, `study_hub_search_book_row.dart`, `study_hub_saved_book_row.dart`, `study_hub_book_details_sheet.dart`) and three pre-existing `use_build_context_synchronously` lints fixed behavior-neutrally. Copy, actions, providers, repositories, services, and routes are preserved. Swiping between tabs is no longer available after the migration.
- **Study Hub (1.22) verification:** only `dart format --output=none --set-exit-if-changed` (0 changed) and focused `flutter analyze` on the five changed Dart files (clean) were run; the existing Study Hub test is service-only so no selectors changed, and no UI tests, full suite, full analyzer, APK build, emulator, or device verification was run.

**Module 1.23 implementation status (verified 26 December 2026):**

- **Money Manager (1.23):** migrated to `LockinPage` reading width and `fullScreen` bottom clearance with editorial `Money Manager` title, app-bar currency menu and 48x48 add action replacing the extended FAB, empty-state `Add transaction` action, flat balance/income/expense/This month summary, flat `Budgets` / `Savings goals` / `Transactions` sections, 64px ledger rows with signed tabular amounts, 72px progress rows with 4px rules, lazy sliver lists, local skeleton, and shared `LockinEmptyState`; presentation split into `presentation/widgets/` (5 files) and seven pre-existing lints fixed behavior-neutrally. All calculations, parsing/formatting/validation, CRUD/filter/currency behavior, existing direct deletes (no confirmations added), routes, providers, repositories, schema, preferences, and dependencies are preserved.
- **Money Manager (1.23) verification:** `dart format --output=none --set-exit-if-changed` (0 changed), focused `flutter analyze` clean, and existing calculation unit tests 2/2 passed; no Money Manager UI tests existed and no full suite, full analyzer, APK build, emulator, or device verification was run.

**Module 1.24 implementation status (verified 26 December 2026):**

- **Accountability (1.24, Phase 5 complete):** migrated to `LockinPage` reading width and `fullScreen` bottom clearance with editorial `Accountability` header and preserved local-only notice, flat personal contribution row, app-bar 48x48 `New group` action replacing the extended FAB, flat `Groups` / `Challenges` sections with lazy hairline-separated rows, 72px group rows with 32px initial avatars and 48x48 chevron target, expandable flat member rows with merged semantics, 72px challenge rows with 4px progress rules, local 72px skeletons, and shared `LockinEmptyState` states; group/member/challenge rows and group dialogs split into `presentation/widgets/accountability_rows.dart`, and the pre-existing `prefer_const_constructors` lint removed. All Drift calls, providers, models, dialog wording, validation/catch behavior, direct remove-member and delete flows (no confirmations added), and local-only behavior are preserved; the feature is local-only (no Firebase/Firestore, invite/join, or cloud groups existed).
- **Accountability (1.24) verification:** `dart format --output=none --set-exit-if-changed` (0 changed) and focused `flutter analyze` on the two changed Dart files (clean); no Accountability UI tests existed and no full suite, full analyzer, APK build, live Firebase, emulator, or device verification was run in 1.24.

**Module 1.241 verification checkpoint (26 December 2026):** verification-only checkpoint for Modules 1.23-1.24, no files changed. Full `flutter analyze`: **43 issues** (1 error `admin/test/widget_test.dart` `MyApp`, 5 warnings, 37 info), with none in `lib/features/money_manager` or `lib/features/accountability`; the eight prior lints in those two screens are resolved. Full `flutter test --timeout 120s`: **168 passed, 0 failed** (`+168: All tests passed!`). `flutter build apk --debug`: succeeded (`build/app/outputs/flutter-apk/app-debug.apk`). Emulator, physical-device, live Firebase, and schema 11→12 real-copy verification were not run.

**Module 1.25 bug-fix master status (verified 27 December 2026):**

- **Part 1 (screenshot-review fixes):** `focus_duration_selector.dart` and `category_picker.dart` use shared `lockinChoiceChip` (optional `enabled`/`avatar`, unchanged visual output); `chipTheme` uses state-aware label colors (selected `onPrimary`, unselected `ink`, disabled `inkSecondary`, no checkmark space). Added `lib/core/utils/pluralize.dart` and fixed singular/plural display strings in `stats_screen.dart`, `profile_screen.dart`, `calendar_screen.dart`, and `weekly_review_screen.dart` (no calculation changes). `LockinSectionHeading` baseline-aligns title and 48px action. Settings shows the Firebase foundation row only in `kDebugMode`. Profile decorative eyebrows (`Actual progress`, `Gamification`, `Unlocked history`) were removed. Stats heatmap empty cells use existing `dataViz[0]` token (`#DEDED8` light / `#292C2F` dark, same as `border`), improving contrast while keeping the 4-step intensity scale, legend, semantics, and grid; `FOUNDATIONS.md` records the updated token/contrast (light 1.25:1, dark 1.39:1).
- **Part 2 (overscroll):** added `lib/core/theme/lockin_scroll_behavior.dart` (`LockinScrollBehavior extends MaterialScrollBehavior`) returning the child unchanged from `buildOverscrollIndicator` and `ClampingScrollPhysics` on every platform while preserving touch/mouse/stylus/trackpad drag devices. Wired as root `MaterialApp.router(scrollBehavior: const LockinScrollBehavior())` in `lib/app.dart`; no per-screen physics. `test/core/theme/lockin_scroll_behavior_test.dart` checks every platform, no stretch/glow, clamped edge drags, content-fitting non-scrollability, and pull-to-refresh.
- **Part 3 (task reminders):** diagnosed on a headless `Pixel_4` Android 17 emulator. Reminder permission denial/permanent denial now shows an inline warning under the reminder with `Open settings` (`task-reminder-open-settings`) and a toggle matching actual permission state; the form refreshes permission on init/resume and auto-enables/re-suggests a future reminder after returning from settings. Added inline future-time validation via `lib/features/reminders/domain/reminder_time.dart` (`validateTaskReminderTime`, message `Choose a reminder time in the future.`), shared with save-time validation. Reminder scheduling failures keep the form open and surface inline (`Task saved, but the reminder failed: ...` / `Task saved, but its reminder could not be scheduled. Try saving again.`) instead of a snackbar + pop, retaining `_savedTaskId` for retry. `local_notification_service.dart` validates the timezone identifier and falls back to a fixed-offset timezone with a warning rather than silently using UTC. Theme fixes cover `datePickerTheme` (including selected-today contrast), `timePickerTheme`, dialog/button/menu/dropdown/slider/tooltip/chip/segmented control colors. Added focused tests: `reminder_time_test.dart`, `local_notification_service_test.dart`, and two Tasks widget tests (inline scheduling failure and inline past-time validation).
- **Part 3 open decision / evidence (exact alarms):** during diagnosis, task `ReminderTest` scheduled id `1687840800` for 2026-12-26 16:48 PKT (`Asia/Karachi`); logcat showed `Scheduled id=1687840800 at 2026-12-26T16:48:00.000+0500 (Asia/Karachi)`; `dumpsys alarm` showed `RTC_WAKEUP origWhen=2026-12-26 16:48:00 window=+2m50s115ms`, and the notification enqueued at **16:50:50.584 PKT — 2m50.6s late** at the end of the `inexactAllowWhileIdle` window. Inexact alarm timing is too coarse for minute-precision reminders; adding `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` permissions, `AndroidScheduleMode.exactAllowWhileIdle`, or manifest changes requires explicit owner approval and was **not** done. Options: accept/document the delay, approve exact-alarm permissions with fallback, or adjust UI expectation copy. Post-fix emulator verification confirmed a saved reminder is persisted and scheduled with `Asia/Karachi` (e.g. `Scheduled id=1687840800 at 2026-12-27T06:30:00.000+0500`), and background notification arrival was verified: posted at 06:31:38.6 PKT (`when=1798335098624`, title `Task reminder`, text `You planned to complete: ReminderTest.`), 1m38.6s late inside the inexact window; the permission denial/Open settings/recovery flow and light/dark date/time picker legibility were also checked.
- **Part 4 (control contrast audit):** `test/core/theme/theme_control_contrast_test.dart` audits light/dark resolved colors for `ChoiceChip`, `FilterChip`, `lockinChoiceChip`, `SegmentedButton` (selected/unselected/disabled), `DropdownButton`/`DropdownMenu`/rendered menu items, DatePicker/TimePicker (including selected-today and rendered day/hour/minute labels), `AlertDialog` title/body/buttons, `SnackBar` content/action, `PopupMenuButton` item, `Switch`, `Slider`, and `Tooltip`; all pass after the theme-level fixes above. No remaining contrast failures in the audited set.
- **Module 1.25 verification actually run:** `dart format --output=none --set-exit-if-changed` on changed Dart files: **0 changed**; full `flutter analyze`: **42 issues** (down from 43 baseline; 1 pre-existing error in `admin/test/widget_test.dart` `MyApp`, 4 warnings, 37 info; no new issues in changed files/tests; one pre-existing analyzer issue fixed); full `flutter test --timeout 120s`: **197 passed, 0 failed** (`+197: All tests passed!`; baseline 168); `flutter build apk --debug`: succeeded. Emulator spot checks: Stats singular copy (`1 day`, `Best in 12 months: 1 day`, `1 task` semantics/legend), Profile eyebrow removal, Settings Firebase row present in debug build, reminder permission denial inline warning/`Open settings`/resume recovery, date/time picker legibility in dark and light (including selected-today date picker with ink fill and `onPrimary` text), post-fix reminder persistence/scheduling and background notification arrival (scheduled 06:30:00, posted 06:31:38.6 PKT, 1m38.6s late inside the inexact window); clean logcat (no fatal/Flutter exceptions in final checks). No physical-device, live Firebase, release-signing, or golden verification run.
- **Known/deferred issue (recorded, not fixed):** live Firebase login does not work. This is a known/deferred issue because Firebase is being replaced; Module 1.25 did not investigate or change live auth. Offline guest/local mode remains available.

## 1. Audit method

The audit covered:

- `lib/core/theme/`, `lib/core/constants/`, and `lib/core/widgets/`.
- The shell, router, and all presentation screens under `lib/features/`.
- The current theme, typography, shared components, and feature-level visual overrides.
- Static searches for `Card(`, `LockinPanel`, `LockinSectionHeading`, `LockinEyebrow`, `LinearGradient`, `BoxShadow`, `colorScheme.primary`, `colorScheme.secondary`, and raw colour values.

Audit metrics at the time of writing:

| Metric | Count |
| --- | --- |
| References to `LockinPanel` (32 calls), `LockinSectionHeading` (27 calls), or `LockinEyebrow` (24 calls) | 83 |
| `Card` widget usages | 46 |
| `LinearGradient` usages | 5 |
| `BoxShadow` usages | 3 |
| `colorScheme.secondary` / `scheme.secondary` references | 40 |
| `colorScheme.primary` / `scheme.primary` references | 31 |
| `colorScheme.surfaceContainer*` references | 20 |
| Floating action buttons | 5 |

These numbers are evidence of the current card-and-accent language, not a target. The target is near-zero decorative cards, gradients, and shadows.

## 2. Constraint summary

| ID | Constraint | Severity | Primary area |
| --- | --- | --- | --- |
| C1 | Theme is seed-generated from electric blue; unoverridden roles stay blue-tinted | P0 | `app_theme.dart` |
| C2 | Old blue/cyan palette and decorative highlight tokens are embedded in shared widgets | P0 | `app_colors.dart`, `lockin_components.dart` |
| C3 | Shared panels and headings encode gradients, glows, and uppercase eyebrows | P0 | `lockin_components.dart` |
| C4 | Card-first layout: 46 card widgets and a global 16px card theme | P1 | `app_theme.dart`, screens |
| C5 | Custom bottom navigation bypasses `NavigationBar` and uses a gradient pill | P0 | `app_shell.dart` |
| C6 | Two-line eyebrow + title app bars clip at large text and repeat page names | P0 | multiple screens |
| C7 | Typography is system-only; body roles bake in muted colour; timer uses monospace | P1 | `app_text_styles.dart`, focus |
| C8 | Hardcoded spacing, heights, and magic numbers throughout screens | P2 | presentation |
| C9 | Feature-level gradients and glows override any theme change | P0 | focus, stats, today, shell |
| C10 | No semantic success/warning/info tokens or `ThemeExtension` | P1 | theme |
| C11 | Empty, error, and retry patterns are inconsistent | P2 | shared + screens |
| C12 | Fixed-height filter bars and four-segment controls are fragile at large text | P1 | tasks, habits, stats |
| C13 | Five floating action buttons and missing bottom padding under lists | P1 | tasks, habits, calendar, money, accountability |
| C14 | Decorative/grandiose copy conflicts with the new voice | P2 | multiple screens |
| C15 | Feature breadth means a single component swap cannot produce coherence | P1 | all features |
| C16 | No visual regression or token tests | P3 | `test/` |
| C17 | Platform launcher/splash assets may still carry the old identity | P3 | Android/iOS assets |
| C18 | All UI imports use `package:material_ui/material_ui.dart` | P3 | engineering convention |
| C19 | Nested scaffolds and safe-area/bottom-padding behaviour need review | P2 | shell + tabs |
| C20 | Dark mode currently uses navy surfaces; border-only hierarchy must be tested | P2 | theme |
| C21 | Category and priority colour are over-applied as chips/rails | P2 | task/habit rows |
| C22 | `LockinPanel.accent` is a public API used across screens | P2 | shared widgets |
| C23 | Completion/achievement motion uses bounce and scale pops | P2 | `lockin_motion.dart` |
| C24 | `ColorScheme.secondary` is overloaded to mean accent, success, progress, and emphasis | P1 | theme + screens |
| C25 | `LockinEyebrow` is used as decoration on almost every screen | P2 | shared + screens |

## 3. Detailed constraints

### C1 — Theme is seed-generated from electric blue

Where:

- `lib/core/theme/app_theme.dart:14-35` — light scheme built with `ColorScheme.fromSeed(seedColor: AppColors.primarySeed)`.
- `lib/core/theme/app_theme.dart:47-68` — dark scheme built the same way.
- `lib/core/theme/app_theme.dart:28` and `:61` — `surfaceTint` set to the blue primary.

Problem:

- `fromSeed` generates a full tonal palette. Only some roles are overridden, so roles such as `inversePrimary`, `surfaceDim`, `surfaceBright`, and internal tonal values can retain a blue hue.
- `surfaceTint` on elevated surfaces can shift neutral surfaces toward blue, which conflicts with a monochrome foundation.
- The result is not a true neutral system; it is a blue system with some overrides.

Required action:

- Replace seed generation with an explicit `ColorScheme` (or a neutral seed plus a complete override set).
- Set `surfaceTint` to transparent.
- Add a `ThemeExtension<LockinColors>` for success, warning, info, tints, borders, and data-visualisation levels.
- Add token tests that assert the key roles are neutral.

### C2 — Old blue/cyan palette and decorative highlight tokens

Where:

- `lib/core/theme/app_colors.dart:8-58` — `primarySeed`, icy light surfaces, midnight navy dark surfaces, `cyan`, `blueGlow`, `darkSurfaceHighlight`, `lightSurfaceHighlight`.
- `lib/features/focus/presentation/widgets/focus_timer_display.dart:62` — uses `AppColors.cyan`.
- `lib/core/widgets/lockin_components.dart:32-33` — uses the highlight tokens.
- `lib/features/tasks/presentation/widgets/task_tile.dart:58-68` — uses priority colours.

Problem:

- The palette is the old identity. Replacing `ThemeData` alone will not remove direct `AppColors` references.
- `cyan` and `blueGlow` are decorative, not functional.

Required action:

- Replace the neutral palette with the paper/graphite tokens in `FOUNDATIONS.md`.
- Keep `categoryPalette` as user data, but restrict its use to dots.
- Keep priority colours as functional state, but use the new muted values and always pair with icon + label.
- Remove `cyan`, `blueGlow`, and the highlight tokens after all references are migrated.

### C3 — Shared panels and headings encode the old identity

Where:

- `lib/core/widgets/lockin_components.dart:34-56` — `LockinPanel` uses a linear gradient, 16px radius, optional coloured border and shadow.
- `lib/core/widgets/lockin_components.dart:95-108` — `LockinSectionHeading` uses a 3px cyan bar with a glow shadow.
- `lib/core/widgets/lockin_components.dart:144-151` — `LockinEyebrow` uses cyan uppercase text.

Problem:

- These components are used 83 times across the app (32 panels, 27 section headings, 24 eyebrows). They are the main carrier of the old visual language.
- A global restyle is high-leverage but will change every screen at once, including screens whose layout assumes a panel.
- `LockinPanel(accent: true)` is used for emphasis in Today, auth, More Tools, and other screens. If `accent` is removed, call sites break.

Required action:

- Redesign `LockinPanel` as a flat `surface` with a 1px border, 8px radius, and no gradient/shadow. Keep a single `emphasis` flag that adds a 1.5px ink border, not a glow.
- Redesign `LockinSectionHeading` as a typographic header with an optional action and hairline. Remove the cyan bar and glow.
- Redesign `LockinEyebrow` as a neutral `overline`; remove it from screens where it only repeats the page name.
- Audit all call sites rather than performing a blind replacement. Some panels should become plain sections, not restyled panels.

### C4 — Card-first layout

Where:

- `lib/core/theme/app_theme.dart:140-151` — global `CardThemeData`: `surfaceContainer`, 16px radius, border, zero margin.
- 46 `Card` widget usages across Today, Tasks, Habits, Stats, Settings, Calendar, Accountability, Study Hub, Money Manager, Profile, Weekly Review, and More Tools.
- Examples: `settings_screen.dart:47-298` (9 cards), `money_manager_screen.dart` (9 cards), `study_hub_screen.dart` (4 cards), `accountability_screen.dart` (4 cards).

Problem:

- Cards wrap almost every row and metric, producing the repetitive dashboard look the direction rejects.
- Changing `CardTheme` globally will flatten every card but will not remove the nested spacing and grouping assumptions.
- Cards also create elevation/tint interactions in Material 3.

Required action:

- Change `CardTheme` to a flat treatment: `surface`, 0–8px radius, 1px border, no elevation.
- Migrate list screens to rows with dividers; reserve `Card` for a genuine tool surface.
- Remove card margins from rows; use page margins and dividers.
- Check nested `InkWell`/`ListTile` clipping after changing the radius.

### C5 — Custom bottom navigation bypasses the theme

Where:

- `lib/features/shell/presentation/app_shell.dart:37-55` — floating container with 12px side margins, 16px radius, border, and shadow.
- `lib/features/shell/presentation/app_shell.dart:108-123` — selected item uses a `primary → secondary` gradient.
- `lib/features/shell/presentation/app_shell.dart:143-149` — label font size hardcoded to 10px.
- `lib/core/theme/app_theme.dart:109-139` — `navigationBarTheme` exists but is unused because the shell builds a custom `Row`.

Problem:

- The navigation is one of the most visible expressions of the old identity.
- The theme cannot style it; changes must be made in the shell.
- 10px labels and a fixed 68px height are fragile at large text.
- The floating rounded bar with a shadow contradicts the flat system.
- `test/widget_test.dart:41-43` expects a `NavigationBar`, but the shell builds a custom `Row`; this mismatch is one reason the navigation widget test currently fails.

Required action:

- Adopt Material `NavigationBar` if the flat treatment can be achieved through its theme; otherwise keep the custom bar but remove the floating margin, radius, shadow, and gradient.
- Update `test/widget_test.dart` to match the chosen navigation component and ensure the test overrides `firebaseStatusProvider` (see the baseline note in section 5).
- Use a 64px height plus safe area, 11–12px labels, an ink selected state, and a 2px indicator.
- Remove the unused `navigationBarTheme` if the custom bar remains, or wire it up if `NavigationBar` is adopted.
- Preserve the five destinations and `StatefulShellRoute.indexedStack` behaviour.

### C6 — Two-line eyebrow + title app bars

Where:

- `lib/features/tasks/presentation/tasks_screen.dart:39-43`
- `lib/features/habits/presentation/habits_screen.dart:26-31`
- `lib/features/stats/presentation/stats_screen.dart:37-43`
- `lib/features/settings/presentation/settings_screen.dart:33-39`
- `lib/features/weekly_review/presentation/weekly_review_screen.dart:54-63`
- `lib/features/more_tools/presentation/more_tools_screen.dart:17-23`
- `lib/features/auth/presentation/auth_shared.dart:29`
- `lib/core/theme/app_theme.dart:88-107` — toolbar height 64.

Problem:

- A `Column` with an eyebrow and a title inside a fixed-height app bar can overflow at 200% text scale.
- The pattern repeats the page name twice (eyebrow + title) and is visually repetitive.
- It prevents the large editorial page title that the new direction requires.

Required action:

- Remove the two-line app bar title. Put the page title in the content as a `displayL` header.
- The app bar holds back/close and actions only, or a single compact title on detail pages.
- Test at 200% text scale and 320px width.
- Do not simply reduce font sizes to make it fit.

**Module 1.9/1.10 status (22 December 2026):** Tasks and Habits remove their decorative eyebrow and use the plain page title plus local Quiet Ledger content/actions; the remaining screens listed above are still open.

### C7 — Typography is system-only and colour is baked into type roles

Where:

- `lib/core/theme/app_text_styles.dart:12-85` — no `fontFamily`; `bodyMedium` and `bodySmall` are hardcoded to `secondaryColor`.
- `lib/core/theme/app_theme.dart:37-40` and `:70-73` — the theme passes `lightOnSurfaceVariant`/`darkOnSurfaceVariant` as the body colour.
- `lib/features/focus/presentation/widgets/focus_timer_display.dart:92-97` — timer uses `fontFamily: 'monospace'`.
- No display styles are defined; `displayLarge` falls back to the Material default.

Problem:

- The app cannot achieve the editorial hierarchy without a display face.
- Body copy defaults to muted text, which weakens readability and makes every paragraph look secondary.
- Monospace timer conflicts with the rest of the type system.
- No tabular-figure style exists for stats and counters.

Required action:

- Bundle Archivo and Newsreader locally with OFL licences.
- Separate type roles from colour: `TextTheme` defines family/size/weight/tracking; usage applies `ink` or `inkSecondary`.
- Add `displayXL/L/M`, `numericL/M`, and `timer` styles.
- Replace the monospace timer with Archivo tabular figures.
- Update the theme mapping in `FOUNDATIONS.md` section 3.2 (finalized in Module 1.3; see section 3.8 for the `LockinTypography` extension and custom-token contract).

### C8 — Hardcoded spacing and magic numbers

Where (examples, not exhaustive):

- `lib/features/today/presentation/today_screen.dart:67-68` — 16/8 padding; `:72` — 20 padding; `:301-305` — 16/10; `:583` — 16/4; `:589-596` — 32; `:713` — 20/10/16/4.
- `lib/features/tasks/presentation/tasks_screen.dart:60-69` — fixed 56 height, 12/3 padding; `:86-100` — fixed 48 height, 12/6.
- `lib/features/habits/presentation/habits_screen.dart:35-44` — fixed 54 height, 12/4; `:97` — 16/4/16/12; `:112` — 10.
- `lib/features/stats/presentation/stats_screen.dart:398-430` — 72 height, 3 padding, 54 scale, 4 radius; `:649-656` — 16/4/12/100; `:700-745` — heatmap cell/gap values.
- `lib/core/widgets/empty_state.dart:39-56` — 80 circle, 36 icon, 16/8 gaps.
- `lib/features/focus/presentation/widgets/focus_timer_display.dart:30-31` — 64/320; `:94` — 30–54; `:132` — 9 stroke.

Problem:

- The app mixes 4/8/10/12/16/20/24/32/36/40/48/54/56/64/72/80/100. This makes alignment inconsistent and hard to tune.
- Fixed heights for text-bearing rows and filter bars are an accessibility risk.

Required action:

- Introduce the finalized layout tokens from `FOUNDATIONS.md` section 4 (spacing `space1`–`space16`, component dimensions, page margins, content widths, radii, breakpoints) through the planned `LockinSpacing`, `LockinDimensions`, and `LockinLayout` contract in section 4.8.
- Introduce the `LockinPage` scaffold that owns page margins, header spacing, content max width, and navigation/keyboard/safe-area bottom padding.
- Replace values screen by screen using the per-screen specs in `FOUNDATIONS.md` section 4.6 and the consistency checklist in 4.9; do not run a blind global search-and-replace, because some numbers are component-specific (icon size, chart geometry, timer dimension).
- Prefer `minHeight` and intrinsic sizing for text rows; never keep fixed heights on text-bearing containers.

### C9 — Feature-level gradients and glows

Where:

- `lib/features/focus/presentation/widgets/focus_timer_display.dart:62` — `[primary, secondary, cyan]` sweep gradient.
- `lib/features/focus/presentation/widgets/focus_timer_display.dart:145-167` — glow paint and sweep gradient.
- `lib/features/stats/presentation/stats_screen.dart:419-430` — focus bar gradient.
- `lib/features/stats/presentation/stats_screen.dart:620-635` — trend bar gradient.
- `lib/features/today/presentation/today_screen.dart:593-606` — Top 3 number badge gradient.
- `lib/features/shell/presentation/app_shell.dart:115-121` — selected navigation gradient.
- `lib/core/widgets/lockin_components.dart:36-40` — panel gradient.

Problem:

- These are hardcoded in feature code, so a theme-only change will leave the old identity visible.
- The focus ring is the most prominent example: a three-colour sweep with a blurred glow.

Required action:

- Replace with flat `ink` fills and neutral tracks.
- Remove the glow and all sweep/linear gradients.
- Keep progress animation, but animate value, not colour.
- Review each chart for accessibility after flattening; ensure bars remain distinguishable.

### C10 — Missing semantic tokens

Where:

- `lib/core/theme/app_colors.dart:74-90` — priority colours only.
- `lib/core/theme/app_theme.dart` — only Material `error`; no success/warning/info.
- State-like icons use `colorScheme.secondary` (for example, `settings_screen.dart:68` for connected sync).

Problem:

- There is no shared way to express success, warning, or info. Feature code improvises with secondary/primary/error.
- A monochrome system needs a precise functional palette more than a colourful one, because colour is rare and meaningful.

Required action:

- Add `LockinColors` as a `ThemeExtension` with the tokens in `FOUNDATIONS.md` sections 2.2–2.4 and 2.7.1.
- Replace ad hoc state colours with semantic tokens.
- Keep `ColorScheme.error` mapped to `danger`.

### C11 — Inconsistent empty, error, and retry states

Where:

- `lib/core/widgets/empty_state.dart:33-73` — centered 80px `primaryContainer` circle with a 36px primary icon.
- `lib/features/today/presentation/today_screen.dart:724-758` — custom left-aligned `_InlineEmpty` and `_EmptySection`.
- `lib/features/today/presentation/today_screen.dart:760-770` — `_Retry` text button.
- `lib/features/tasks/presentation/tasks_screen.dart:131-168` — `EmptyState` for errors and empty lists.
- `lib/features/stats/presentation/stats_screen.dart:44-57` — a text-button error.
- `lib/features/weekly_review/presentation/weekly_review_screen.dart:96-116` — `_InlineMessage`.

Problem:

- The same situation looks different across screens.
- The large coloured circle is decorative and conflicts with the monochrome direction.
- Retry copy and placement vary.

Required action:

- Create one `LockinEmptyState` with full-page and inline variants, and one error treatment.
- Use a 32px outlined icon in `inkSecondary`, no circle.
- Standardise copy: what happened + what to do + one action.

**Module 1.7 audit status (22 December 2026):** Not redesigned in Module 1.7 by scope. The legacy `EmptyState` (80px `primaryContainer` circle, 36px primary icon, 24px padding) remains, and the audit of call sites and ad hoc error/empty patterns is recorded in `COMPONENTS.md` section 13. This item remains open for the feature-screen modules.

**Module 1.8 status (22 December 2026):** Today now uses the section 13 inline empty/error and skeleton loading patterns locally; the shared `EmptyState`/`LockinEmptyState` component was not created, so this item remains open for other screens.

**Module 1.9 status (22 December 2026):** Tasks list, its form, and section headers use local Quiet Ledger skeleton and full-page empty/error patterns (max width 360, 48 vertical padding, 32 icon, standard copy/actions); the shared `EmptyState`/`LockinEmptyState` component remains uncreated for other screens.

**Module 1.10 status (22 December 2026):** Habits list and its create/edit form use local Quiet Ledger skeleton and full-page empty/error/unavailable patterns (max width 360, 48 vertical padding, 32 icon, standard copy/actions); the shared `EmptyState`/`LockinEmptyState` component remains uncreated for other screens.

**Module 1.11 status (23 December 2026):** Shared `LockinEmptyState` now implements the full-page Quiet Ledger empty/error treatment in `lockin_components.dart` and is used by the Tasks and Habits lists and forms; the legacy `EmptyState` remains for later screens.

**Module 1.12 status (23 December 2026):** Statistics uses a local `LockinSkeleton` loading layout and the shared `LockinEmptyState` for its error/retry state (`Statistics could not load`, `Try loading your statistics again.`, `Retry`); the legacy `EmptyState` remains for later screens.

### C12 — Fixed-height filter bars and segmented controls

Where:

- `lib/features/tasks/presentation/tasks_screen.dart:60-111` — two horizontal filter rows with fixed 56 and 48 heights.
- `lib/features/habits/presentation/habits_screen.dart:35-58` — fixed 54 height.
- `lib/features/stats/presentation/stats_screen.dart:69-91` — four-segment period control.
- `lib/features/settings/presentation/settings_screen.dart:183-231` — three-segment theme control.

Problem:

- Fixed heights can clip at 200% text scale.
- Four segments with labels ("Week", "Month", "30 days", "Year") can become unreadable on narrow screens.
- Two stacked filter rows consume vertical space on small phones.

Required action:

- Replace fixed heights with `minHeight` and padding.
- Collapse the two task filter rows into one filter bar (visual 32 chips in a 48-high lane, gap 8, horizontally scrolling) with a filter sheet/menu on compact screens; see `FOUNDATIONS.md` sections 4.3 and 4.6.
- Make the stats period control a visual 40-high segmented control in a 48-high tap lane that scrolls or becomes a menu on narrow screens.
- Test at 320px width and 200% text.

**Module 1.9 status (22 December 2026):** Tasks replaces the two fixed filter rows with one horizontally scrolling 48-high filter lane (combined completion and category chips, visual 32-high, 8 gap); the form priority segmented control sits in a horizontal 48-high lane. Other screens listed above remain open.

**Module 1.10 status (22 December 2026):** Habits replaces its fixed 54-high filter row with one horizontally scrolling 48-high filter lane (visual 32-high chips, 8 gap); the form schedule and priority segmented controls sit in horizontal 48-high lanes, with weekday chips wrapping. The remaining screens listed above are still open.

**Module 1.11 status (23 December 2026):** Tasks and Habits filter lanes and TaskForm due-date chips now share the `lockinChoiceChip` builder with the same Quiet Ledger chip styling; layout, scrolling, keys, and gap tokens are unchanged. The remaining screens listed above are still open.

**Module 1.12 status (23 December 2026):** Statistics replaces its period control with a horizontal 48-high tap lane around the visual segmented control and preserves the date range below it. The remaining screens listed above (Settings, Weekly Review, Focus, auth, Profile, Calendar, Focus apps, secondary tools) are still open.

### C13 — Floating action buttons and missing bottom padding

Where:

- `lib/features/tasks/presentation/tasks_screen.dart:193-197` — extended FAB.
- `lib/features/habits/presentation/habits_screen.dart:146-150` — extended FAB.
- `lib/features/calendar/presentation/calendar_screen.dart:45` — extended FAB.
- `lib/features/accountability/presentation/accountability_screen.dart:30` — extended FAB.
- `lib/features/money_manager/presentation/money_manager_screen.dart:75` — extended FAB.
- `lib/features/today/presentation/today_screen.dart:64-65` — bottom padding 24.
- `lib/features/tasks/presentation/tasks_screen.dart:170-187` — list without bottom padding.
- `lib/features/habits/presentation/habits_screen.dart:131-137` — list without bottom padding.

Problem:

- FABs are floating decorations and there are five of them, each with its own placement.
- Lists can place their last row under the bottom navigation or FAB.
- The new direction prefers a single app-bar create action.

Required action:

- Retire the extended FAB in favour of an app-bar `+` action and an empty-state primary action (both 48×48 / 48 high per `FOUNDATIONS.md` section 4.3).
- Add bottom padding equal to the rendered bottom-navigation height (minimum 64 + bottom safe inset, growing with text scale) + 24 to every scroll view, derived from the shared shell value rather than a hardcoded 80 or 100; full-screen routes use bottom safe inset + 32.
- Verify that the last row and any sticky action remain reachable above the navigation bar and keyboard.

**Module 1.9 status (22 December 2026):** The Tasks extended FAB and its missing list bottom padding are retired; Tasks uses `LockinPage` measured tab clearance, app-bar `+` create action, and empty-state create action. The other four FABs remain open for their screen modules.

**Module 1.10 status (22 December 2026):** The Habits extended FAB and its missing list bottom padding are also retired; Habits uses `LockinPage` measured tab clearance, app-bar `+` create action, and empty-state create action. The remaining three FABs (Calendar, Accountability, Money Manager) remain open for their screen modules.

**Modules 1.20, 1.23, 1.24 status (26 December 2026):** Calendar, Money Manager, and Accountability retire the last extended FABs in favour of 48x48 app-bar actions (and empty-state creation where applicable), completing C13 FAB retirement.

### C14 — Decorative and grandiose copy

Where:

- `lib/features/today/presentation/today_screen.dart:75` — "Command center / Today".
- `lib/features/today/presentation/today_screen.dart:98` — "A steady day starts with one clear next step."
- `lib/features/tasks/presentation/tasks_screen.dart:42` — "Mission control".
- `lib/features/habits/presentation/habits_screen.dart:30` — "Consistency system".
- `lib/features/stats/presentation/stats_screen.dart:41` — "Performance analytics".
- `lib/features/settings/presentation/settings_screen.dart:37` — "Personalize".
- `lib/features/settings/presentation/settings_screen.dart:78` — "Lockin cloud".
- `lib/features/settings/presentation/settings_screen.dart:168` — "Interface".
- `lib/features/settings/presentation/settings_screen.dart:239` — "Interaction".
- `lib/features/weekly_review/presentation/weekly_review_screen.dart:59` — "Performance report".
- `lib/features/more_tools/presentation/more_tools_screen.dart:21` — "Additional tools".
- `lib/features/stats/presentation/stats_screen.dart:521` — "Deterministic insights".

Problem:

- The copy sounds like a dashboard product, not a serious personal tool.
- The eyebrows repeat the page name and add visual noise.
- Some messages are vague or technical ("Check your connection to local storage").

Required action:

- Apply the replacements in `FOUNDATIONS.md` section 8.3.
- Remove decorative eyebrows from app bars and section headers.
- Keep factual detail where it helps; simplify the main message.
- Do not introduce localization in this pass; strings remain inline.

**Module 1.9 status (22 December 2026):** Tasks removes the "Mission control" eyebrow and uses the plain `Tasks` page title with factual sort/filter/empty/error copy; the remaining screens listed above are still open.

**Module 1.10 status (22 December 2026):** Habits removes the "Consistency system" eyebrow and uses the plain `Habits` page title with factual consistency, filter, empty, error, and form copy; the remaining screens listed above are still open.

**Module 1.12 status (23 December 2026):** Statistics removes the "Performance analytics" header decoration, the "Deterministic insights" eyebrow, and decorative panel copy; it uses the plain `Stats` page title with factual date range, metric, trend, observation, and empty/error copy. The remaining screens listed above are still open.

**Module 1.21 status (26 December 2026):** More Tools removes the "Additional tools" eyebrow and intro panel, using a plain `More Tools` title and supporting text; the remaining listed screens have been migrated in Modules 1.15-1.24.

### C15 — Feature breadth and per-screen divergence

Current routes and screens:

| Route | Current pattern | Target pattern | Phase |
| --- | --- | --- | --- |
| `/today` | Header panel, XP panel, progress panel, Top 3 cards, habit cards, task cards | Editorial header, quiet XP line, progress rule, numbered Top 3, flat rows | 2 |
| `/tasks` | Two filter rows, cards, FAB | One filter bar, flat rows, app-bar create | 2 |
| `/habits` | Filter chips, consistency panel, cards, FAB | Filter bar, consistency line, flat rows, app-bar create | 2 |
| `/stats` | Segmented period, metric cards, gradient bars, heatmap, observation cards | Metric grid, monochrome charts, editorial observations | 3 |
| `/settings` | Nine cards, eyebrow app bar | Grouped flat list | 3 |
| `/weekly-review` | Eyebrow, panels, text fields | Editorial reflective layout | 3 |
| `/focus` | Gradient/glow ring, monospace timer, panels | Monochrome timer, flat controls | 4 |
| `/login`, `/sign-up`, `/forgot-password`, `/email-verification` | Accent panel, eyebrow | Flat editorial form | 4 |
| `/profile` | Panels/cards | Form sections | 4 |
| `/calendar` | Cards, grid, FAB | Ledger grid, flat rows | 4 |
| `/focus/apps` | Five panels | Settings-style list with checkboxes | 4 |
| `/more-tools` | Intro panel + cards | Link rows | 5 |
| `/study-hub` | Four cards | Search + book rows | 5 |
| `/money-manager` | Nine cards, FAB | Ledger rows, summary header | 5 |
| `/accountability` | Four cards, FAB | Group rows, challenge rows | 5 |

Problem:

- The app has grown beyond the original five tabs. A single global theme change will not make secondary tools coherent.
- Each feature has its own card/panel assumptions.

Required action:

- Follow the migration order in section 4.
- Build the shared page, row, form, and empty-state patterns before migrating secondary tools.
- Do not redesign all screens in one change; visual regression risk is too high.

### C16 — No visual regression or token tests

Where:

- `test/` currently contains data, repository, grouping, theme-mode, and widget tests. There is no golden or token test suite.

Problem:

- A redesign of shared components can change every screen without a failing test.
- Contrast and token usage are not enforced.

Required action:

- Add token tests for the palette and contrast ratios.
- Add golden tests for the core components in light/dark and large text.
- Add widget tests for the page scaffold, task row, habit row, buttons, inputs, and empty state.
- Do not rely on manual screenshots as the only regression gate.

### C17 — Platform brand assets

Where:

- Android/iOS launcher icons and splash assets are outside `lib/` and were not changed in this module.

Problem:

- The in-app identity can be monochrome while the launcher icon still uses the old blue/cyan gradient.
- Splash and notification icons may also carry the old mark.

Required action:

- Audit `android/app/src/main/res/` and iOS asset catalogs in the polish phase.
- Use a monochrome wordmark or monogram.
- Keep the notification icon a simple monochrome silhouette.
- Do not change platform assets in a UI module without a visual review.

### C18 — Import convention

Where:

- All UI files import `package:material_ui/material_ui.dart`; `pubspec.yaml:41` declares `material_ui: any`.

Problem:

- This is the established convention in the repository. Introducing `package:flutter/material.dart` in one file would create inconsistent types and imports.

Required action:

- Keep the existing import convention in implementation modules.
- Do not add a second Material import style.

### C19 — Nested scaffolds and safe area

Where:

- `lib/features/shell/presentation/app_shell.dart:35-77` — shell `Scaffold` with `bottomNavigationBar`.
- Each tab screen also has its own `Scaffold` and `AppBar` (for example, `today_screen.dart:43`, `tasks_screen.dart:37`, `habits_screen.dart:25`, `stats_screen.dart:36`, `settings_screen.dart:32`).

Problem:

- Nested scaffolds can produce double safe-area padding or inconsistent bottom insets.
- Content padding is managed per screen, which makes the bottom-navigation overlap easy to miss.

Required action:

- Introduce the `LockinPage` scaffold and standardise bottom padding using the safe-area and clearance conventions in `FOUNDATIONS.md` sections 4.2 and 4.8.
- Audit safe area on devices with gesture navigation and on tablets, including edge-to-edge Android and notched iOS; never add manual status-bar padding or a second bottom `SafeArea` in tab screens.
- Keep the shell as the only owner of the bottom navigation; full-screen routes outside the shell use `SafeArea` and safe-bottom + 32.

### C20 — Dark mode surface separation without shadows

Where:

- `lib/core/theme/app_colors.dart:37-46` — navy dark surfaces.
- `lib/core/theme/app_theme.dart:140-151` — cards use `surfaceContainer`; dark separation relies on tonal steps.

Problem:

- The target dark theme is neutral graphite with border-based hierarchy. On low-quality displays, subtle borders can disappear.
- Removing shadows without adding borders can make surfaces merge.

Required action:

- Use `border` on every bounded surface.
- Test dark mode on an OLED phone and a low-brightness LCD.
- Do not compensate with coloured glows.

### C21 — Category and priority colour are over-applied

Where:

- `lib/features/tasks/presentation/widgets/task_tile.dart:54-71` — priority colour mapping.
- `lib/features/tasks/presentation/widgets/task_tile.dart:96-111` — 3px coloured status rail.
- `lib/features/tasks/presentation/widgets/task_tile.dart:166-173` — category `Chip` with a 5px avatar.
- `lib/features/habits/presentation/widgets/habit_tile.dart:57-65` — category `Chip`.
- `lib/features/categories/presentation/category_editor_sheet.dart:35,110,123` — category palette and white check mark.

Problem:

- Category colour becomes a chip fill and a rail, adding decoration to every row.
- The priority rail duplicates the flag icon and label.
- White check marks on some palette colours may not meet contrast.

Required action:

- Category: 6px dot + name, no chip.
- Priority: flag icon + label, no rail; use the functional colour on the icon/text.
- Keep the category palette and selection UI, but verify the check mark contrast on every swatch.
- Preserve category assignment and priority values.

### C22 — `LockinPanel.accent` is a public API

Where:

- `lib/core/widgets/lockin_components.dart:9-25` — `accent` parameter.
- Used in Today (`today_screen.dart:69-71`, `:497-498`), auth (`auth_shared.dart:69`), More Tools (`more_tools_screen.dart:27-28`), and other screens.

Problem:

- `accent` currently means gradient + coloured border + shadow. The new system needs a different emphasis concept.
- Removing the parameter breaks call sites; keeping it with the same name but new meaning is confusing.

Required action:

- Deprecate `accent` in favour of a documented `emphasis` flag that adds a 1.5px ink border only.
- Update call sites in the same migration phase.
- Do not leave two competing emphasis mechanisms.

**Module 1.7 status (22 December 2026):** Partially resolved. `LockinPanel.accent` now applies only a 1.5px `ink` emphasis border with no gradient, coloured border, or shadow; there is no second emphasis mechanism. The parameter was kept with its existing name for call-site compatibility. Renaming it to `emphasis` across the 33 existing feature-screen call sites is deferred to the screen migration modules.

### C23 — Completion and achievement motion uses bounce

Where:

- `lib/core/widgets/lockin_motion.dart:43-114` — `LockinCompletionScale` scales to 1.12 and back.
- `lib/core/widgets/lockin_motion.dart:116-139` — `LockinAchievementUnlock` uses `Curves.easeOutBack`.
- `lib/core/widgets/lockin_motion.dart:20-41` — skeleton.
- `lib/core/widgets/lockin_motion.dart:8-18` — haptics.

Problem:

- Scale pops and overshoot are playful and conflict with the mature, restrained direction.
- The motion is shared, so changing it affects task and habit completion everywhere.

Required action:

- Replace the scale pop with a checkbox fill + strikethrough fade (120ms).
- Replace the achievement overshoot with a simple fade/slide or no motion.
- Keep `MediaQuery.disableAnimationsOf` and haptic preferences.
- Keep skeleton loading, but make it a neutral block with an optional opacity pulse.

**Module 1.8 status (22 December 2026):** Today's `HabitCompletionButton` no longer uses `LockinCompletionScale`; the shared motion classes remain unchanged and this item remains open for other screens.

### C24 — `ColorScheme.secondary` is overloaded

Where:

- 40 references across the app.
- Examples: `lockin_components.dart:99` (heading bar), `today_screen.dart:519` (progress ring), `settings_screen.dart:68` (connected sync), `stats_screen.dart:533` (observation icons), `focus_timer_display.dart:62` (ring gradient).

Problem:

- `secondary` currently means "cyan accent", "success", "progress", and "emphasis" depending on the screen.
- Mapping `secondary` to a neutral in the new theme will silently change meanings; some icons that meant "connected" will become plain ink.

Required action:

- Audit every `colorScheme.secondary` usage.
- Replace with `success` for connected/completed, `info` for active/sync, `ink` for emphasis, and `inkSecondary` for neutral icons.
- Only then map `secondary` to `inkSecondary` in the `ColorScheme`.

### C25 — `LockinEyebrow` is used as decoration

Where:

- `lib/core/widgets/lockin_components.dart:136-152`.
- Used on Tasks, Habits, Stats, Settings, Weekly Review, Focus, Auth, More Tools, Profile, and other screens.

Problem:

- The eyebrow is almost always a restatement of the page name or a vague label ("Personalize", "Consistency system").
- It adds a third type size and a coloured accent to every header.

Required action:

- Remove the eyebrow from page headers.
- Keep a neutral overline only for real context: date, week range, group label.
- Do not replace it with another decorative label style.

**Module 1.7 status (22 December 2026):** Partially resolved. `LockinEyebrow` now uses the neutral `overline` token with `inkSecondary` and no accent colour, and `LockinSectionHeading` renders its optional context as sentence-case `bodyS`/`inkSecondary` after the title rather than an uppercase eyebrow above it. Existing page-header and section usages still need to be removed or retained only for real context during the feature-screen modules.

**Module 1.12 status (23 December 2026):** Statistics removes its decorative "Performance analytics" header and "Deterministic insights" section eyebrow and uses the plain `Stats` page title with factual labels; the shared `LockinEyebrow` and `LockinSectionHeading` APIs remain unchanged. Other listed screens are still open.

## 4. Migration order

The migration is intentionally phased. Each phase must leave the app working and pass `flutter analyze` and `flutter test`.

### Phase 1 — Foundations

- Replace `AppColors` and `AppTheme` with the explicit neutral scheme.
- Add `LockinColors` `ThemeExtension`.
- Add typography tokens and bundle Archivo/Newsreader (spec finalized in Module 1.3, `FOUNDATIONS.md` section 3).
- Add spacing, dimension, responsive, radius, and motion tokens finalized in `FOUNDATIONS.md` section 4 (`LockinSpacing`, `LockinDimensions`, `LockinLayout` per section 4.8).
- Flatten `CardTheme`, `InputDecorationTheme`, `SegmentedButtonTheme`, `ChipTheme`, `DialogTheme`, `BottomSheetTheme`, and `SnackBarTheme`.
- Set `surfaceTint` to transparent.
- Add token/contrast tests, including layout token values and breakpoint thresholds.
- Do not restructure screens yet; expect the app to look partially neutral and partially old.

### Phase 2 — Shell and daily loop

- Build `LockinPage` and the editorial page header using the margin, header, content-width, safe-area, and navigation-clearance contract in `FOUNDATIONS.md` sections 4.2 and 4.8.
- Flatten the bottom navigation (min 64 + safe inset, edge to edge, 720 max centered on medium/expanded, ink selected state).
- Redesign `LockinPanel`, `LockinSectionHeading`, and `LockinEyebrow`. (Done in Module 1.7.)
- Migrate Today, Tasks, and Habits to flat rows using the per-screen specs in `FOUNDATIONS.md` section 4.6. (Done: Today in Module 1.8, Tasks in Module 1.9, Habits in Module 1.10.)
- Retire the FABs on Tasks and Habits. (Done in Modules 1.9-1.10.)
- Add bottom padding to lists using the shell-derived clearance value. (Done for Today, Tasks, and Habits via `LockinPage`.)
- Add golden tests for the shell, task row, habit row, and page header. (Still open; no golden infrastructure yet.)

### Phase 3 — Insight and settings

- Migrate Stats to the metric grid, monochrome charts, and editorial observations. (Done in Module 1.12.)
- Migrate Settings to grouped flat rows. (Done in Module 1.14.)
- Migrate Weekly Review to the editorial reflection layout. (Done in Module 1.15.)
- Add golden tests for charts, heatmap, and settings rows.

### Phase 4 — Focus, auth, and planning

- Migrate Focus to the monochrome timer. (Done in Module 1.16.)
- Migrate Focus apps to Quiet Ledger settings-style list. (Done in Module 1.17; no tests, build, or device/app-blocking verification run.)
- Migrate auth screens to the flat editorial form. (Done in Module 1.18; no tests, build, emulator, or live Firebase auth verification run.)
- Migrate Profile and Calendar. (Profile done in Module 1.19; Calendar done in Module 1.20. No tests, build, or emulator run in either module.)
- Verify focus blocking and session persistence after visual changes.

**Phase 4 progress:** Focus (Module 1.16), Focus apps (Module 1.17), auth (Module 1.18), Profile (Module 1.19), and Calendar (Module 1.20) are done; Phase 4 is complete. Focus and Focus apps app-blocking remains unverified on a physical device and live Firebase auth remains unverified; Modules 1.17-1.20 had no tests, build, or emulator run.

### Phase 5 — Secondary tools

- Migrate More Tools, Study Hub, Money Manager, and Accountability. (Done: More Tools Module 1.21, Study Hub Module 1.22, Money Manager Module 1.23, Accountability Module 1.24; Phase 5 complete.)
- Use the ledger, book-row, and group-row patterns.
- Preserve all local data and calculations.

**Phase 5 progress:** all four secondary tools are migrated to the Quiet Ledger; each module ran only format and focused analyzer checks (no tests, build, or emulator run in Modules 1.21-1.24).

### Phase 6 — Polish and release

- Audit launcher icon, splash, and notification icon.
- Add remaining golden tests and accessibility checks.
- Verify light/dark, 320px width, 200% text, reduced motion, and screen-reader order.
- Run a final `flutter analyze` and `flutter test`.
- Physical-device validation remains required before release.

## 5. Verification plan

### Automated

- `flutter analyze` — no issues.
- `flutter test` — all tests pass.
- Add token tests:
  - Assert `surfaceTint` is transparent.
  - Assert body/background contrast ratios meet 4.5:1.
  - Assert functional colours meet 4.5:1 on canvas/surface.
  - Assert interactive borders meet 3:1.
  - Assert the exact spacing scale (`space1`–`space16`: 4, 8, 12, 16, 20, 24, 32, 40, 48, 64), component dimensions (section 4.3), page margins (20/24/32), content-width caps (720/960/560/400/480/640/720), and breakpoints (600/1024).
- Add golden tests:
  - Page header, section header, task row, habit row, settings row.
  - Primary/secondary/text/destructive buttons (default and 200% text).
  - Text field, segmented control (40 visual in 48 lane), chips (32 visual in 48 lane), checkbox, switch, slider.
  - Empty state, error state, skeleton.
  - Stats metric grid, bar chart, heatmap.
  - Dialog, bottom sheet, snackbar.
  - Calendar month grid at 320px and default width.
  - Light and dark; 1.0 and 2.0 text scale.
- Add widget tests for 320px width and 200% text on the daily loop screens, plus medium/expanded centering and capped content widths, keyboard inset with a sticky footer, and last-row clearance above the bottom navigation.
- Assert 48×48 semantics/mouse hit targets for interactive controls and at least 8px between independent adjacent hit areas.

### Manual

- Light and dark mode on every migrated screen.
- 320px width and 200% text scale; no clipping or overlap.
- Last list row and sticky action reachable above the bottom navigation.
- Focus ring visible on keyboard/switch navigation.
- Screen-reader labels for checkboxes, progress, charts, and navigation.
- Reduced motion disables all decorative motion.
- Category dot and priority icon/label remain understandable without colour.
- Dark mode on an OLED phone and a low-brightness LCD.
- No raw hex, arbitrary radius, or shadow added to feature code.

### Baseline status at Module 1.1

The documentation-only module did not change any Dart code. Running the existing checks at the time of writing produced:

- `flutter analyze`: not clean. 88 issues, including one error in `admin/test/widget_test.dart` (`MyApp` is not defined), warnings, and lints in `lib/` and `test/`. These are pre-existing and outside the documentation scope.
- `flutter test`: 67 passed, 2 failed. The failures are pre-existing: `test/core/database/daily_top_three_migration_test.dart` (the `focus_single_active` index already exists during migration) and `test/widget_test.dart` (missing `firebaseStatusProvider` override and an expectation of `NavigationBar` while the shell uses a custom bar).

These baseline failures must be resolved before a later UI module can claim a clean verification gate. They are not caused by the design documentation and were not modified in Module 1.1.

### Status at Module 1.3

Module 1.3 was documentation-only and did not change Dart code or rerun the expensive analyzer/test gate; the Module 1.2 verification remained the baseline: `flutter analyze` reported 88 pre-existing issues and `flutter test` reported 67 passed, 2 failed (the same two pre-existing failures listed above). Typography in `FOUNDATIONS.md` section 3 is now finalized; implementation is still pending in Phase 1, including C7 (font bundling, colour-free type roles, display styles, tabular timer, and token tests). `COMPONENTS.md` snackbar line height was aligned to the finalized `bodyM` token (14/22).

### Status at Module 1.4

Module 1.4 was documentation-only and did not change Dart code or rerun the analyzer/test gate; the Module 1.2 baseline above still applies. The spacing, dimensions, touch-target, responsive, and per-screen layout system is now finalized in `FOUNDATIONS.md` section 4, and `COMPONENTS.md` dimensions were aligned to it (including habit stepper targets raised from 44 to 48, empty-state message line cap removed, form max widths, overlay spacing, and secondary-tool screen dimensions). Implementation is still pending: no `LockinSpacing`, `LockinDimensions`, `LockinLayout`, or `LockinPage` classes exist yet; they are planned for Phase 1 (tokens/helpers) and Phase 2 (`LockinPage` and shell). C8, C12, C13, and C19 are updated to point at the finalized section 4 contract. C1–C7, C9–C11, C14–C18, and C20–C25 remain as previously audited.

### Status at Module 1.5 and 1.6 (verified 22 December 2026)

Modules 1.5 and 1.6 implemented the theme/layout foundations and the shared `LockinPage` scaffold. The Module 1.6 recovery pass audited the in-progress work, corrected a full-screen bottom inset that was applied twice, renamed the misleading `LockinPage.slivers` parameter to `sections`, aligned the header trailing action with the title row, removed a `dependOnInheritedWidgetOfExactType` call from post-frame callbacks, and added tests for sections, header trailing alignment, single safe-area padding, and measured navigation clearance. No feature screen, business logic, database, route, or Firebase code was changed.

Verification actually run on 22 December 2026:

- `flutter test test/core/widgets/lockin_page_test.dart`: 10 passed, 0 failed.
- `flutter analyze lib/core/widgets/lockin_page.dart lib/features/shell/presentation/app_shell.dart test/core/widgets/lockin_page_test.dart`: No issues found.
- `flutter analyze` (full project): 88 issues, matching the recorded Module 1.1 baseline; focused analysis of the new/changed theme, page, shell, and test files is clean.
- `flutter test` (full suite): 87 passed, 1 failed — only the pre-existing `test/core/database/daily_top_three_migration_test.dart` duplicate `focus_single_active` index failure remains. `test/widget_test.dart` now passes after being updated for `NavigationBar` and provider overrides.

Physical-device and emulator verification was not performed. Remaining Module 1.6 limitations: no feature screen consumes `LockinPage` yet; no golden/screenshot tests; the bottom-navigation clearance padding on tab pages is applied even though the shell keeps the body above its navigation bar (matching the documented clearance contract until the shell/navigation module revisits it).

### Status at Module 1.7 (verified 22 December 2026)

Module 1.7 migrated the three shared components in `lib/core/widgets/lockin_components.dart` to the Quiet Ledger without changing their public constructor signatures:

- `LockinPanel`: flat `surface` fill, 1px `border` or 1.5px `ink` emphasis border, 8px radius, 20px (`space5`) default padding, no gradient or shadow. `accent` remains as a compatibility alias for the ink emphasis border.
- `LockinSectionHeading`: removed the cyan bar and glow; `titleL`/`ink` title with header semantics, optional `bodyS`/`inkSecondary` sentence-case context after the title, 32px above/12px below section spacing, and the existing 48px-minimum `TextButton` action.
- `LockinEyebrow`: uppercase `overline` token in `inkSecondary`, no accent colour.

Added `test/core/widgets/lockin_components_test.dart` (6 tests covering light/dark tokens, no gradient/shadow, emphasis border, typography, optional properties, semantics, 48px action target, and 320px/200% text wrapping). No feature screen, database, business logic, navigation, dependency, golden infrastructure, or unrelated file was changed. `EmptyState` and error states were audited only and documented in `COMPONENTS.md` section 13.

Verification actually run on 22 December 2026:

- `flutter test test/core/widgets/lockin_components_test.dart`: 6 passed, 0 failed.
- `flutter analyze lib/core/widgets/lockin_components.dart test/core/widgets/lockin_components_test.dart`: No issues found.
- `flutter analyze` (full project): 88 issues, matching the recorded pre-existing baseline.
- `flutter test` (full suite): 93 passed, 1 failed — only the pre-existing `test/core/database/daily_top_three_migration_test.dart` duplicate `focus_single_active` index failure remains.

Remaining Module 1.7 limitations: feature screens still use the legacy cards, gradients, fixed heights, FABs, and decorative eyebrows; legacy screen call sites still use the `accent` parameter name and place multiple panels on one screen; `EmptyState` and error/loading states remain unmigrated; no golden/screenshot tests exist; no device/emulator or visual inspection was performed.

### Status at Module 1.8 (verified 22 December 2026)

Module 1.8 migrated Today, its Top 3 picker sheet, and the habit completion stepper to the Quiet Ledger while preserving existing routes, providers, repositories, interactions, and offline behaviour:

- `lib/features/today/presentation/today_screen.dart` uses `LockinPage` (reading width, measured tab clearance, app-bar actions), the editorial date-overline/greeting header, quiet XP/progress metadata with 2px rules, flat numbered Top 3 ledger rows, 72px habit rows, 64px task rows, and inline skeleton/empty/error states. A local `_TodaySectionHeading` stacks the action below the title at content widths below 320px or text scale above 1.4 so the screen passes 320px/200% checks without changing shared `LockinSectionHeading`.
- `lib/features/today/presentation/widgets/top_three_picker_sheet.dart` uses Quiet Ledger tokens, typography, flat rows, skeletons, and inline error/retry while preserving the existing height, selection, add, pop, and snackbar behaviour.
- `lib/features/habits/presentation/widgets/habit_completion_button.dart` is restyled as a 48px Quiet Ledger stepper with `titleM` tabular counts and no completion-scale bounce; its public API is unchanged.
- Haptics use the shared `lockinHaptic` helper (extended with selection/light/medium kinds) for task and habit completion, Top 3 reorder/remove/add, habit stepper and open, refresh, and navigation/focus actions. Every trigger respects the persisted `interactionPreferencesProvider` haptic preference and fires once per action; no-op Top 3 moves do not trigger feedback.
- `test/features/today/presentation/today_screen_test.dart` adds 11 focused widget tests covering light/dark tokens, header/sections/status/provider content, empty/create actions, skeleton loading, inline errors/retry, real task/habit completion, Top 3 reorder/remove/add/picker and picker error/retry, navigation to focus/tasks/habits/habit detail, 320px/200% text plus expanded-width capping, and single-haptic/disabled-preference behavior. `test/widget_test.dart` now asserts `TodayScreen` because the migrated page has no app-bar title.
- No other feature screen, database, business logic, provider architecture, navigation, dependency, or golden infrastructure was changed. `LockinCompletionScale` and shared `EmptyState` remain in place for later modules.

Verification actually run on 22 December 2026:

- `flutter test test/features/today/presentation/today_screen_test.dart`: 11 passed, 0 failed.
- `flutter analyze lib/core/widgets/lockin_motion.dart lib/features/today/presentation/today_screen.dart lib/features/today/presentation/widgets/top_three_picker_sheet.dart lib/features/habits/presentation/widgets/habit_completion_button.dart test/features/today/presentation/today_screen_test.dart test/widget_test.dart`: No issues found.
- `flutter test test/widget_test.dart test/features/today/data/drift_daily_top_three_repository_test.dart`: 2 passed, 0 failed.
- `flutter analyze` (full project): 88 issues (82 info, 5 warning, 1 error), matching the pre-existing baseline.
- `flutter test` (full suite): 104 passed, 1 failed — only the pre-existing `test/core/database/daily_top_three_migration_test.dart` duplicate `focus_single_active` index failure remains.

Remaining Module 1.8 limitations: no golden/screenshot tests or device/emulator/visual inspection were performed; 320px/200% and expanded-width behavior are covered by widget tests only; haptic call types and single-trigger behavior are verified through a mocked platform channel, not real device feel; the shared `LockinSectionHeading` still needs its own 320px/200% fix in a later shared-component module (Today uses a local wrapper); other feature screens remain on the legacy blue/cyan implementation; shared `EmptyState`/error/loading components and `LockinCompletionScale`/`LockinAchievementUnlock` remain unmigrated; the pre-existing migration test failure and 88 analyzer issues remain.

### Status at Module 1.9 (verified 22 December 2026)

Module 1.9 migrated the Tasks list and create/edit form to the Quiet Ledger while preserving existing routes, providers, repositories, interactions, and offline behaviour:

- `tasks_screen.dart`, `task_form_screen.dart`, `widgets/task_tile.dart`, and `widgets/task_section_header.dart` use `LockinPage`, grouped flat 64px task rows, a single horizontally scrolling 48px filter lane, app-bar sort and `+` create actions, local full-page skeleton/empty/error states, and restyled due-date, priority, category, and reminder controls. The Tasks FAB and "Mission control" eyebrow are removed.
- Haptics reuse the existing shared `lockinHaptic` helper and persisted `interactionPreferencesProvider` preference for completion/uncompletion, open/focus, swipe, delete confirmation, task save/create, filter/sort/category/priority/due/reminder selection, archive, completion toggle, and discard actions; there are no duplicate triggers and no passive render/scroll haptics. New-form dirty tracking now compares controller text to the loaded baseline, so focus/selection changes no longer trigger a spurious discard prompt.
- `test/features/tasks/presentation/tasks_screen_test.dart` adds 14 focused widget tests covering light/dark rows, filters/sorting, empty/error/loading states, completion/delete, navigation, form create/validate, form edit/actions, form loading/error, 320px/200% text plus width caps, and single-haptic/disabled-preference behaviour.
- No database schema/migration, provider architecture, route, dependency, business-rule, shell, or other feature-screen change was made. Shared `EmptyState`, `LockinSectionHeading`, and `CategoryPicker` remain unchanged; Tasks uses local layouts/states and the existing picker callback.

Verification actually run on 22 December 2026:

- `flutter test test/features/tasks/presentation/tasks_screen_test.dart`: 14 passed, 0 failed.
- `flutter analyze lib/features/tasks/presentation/tasks_screen.dart lib/features/tasks/presentation/task_form_screen.dart lib/features/tasks/presentation/widgets/task_tile.dart lib/features/tasks/presentation/widgets/task_section_header.dart test/features/tasks/presentation/tasks_screen_test.dart`: No issues found.
- Full `flutter analyze` / `flutter test` were not rerun in Module 1.9; the Module 1.8 baseline remains 88 pre-existing analyzer issues and 104 passed, 1 pre-existing migration failure.

Remaining Module 1.9 limitations: no golden/screenshot tests or device/emulator/visual inspection were performed; 320px/200% and expanded-width behaviour are covered by widget tests only; haptic call types and single-trigger behaviour are verified through a mocked platform channel, not real device feel; the shared `EmptyState`/error/loading components, `LockinSectionHeading`, and `CategoryPicker` remain unmigrated; other feature screens (Habits next) remain on the legacy implementation; the pre-existing migration test failure and 88 analyzer issues remain.

### Status at Module 1.10 (verified 22 December 2026)

Module 1.10 migrated the Habits list, habit rows, and create/edit form to the Quiet Ledger while preserving existing routes, providers, repositories, interactions, and offline behaviour:

- `habits_screen.dart`, `habit_form_screen.dart`, `widgets/habit_tile.dart`, `widgets/habit_streak_badge.dart`, and `widgets/habit_schedule_label.dart` use `LockinPage` (reading/form widths, measured clearance), a single horizontally scrolling 48px filter lane, a consistency line with a 2px progress rule, flat 72px habit rows with wrapped metadata and the existing 48px `HabitCompletionButton` stepper (stacked below row info at content widths under 300px or text scale above 1.4), app-bar `+` create action, local full-page skeleton/empty/error/unavailable states, and restyled start-date, schedule, weekday, priority, category, reminder, consistency, and recent-history controls. The Habits FAB and "Consistency system" eyebrow are removed.
- Haptics reuse the existing shared `lockinHaptic` helper and persisted `interactionPreferencesProvider` preference for completion/uncompletion, habit stepper steps (stronger at target), open/navigation, create/save, filters, selection controls, reminder actions, archive/delete/discard actions, and back; there are no duplicate triggers and no passive render/scroll haptics. Form loading waits for the detail load before dirty tracking is enabled, and dirty tracking compares controller text to the loaded baseline, so focus/selection changes no longer trigger a spurious discard prompt.
- `test/features/habits/presentation/habits_screen_test.dart` adds 14 focused widget tests covering light/dark list rows, filters/summary/streak semantics, completion/step/navigation haptics, loading skeleton, error/retry, empty/create, form create/validation/controls/haptics, edit/reminder/archive/delete flows, form loading skeleton, load errors/retry, unavailable state, permission denial, 320px/200% text plus width caps, and disabled-preference suppression.
- No database schema/migration, provider architecture, route, dependency, business-rule, shell, or other feature-screen change was made. Shared `EmptyState`, `LockinSectionHeading`, and `CategoryPicker` remain unchanged; Habits uses local layouts/states and the existing picker callback.

Verification actually run on 22 December 2026:

- `flutter test test/features/habits/presentation/habits_screen_test.dart`: 14 passed, 0 failed.
- `flutter analyze lib/features/habits/presentation/habits_screen.dart lib/features/habits/presentation/habit_form_screen.dart lib/features/habits/presentation/widgets/habit_tile.dart lib/features/habits/presentation/widgets/habit_streak_badge.dart lib/features/habits/presentation/widgets/habit_schedule_label.dart lib/features/habits/presentation/widgets/habit_completion_button.dart test/features/habits/presentation/habits_screen_test.dart`: No issues found.
- Full `flutter analyze` / `flutter test` were not rerun in Module 1.10; the Module 1.8 baseline remains 88 pre-existing analyzer issues and 104 passed, 1 pre-existing migration failure.

Remaining Module 1.10 limitations: no golden/screenshot tests or device/emulator/visual inspection were performed; 320px/200% and expanded-width behaviour are covered by widget tests only; haptic call types and single-trigger behaviour are verified through a mocked platform channel, not real device feel; the shared `EmptyState`/error/loading components, `LockinSectionHeading`, and `CategoryPicker` remain unmigrated; remaining feature screens (Stats, Settings, Weekly Review, Focus, auth, Profile, Calendar, Focus apps, More Tools, Study Hub, Money Manager, Accountability) remain on the legacy implementation; the pre-existing migration test failure and 88 analyzer issues remain.

### Status at Module 1.11 (verified 23 December 2026)

Module 1.11 completed the daily-experience consistency and polish audit across Today, Tasks, Habits, their forms/picker, and shared Quiet Ledger components while preserving every existing capability, route, provider, repository, data record, and business rule:

- `lockin_components.dart` fixes `LockinSectionHeading` horizontal padding to align section titles/actions with the content edge, and adds shared `LockinEmptyState`, `LockinFormSectionLabel`, and `lockinChoiceChip` used by Tasks and Habits lists/forms. Deliberate per-screen spec differences (filter-lane gaps, task divider inset, row heights, app-bar actions, form layouts) were preserved.
- Today reuses `HabitStreakBadge`, exposes `Complete <title>` / `Mark <title> open` checkbox semantics and header semantics on group labels, emits the shared selection haptic once on inline retries, and aligns the stacked section action; `TopThreePickerSheet` uses shared relative `dateLabel` copy with a `No due date` fallback and selection haptic on retry.
- `test/core/widgets/lockin_components_test.dart` now covers the shared heading padding, `LockinEmptyState`, `LockinFormSectionLabel`, and `lockinChoiceChip`; `today_screen_test.dart` asserts the updated checkbox semantics and retry haptics. Existing Tasks/Habits tests were preserved.

Verification actually run on 23 December 2026:

- `flutter test test/core/widgets/lockin_components_test.dart test/features/today/presentation/today_screen_test.dart test/features/tasks/presentation/tasks_screen_test.dart test/features/habits/presentation/habits_screen_test.dart`: 47 passed, 0 failed (components 8, Today 11, Tasks 14, Habits 14).
- `flutter analyze lib/core/widgets/lockin_components.dart lib/features/today/presentation/today_screen.dart lib/features/today/presentation/widgets/top_three_picker_sheet.dart lib/features/tasks/presentation/tasks_screen.dart lib/features/tasks/presentation/task_form_screen.dart lib/features/habits/presentation/habits_screen.dart lib/features/habits/presentation/habit_form_screen.dart test/core/widgets/lockin_components_test.dart test/features/today/presentation/today_screen_test.dart`: No issues found.
- Full `flutter analyze` / `flutter test` were not rerun in Module 1.11; the Module 1.8 baseline remains 88 pre-existing analyzer issues and 104 passed, 1 pre-existing migration failure.

Remaining Module 1.11 limitations: no golden/screenshot tests or device/emulator/visual inspection were performed; 320px/200% and expanded-width behaviour are covered by widget tests only; haptic call types and single-trigger behaviour are verified through a mocked platform channel, not real device feel; legacy `EmptyState` and `CategoryPicker`, and remaining feature screens (Stats, Settings, Weekly Review, Focus, auth, Profile, Calendar, Focus apps, More Tools, Study Hub, Money Manager, Accountability) remain on the legacy implementation; the pre-existing migration test failure and 88 analyzer issues remain.

### Status at Module 1.12 (verified 23 December 2026)

Module 1.12 migrated the Statistics screen to the Quiet Ledger while preserving every existing capability, route, provider, repository, data record, calculation, and business rule:

- `lib/features/stats/presentation/stats_screen.dart` uses `LockinPage` (data width, measured navigation clearance) with the editorial `Stats` header; a horizontal 48px-tap-lane period segmented control and preserved en-dash date range; a 2/4-column hairline-separated metric grid with 1/2-column fallback at >=1.5x text scale and 320px; quiet gamification metadata (`Level ... · ... XP earned · ... achievements unlocked`) with a 2px ink-on-surfaceMuted rule; flat `chartPrimary` bar charts for Focus, task, and habit trends with `bodyS` labels, text summaries, per-bar tooltips/semantics, and `No activity in this period.` empty copy; a 5-level neutral 12-month heatmap with active-day summary, keyed legend, per-cell date/count semantics, tap snackbar and haptic, and horizontal scroll lane; 720-capped observations with functional icon colours; flat 72px Smart Calendar and Weekly review link rows; a local `LockinSkeleton` loading state; and the shared `LockinEmptyState` error/retry state (`Statistics could not load` / `Try loading your statistics again.` / `Retry`). Decorative "Performance analytics" / "Deterministic insights" copy, cards, gradients, the FAB, and passive chart animations were removed.
- Focus trend and bucket recency now use the injected `clockProvider` instead of a widget-local `DateTime.now()`.
- `test/features/stats/presentation/stats_screen_test.dart` adds 10 focused widget tests covering light/dark themes and focus trend/observations, period switches and date ranges, loading skeleton, error/retry haptics, zero/empty states, heatmap/period/disabled haptics, navigation haptics/destinations, 320px/200% text, and metric-grid/width responsiveness.

Verification actually run on 23 December 2026:

- `flutter test test/features/stats/presentation/stats_screen_test.dart`: 10 passed, 0 failed.
- `flutter analyze lib/features/stats/presentation/stats_screen.dart test/features/stats/presentation/stats_screen_test.dart`: No issues found.
- `dart format lib/features/stats/presentation/stats_screen.dart test/features/stats/presentation/stats_screen_test.dart`: 0 changed.
- Full `flutter analyze` / `flutter test` were not rerun in Module 1.12; the Module 1.8 baseline remains 88 pre-existing analyzer issues and 104 passed, 1 pre-existing `daily_top_three_migration_test.dart` migration failure. Separately, `flutter test test/widget_test.dart` was observed failing at line 89 because it still expects the old `AppBar` title for migrated Tasks/Habits/Statistics; that stale shell test predates this module and was left untouched (update it in a shell/test cleanup or later module).

Remaining Module 1.12 limitations: no golden/screenshot tests or device/emulator/visual inspection were performed; 320px/200% and expanded-width behaviour are covered by widget tests only; haptic call types and single-trigger behaviour are verified through a mocked platform channel, not real device feel; legacy `EmptyState`/`CategoryPicker` and remaining feature screens (Settings, Weekly Review, Focus, auth, Profile, Calendar, Focus apps, More Tools, Study Hub, Money Manager, Accountability) remain on the legacy implementation; the pre-existing migration test failure, stale `widget_test.dart`, and 88 analyzer issues remain.

### Status at Module 1.13 (verified 24 December 2026)

Module 1.13 is a diagnostic/runtime-recovery and build-stability module, not a feature-screen migration. It preserves every feature, route, provider, Drift schema version (12), repository, offline behaviour, and business rule, and adds no dependencies, backend providers, or schema changes. Full root causes, commands, and emulator observations are recorded in [`../../testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md`](../../testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md).

- **Startup red screen:** `cloudSyncStatusProvider` resolved `cloudSyncServiceProvider`, whose constructor eagerly referenced `FirebaseFirestore.instance` and `FirebaseAnalytics.instance`. When Firebase was unavailable, failed, or configuration-required, guest/local startup threw `ProviderException` with `[core/no-app] No Firebase App '[DEFAULT]' has been created`. `CloudSyncStatusController` now watches `firebaseStatusProvider` and stays in guest status unless `firebaseStatusProvider.isConnected && auth.isAuthenticated`; `syncNow()` checks the same gate; `CloudSyncService` resolves Firestore/Analytics lazily only when sync runs; subscription fields reset after dispose.
- **Shell navigation layout:** during emulator verification the bottom navigation expanded to the full bounded height offered by `Scaffold.bottomNavigationBar`, collapsing the body to zero height and centering the bar vertically. `AppShell` now uses `Center(heightFactor: 1, ...)` so the bar shrink-wraps its content; `test/widget_test.dart` asserts navigation-bottom placement and positive `TodayScreen` height.
- **Database migration:** `_createFocusIndex()` and money/savings index creation now use `IF NOT EXISTS`; the schema-12 currency-column upgrade is restricted to `from >= 11 && from < 12` so tables created during a `from < 11` upgrade are not altered again. `test/core/database/daily_top_three_migration_test.dart` now simulates a genuine version-1 schema and verifies existing task/completion data survives and all upgraded tables/columns/indexes exist.
- **Stale widget test:** `test/widget_test.dart` now verifies the migrated `LockinPage` header titles for Tasks, Habits, and Stats, the Settings `AppBar`, all five tabs, navigation geometry, and the real full-app startup path with `firebaseStatusProvider` at `configurationRequired` and no cloud-sync override.
- Verification actually run (24 December 2026): focused cloud-sync/widget/migration run 5/5 passed; focused widget/Today/page/Tasks/Habits run after the shell layout fix 50/50 passed; full `flutter test` **145/145 passed**; focused `flutter analyze` clean on all changed files; `dart format --set-exit-if-changed` 0 changed; full `flutter analyze` **69 pre-existing issues** (1 error in `admin/test/widget_test.dart` `MyApp`, 5 warnings, 63 info) outside changed files; `flutter build apk --debug` succeeded; debug APK installed and launched on a cold-booted headless `Pixel_4` Android 17 emulator and Today/Tasks/Habits/Stats/Settings were inspected via `uiautomator` hierarchy/screenshots and bottom-tab taps with no `FATAL EXCEPTION`, `ProviderException`, `core/no-app`, or unhandled Flutter exceptions in logcat.

Remaining Module 1.13 limitations: physical-device verification, notifications, haptic feel, Focus app-blocking, live Firebase auth/Firestore/Storage/Analytics, release signing, and store checks remain unverified; a real schema-11 copy has not been exercised through the 11→12 migration path; full `flutter analyze` is still non-clean due to the 69 pre-existing issues; remaining feature screens still use the legacy UI.

### Status at Module 1.14 (verified 24 December 2026)

Module 1.14 migrated only the Settings screen and Settings-only widgets to the Quiet Ledger while preserving every existing setting, route, provider, repository, SharedPreferences key, Firebase-unavailable guest behaviour, and Drift schema version (12). It added no dependencies, backend/monetization work, schema changes, or changes to other feature screens.

- **Files:** `lib/features/settings/presentation/settings_screen.dart` (migrated screen), new `lib/features/settings/presentation/widgets/settings_row.dart` (Settings-only group/label/divider/row/toggle primitives), new `test/features/settings/presentation/settings_screen_test.dart` (10 focused widget tests), and `test/widget_test.dart` (Settings `LockinPage` header assertion updated; startup/geometry coverage preserved).
- **Verification actually run (24 December 2026):** focused Settings test 10/10; Settings + `widget_test.dart` 11/11; full `flutter test` **155 passed, 0 failed**; focused `flutter analyze` clean on changed files; `dart format` 0 changed on changed files; full `flutter analyze` **69 pre-existing issues** (1 error in `admin/test/widget_test.dart` `MyApp`, 5 warnings, 63 info) with no issues in the changed files. `flutter build apk --debug` succeeded. Headless `Pixel_4` Android 17 emulator verification: Settings rendered all rows; Profile, More Tools, Accountability groups, Log in, and Sign up routes opened and returned; theme selection persisted `light` then restored `system`; haptics and reduce-motion toggles persisted; setting Android animator scale to 0 showed Reduce motion on/disabled, and restoring it re-enabled the switch. An initial fresh-boot launch after install hit an Android ANR dialog (`Input dispatching timed out ... FocusEvent`, emulator load 54, debug app 108% CPU) after Today rendered; force-stop/relaunch on the idle emulator passed all Settings checks with no ANR or `FATAL EXCEPTION`/`ProviderException`/`core/no-app`/Flutter exceptions in logcat.

Remaining Module 1.14 limitations: no physical-device or golden/screenshot tests; haptics verified via mocked platform channel only; fresh-boot debug-launch ANR observation not root-caused (investigate release/JIT-free startup); schema 11→12 real-copy check still pending; full `flutter analyze` still non-clean at 69 pre-existing issues; remaining feature screens still use legacy UI.

### Environment note

The project owner currently has no physical Android device attached; automated analysis and tests are the default local verification. A local Android emulator AVD (`Pixel_4`) is available for headless cold-boot verification using `-no-snapshot` (see `docs/testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md`). Emulator checks do not replace physical-device, notification, haptic-feel, Focus-blocking, live-Firebase, or release checks; do not claim device verification unless it was actually performed.

## 6. Risks

| Risk | Impact | Mitigation |
| --- | --- | --- |
| Global theme change affects every screen at once | High visual regression risk | Phase 1 changes tokens only; migrate screens in phases with goldens |
| Removing cards reduces grouping clarity | Content may feel unstructured | Use section spacing, hairlines, and group headers deliberately |
| Serif display type feels too literary | Could weaken the productivity feel | Limit Newsreader to page titles and reflective moments; keep UI Archivo |
| Font bundling increases app size | Larger download | Subset fonts to Latin; bundle only 3 weights per family |
| Flattening the bottom navigation changes muscle memory | Brief user confusion | Keep the same five tabs, order, icons, and labels; change visual treatment only |
| Monochrome reduces state clarity | Users may miss status | Pair every state with icon/text; use functional colour consistently |
| Existing tests assert old copy or colours | Test failures during migration | Update tests intentionally with each phase; add token/golden tests |
| Feature breadth makes the migration long | Inconsistent interim UI | Migrate the daily loop first; secondary tools follow the same patterns |
| Border-only dark hierarchy disappears on low-quality displays | Poor separation | Use 1px borders on every bounded surface; test on real hardware |
| Platform assets remain old | Brand mismatch at launch | Audit and update in Phase 6 |

## 7. Open decisions

These are intentionally deferred; they do not block Modules 1.1–1.4.

1. **Font licensing and bundling.** Confirm that Archivo and Newsreader (OFL) are acceptable and bundle static weights. If not, choose another open-source pairing with the same roles.
2. **Tablet navigation.** Keep the bottom bar for now (max width 720 centered on medium/expanded). A navigation rail is a later navigation module, not part of this visual direction or Module 1.4.
3. **FAB retirement.** Recommended: remove the five FABs and use app-bar create actions. Module 1.4 records the FAB as retired in the target design; any consideration of a flat bottom-anchored action for thumb reach remains a later decision.
4. **Today progress treatment.** Recommended: a text value + 2px rule, not a circular ring or panel. The ring is reserved for Focus.
5. **Auth surface.** Recommended: no panel; the form sits on canvas (max width 400). A single surface is allowed only if the form needs separation on tablets.
6. **Gamification prominence.** Recommended: quiet metadata in Today and a small count in Stats. Do not remove XP or achievements.
7. **Category colour.** Recommended: keep the palette and selection UI, but render only a 6px dot in rows.
8. **App icon.** Recommended: monochrome wordmark or monogram; decide in Phase 6.
9. **Calendar day-cell width at 320px.** The 7-column month grid gives cells of about 40 logical px at 320px width (280 content width / 7), below the 48px target width. Module 1.4 records 40×48 as the documented minimum exception with 1px hairlines and no adjacent interactive controls within 8px. Revisit if device validation shows missed taps; do not shrink the cell height or add horizontal page scroll for the grid.
10. **Live Firebase authentication (known/deferred, Module 1.25).** Live Firebase login does not work. It is recorded as known/deferred because Firebase is being replaced; Module 1.25 did not investigate or fix it.
11. **Exact Android alarms (unresolved decision, Module 1.25).** Reminder delivery measured 2m50.6s late on the emulator at the end of the Android `inexactAllowWhileIdle` window. Adding `SCHEDULE_EXACT_ALARM`/`USE_EXACT_ALARM` permissions or exact-alarm scheduling requires explicit owner approval; no manifest or exact-alarm change was made. Decide whether to accept/document the delay, approve exact alarms with fallback, or adjust reminder expectation copy.

## 8. What must not change

- No database schema, Drift table, converter, or migration changes.
- No repository contract or business-rule changes.
- No Riverpod provider or state-management changes beyond visual selectors.
- No route path, route name, or navigation-structure changes.
- No removal of features: reminders, focus blocking, categories, priorities, gamification, calendar, profile, Study Hub, Money Manager, accountability, cloud sync, weekly review.
- No changes to notification scheduling, focus session persistence, or offline-first behaviour.
- No new runtime dependencies for fonts; bundle assets locally.
- No `DateTime.now()` in data/domain code; the `Clock` abstraction remains.
- No changes to earlier modules without explicitly calling them out before implementation.

## 9. Sign-off checklist for the next UI module

- [ ] The design tokens are implemented and tested.
- [ ] The page scaffold and navigation are migrated.
- [x] The daily loop (Today, Tasks, Habits) is migrated (Modules 1.8-1.10).
- [x] Statistics is migrated (Module 1.12).
- [x] Settings is migrated (Module 1.14).
- [ ] Light and dark mode pass contrast checks.
- [ ] 320px width and 200% text scale pass.
- [ ] `flutter analyze` and `flutter test` pass.
- [ ] No raw hex, arbitrary radius, gradient, or shadow was added to feature code.
- [ ] Every existing feature still works.
- [ ] The migration is documented in the module implementation notes.
