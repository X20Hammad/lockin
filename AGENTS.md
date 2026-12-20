# AGENTS.md: Lockin

## Product
Lockin is a Flutter app (Android and iOS) that merges a to-do list and a habit tracker. Its purpose is self-improvement: helping the user "lock in", meaning stay focused and consistent so they can make meaningful changes in their life. The tone is serious, clean and motivating, never childish.

Tasks (one-off) and habits (recurring) are both "commitments". They share one data model (title, schedule, status, dated completion history) and are rendered differently. They can link to each other later (a habit generating a daily task, tasks rolling up into a bigger item).

Planned features, built across modules: tasks, habits with streaks and a grace day, a daily Top 3, a focus timer tied to a task, heatmap and stats, a weekly review, per-item local reminders. The app is offline-first. Cloud sync is optional and comes much later.

## Tech rules
- Flutter (latest stable), null-safe Dart, Material 3, dark mode supported from day one.
- State management: Riverpod (plain Notifier/NotifierProvider; no riverpod_generator).
- Navigation: go_router with StatefulShellRoute.indexedStack.
- Local database: Drift (SQLite), arriving in Module 2. build_runner is used only for Drift. No freezed, no json_serializable.
- Settings persistence: shared_preferences.
- Add dependencies with `flutter pub add`, never by hand-editing versions.
- Completions are stored as dated records, never as a counter on the commitment.
- Day-level facts use a CalendarDate value type (stored as "yyyy-MM-dd" text), never DateTime. Real instants are stored in UTC.
- IDs are text UUIDs. Enums are stored as text. Never rename or remove an enum value without a migration.
- Never call DateTime.now() in data or domain code; use the Clock abstraction.

## Project structure (after Modules 1 through 11)
```
lib/
  main.dart                 loads SharedPreferences, runs app in ProviderScope with override
  app.dart                  MaterialApp.router, light/dark themes, title "Lockin"
  core/
    constants/              app_constants.dart (spacing 4/8/12/16/24/32, radii 8/12/16/24)
    theme/                  app_theme.dart, app_colors.dart, app_text_styles.dart
    router/                 app_router.dart, route_names.dart
    providers/              shared_preferences_provider.dart, clock_provider.dart,
                            database_providers.dart, today_provider.dart
    widgets/                empty_state.dart
    utils/                  date_labels.dart
    database/               Drift schema, tables (categories, commitments, completions,
                            daily_top_three, reminders, focus_sessions, weekly_reviews,
                            weekly_priorities), converters,
                            generated database
    domain/                 shared entities, recurrence, repositories, clock
    data/                   Drift repositories and row mappers
  features/
    today/
      application/          today_providers.dart
      data/                 drift_daily_top_three_repository.dart
      domain/               daily_top_three_item.dart, daily_top_three_repository.dart
      presentation/         today_screen.dart, widgets/top_three_picker_sheet.dart
    categories/
      application/          categories_providers.dart
      presentation/         category_picker.dart, category_editor_sheet.dart
    tasks/
      domain/               task_item.dart, task_query.dart, task_repository.dart,
                            task_grouping.dart
      data/                 drift_task_repository.dart
      application/          tasks_providers.dart, task_form_controller.dart
      presentation/         tasks_screen.dart, task_form_screen.dart, widgets/
    habits/
      application/          habits_providers.dart, habit_form_controller.dart,
                            habit_streak_controller.dart
      data/                 drift_habit_repository.dart
      domain/               habit_item.dart, habit_query.dart, habit_repository.dart,
                            habit_schedule.dart, habit_streak.dart
      presentation/         habits_screen.dart, habit_form_screen.dart, widgets/
    reminders/
      application/           reminder_providers.dart
      data/                  drift_reminder_repository.dart, local_notification_service.dart
      domain/                reminder.dart, reminder_repository.dart
    focus/
      application/           focus_providers.dart, focus_controller.dart
      data/                  drift_focus_repository.dart
      domain/                focus_session.dart, focus_timer.dart, focus_repository.dart
      presentation/          focus_screen.dart, widgets/
    stats/
      application/          stats_providers.dart
      domain/               stats_period.dart, stats_snapshot.dart, stats_calculator.dart
      presentation/         stats_screen.dart
    weekly_review/
      application/          weekly_review_providers.dart
      data/                 drift_weekly_review_repository.dart
      domain/               weekly_review.dart, weekly_review_repository.dart,
                            weekly_review_stats.dart
      presentation/         weekly_review_screen.dart
    settings/
      data/                 theme_mode_repository.dart
      application/          theme_mode_controller.dart
      presentation/         settings_screen.dart
    shell/presentation/     app_shell.dart (bottom NavigationBar)
test/
  widget_test.dart
  features/settings/data/theme_mode_repository_test.dart
  core/                     Module 2 date/database tests and Module 3 label tests
  features/tasks/           repository and grouping tests
```
Navigation: five tabs in this order: Today, Tasks, Habits, Stats, Settings. Routes: /today (initial), /tasks, /habits, /stats, /settings, with full-screen /focus and /weekly-review routes outside the shell. Route constants are in route_names.dart. The router is exposed through a Riverpod provider. Nested routes (e.g. /tasks/new) must be addable without restructuring.

Stats derive from the existing commitment and completion repositories. Activity counts each completed task record and each fully completed, scheduled habit day once. Weekly review text and next-week priorities are stored locally; weekly activity and focus summaries are derived from completion and completed focus session records.

Modules 8–9 add no package dependencies. The daily trends and activity heatmap use lightweight Material widgets.

Focus sessions preserve a task-title snapshot so their history stays descriptive after a linked task is deleted. Schema version 7 adds and backfills this field without replacing existing records. Android notification scheduling uses the plugin's required Java API desugaring setup; release signing still requires a local release keystore.

Settings currently has one working feature: a System/Light/Dark theme selector, persisted through shared_preferences and loaded before the first frame (no theme flash), plus an About tile.

The shared Material 3 theme defines a midnight navy/deep blue dark palette and an icy blue light palette with electric blue primary and cyan secondary accents. Reusable Lockin panels and section headings establish hierarchy across screens. The five-tab shell uses an animated blue-cyan selection surface; focus progress is animated from the persisted timestamp-derived timer state. Short transitions honor reduced-motion preferences.

Feature folders follow `data/`, `domain/`, `presentation/` (plus `application/` where needed). Shared cross-feature code lives in `lib/core`.

## Code rules
- One-line comment at the top of every file explaining its purpose; brief doc comments on public classes.
- const constructors wherever possible. No business logic inside widgets.
- No hardcoded colors, sizes or strings that belong in constants or the theme.
- Small, single-purpose files. No print statements. No TODOs that hide missing logic; if something is deferred to a later module, say so in a short comment.
- Lints: flutter_lints plus prefer_const_constructors, prefer_const_literals_to_create_immutables, avoid_print, always_declare_return_types, prefer_final_locals. Generated *.g.dart files are excluded from analysis but committed to git.

## How to work
- Work on one module at a time. Only build what the current module prompt asks for. Do not start the next module.
- Do not rewrite or break earlier modules. If a change to earlier code is needed, say so explicitly before making it.
- If a request is ambiguous, ask before assuming.
- Edit files directly in the repo. Do not paste full file contents into your reply; list the files you created or changed.
- Before finishing a module, run `flutter analyze` and `flutter test` and fix everything until both are clean. If a command cannot run in this environment, say so and say why; do not claim it passed.
- Environment: Windows with PowerShell. The user cannot currently run the app on a device or emulator (no Android Studio), so verification is by `flutter analyze` and `flutter test` only.
- When a module is finished, update the Module status section below and note any decisions you made that were not specified.

## Module status
| Module | Description | Status |
| --- | --- | --- |
| 1 | Foundation: theme, navigation shell, settings | Done |
| 2 | Data layer: database, commitment model, repositories | Done |
| 3 | Tasks | Done |
| 4 | Habits and streaks (with grace day) | Done |
| 5 | Today screen and daily Top 3 | Done |
| 6 | Notifications and reminders | Done |
| 7 | Focus mode | Done |
| 8 | Stats and heatmap | Done |
| 9 | Weekly review | Done |
| 10 | Polish and release prep | Done |
| 11 | UI/UX redesign | Done |
| 12 | Functionality audit and bug fixes | Done |
| 13 | Notification audit and repair | Done |
| 15 | Android app selection and Focus blocking | Implemented; physical-device validation pending |

Module 12 decisions: archiving a task removes its active Daily Top 3 selections and disables its reminder while retaining task and completion history. Weekly habit consistency credits at most the configured times-per-week quota, while raw completed habit days remain available in totals and activity history. Scheduled reminders are explicitly unsupported on web; Android and iOS scheduling remains enabled.

Module 13 decisions (notification audit): the primary delivery blocker was a type mismatch introduced with the enum-backed schema — reminder scheduling compared the generated `CommitmentRow.type`/`recurrenceType` enum fields against stored text (`CommitmentType.task.name`, `'daily'`), which is always false, so no task or habit reminder ever reached the plugin; those comparisons now use enum constants (the same defect in Daily Top 3 normalization was fixed alongside it). Reminders keep using inexact allow-while-idle alarms, so no exact-alarm permission is needed on Android 14+; the lock-in reminder channel stays at default importance with sound and vibration enabled and public lock-screen visibility (channel importance cannot be raised after first creation). Internal diagnostics go through NotificationLog and appear in logcat under `lockin/notifications`. A denied notification permission surfaces a SnackBar with an "Open settings" action wherever a reminder is enabled, plus a one-time startup notice when reminders exist while notifications are blocked. The pending-schedule cap rose from 60 to 300 and now raises a user-facing ValidationException instead of an uncaught StateError. Restoration refreshes enabled reminders first, then sweeps stale schedules instead of cancelling everything up front. If the IANA timezone lookup fails, scheduling falls back to the device's current UTC offset rather than plain UTC. Physical-device delivery (TECNO KM6) remains to be verified by the owner.

Overall project status: Modules 1 through 13 and 15 are implemented. Module 15 physical-device testing, Android release signing, and Play Console declaration remain before store submission.

The Module 11 visual system was subsequently refined into Lockin's blue/cyan command-center identity without adding routes, features, dependencies, or database changes.

Module 15 decisions: Android app discovery uses launcher, home, dialer, emergency, Settings, and Accessibility-service intent queries; no broad package visibility permission is requested. Lockin excludes itself, home/Settings/phone/emergency/system UI packages, and apps exposing Accessibility services. The manually enabled AccessibilityService listens only for foreground window/package changes, with window-content retrieval disabled; a native accessibility overlay blocks selected packages only while the persisted timer is running. Pausing opens selected apps. Native overlay early-end immediately disables blocking and leaves a pending request for Flutter to finish the existing Drift session when Lockin returns to the foreground. iOS remains unsupported. Lockin does not claim to be an accessibility tool; Play Console declaration, accurate disclosure, and demonstration video are required before Google Play release. Physical-device enforcement and background-activity behavior remain to be verified.

