# Runtime recovery and Android verification (Module 1.13)

Status: **Confirmed/implemented and verified on 24 December 2026** on branch `lockin-2.0` with the uncommitted Module 1.1-1.13 work. This note records the Module 1.13 runtime recovery root causes, fixes, commands, results, and device/emulator status. It is the troubleshooting reference for guest-mode startup, the shell navigation layout, migration test failures, and local Android verification.

## 1. Scope

Module 1.13 is a diagnostic/recovery module, not a feature-screen migration. It preserves every feature, route, provider, Drift schema version (12), repository, offline behaviour, and business rule, and adds no dependencies, backend providers, or schema changes.

## 2. Root causes and fixes

### 2.1 Startup red screen when Firebase is unavailable

**Symptom:** App startup threw:

```text
ProviderException: Tried to use a provider that is in error state.
[core/no-app] No Firebase App '[DEFAULT]' has been created - call Firebase.initializeApp()
```

The stack passed through `LockinApp.build` -> `CloudSyncStatusController.build` -> `cloudSyncServiceProvider` -> `CloudSyncService`, where `FirebaseFirestore.instance` and `FirebaseAnalytics.instance` were resolved eagerly. This broke guest/local startup whenever Firebase initialization failed, was skipped, or reported `configurationRequired`.

**Fix (`lib/core/firebase/cloud_sync_service.dart`):**

- `CloudSyncStatusController.build()` watches `firebaseStatusProvider` and returns `CloudSyncStatus.guest` unless `firebase.isConnected && auth.isAuthenticated`. It no longer watches `cloudSyncServiceProvider` in guest/local mode.
- `syncNow()` checks `firebaseStatusProvider.isConnected` before resolving the cloud service and syncing.
- `CloudSyncService` no longer takes Firebase instances in its constructor; `firestore` and `analytics` are `late final` properties resolved only when cloud sync actually runs.
- Subscription fields are reset after disposal so rebuilding the controller re-subscribes cleanly.

**Regression coverage:** `test/widget_test.dart` builds the full `LockinApp` with `firebaseStatusProvider.overrideWithValue(const FirebaseStatus.configurationRequired())` and no cloud-sync override, then navigates all five tabs without a Firebase exception.

### 2.2 Navigation bar consumed the Scaffold body on Android

**Symptom found during emulator verification:** After the Firebase startup fix the app launched without exceptions and the bottom bar reacted to taps, but screen content was blank and the five-tab bar rendered vertically centered. The emulator UI hierarchy showed only the navigation buttons at `y=1019..1195` on the 1080x2280 display and the tab screen had zero height.

**Cause:** `Scaffold` lays out `bottomNavigationBar` with a bounded maximum height. The shell's `SafeArea` -> `Center` -> `ConstrainedBox` -> `NavigationBar` chain let `Center` expand to that full bounded height, so the bottom bar consumed the viewport and left the body with zero height.

**Fix (`lib/features/shell/presentation/app_shell.dart`):**

- Use `Center(heightFactor: 1, ...)` inside the navigation `SafeArea` so the bar shrink-wraps its measured height while remaining horizontally centered.
- `test/widget_test.dart` now asserts the navigation bar sits in the lower half of the shell, its bottom stays within the shell, and `TodayScreen` has positive height (in addition to checking screen types, `LockinPage` header titles for Tasks/Habits/Stats, and the Settings `AppBar`).

After the fix the emulator hierarchy showed content at `[0,220][1080,2038]` and navigation buttons at `[0,2038][216,2214]`, `[216,2038][432,2214]`, etc.

### 2.3 Migration test failures and latent upgrade crash

**Symptoms:** `test/core/database/daily_top_three_migration_test.dart` failed with duplicate `focus_single_active` index creation, and the simulated version-1 schema only dropped `daily_top_three`, leaving post-v1 columns/tables in place.

**Fixes (`lib/core/database/app_database.dart`):**

- `_createFocusIndex()` (and the money/savings index statements) now use `CREATE UNIQUE INDEX IF NOT EXISTS` / `CREATE INDEX IF NOT EXISTS`, making index creation idempotent.
- The schema 12 money-table currency-column upgrade now runs only for `from >= 11 && from < 12`. Previously `from < 12` tried to add `currency_code` to tables that the `from < 11` upgrade had just created from current table definitions already containing that column, which would crash a genuine <=10 -> 12 upgrade.
- No table, column type, schema version, or data semantics changed.

**Test update (`test/core/database/daily_top_three_migration_test.dart`):**

- Simulates an actual version-1 database: drops all post-v1 tables (`daily_top_three`, `reminders`, `focus_sessions`, `weekly_reviews`, `weekly_priorities`, `xp_events`, `achievements`, `challenge_completions`, accountability, reading, money tables), recreates `commitments` without the post-v1 `planned_start_minutes`/`planned_duration_minutes` columns, restores its indexes, and sets `PRAGMA user_version = 1`.
- Verifies the pre-upgrade task title and completion date survive, `daily_top_three` exists and is empty, `commitments` gains the planned columns, `money_transactions` has `currency_code`, and `focus_sessions` has `focus_single_active`.

**Limitation:** a real schema-11 database copy has still not been exercised through the 11 -> 12 path; the new test covers the genuine version-1 -> current path. Test migration 11 -> 12 on a schema-11 copy before release.

### 2.4 Stale navigation widget test

`test/widget_test.dart` still expected the old per-screen `AppBar` titles for Tasks/Habits and used a cloud-sync workaround that hid the startup path. It now verifies the actual screen widgets, the `LockinPage.header.title` values (`Tasks`, `Habits`, `Stats`), the Settings `AppBar`, navigation geometry, and the real full-app Firebase-unavailable startup path. It still overrides `sharedPreferencesProvider`, `appDatabaseProvider`, `clockProvider`, and `firebaseStatusProvider` appropriately for a widget test.

## 3. Verification commands and actual results

Run from the repository root on Windows PowerShell.

### 3.1 Flutter tests and analysis

```powershell
flutter test test/core/firebase/cloud_sync_test.dart test/widget_test.dart test/core/database/daily_top_three_migration_test.dart
# 5 passed, 0 failed

flutter test test/widget_test.dart test/features/today/presentation/today_screen_test.dart test/core/widgets/lockin_page_test.dart test/features/tasks/presentation/tasks_screen_test.dart test/features/habits/presentation/habits_screen_test.dart
# 50 passed, 0 failed (after the shell layout fix)

flutter test
# 145 passed, 0 failed (final state)

flutter analyze lib/core/firebase/cloud_sync_service.dart lib/core/database/app_database.dart test/widget_test.dart test/core/database/daily_top_three_migration_test.dart
# No issues found.

flutter analyze lib/features/shell/presentation/app_shell.dart test/widget_test.dart
# No issues found.

dart format --output=none --set-exit-if-changed lib/core/firebase/cloud_sync_service.dart lib/core/database/app_database.dart lib/features/shell/presentation/app_shell.dart test/widget_test.dart test/core/database/daily_top_three_migration_test.dart
# 5 files checked, 0 changed

flutter analyze
# 69 pre-existing issues outside the Module 1.13 files: 1 error, 5 warnings, 63 info.
# The error is the pre-existing Admin counter test reference to `MyApp` in admin/test/widget_test.dart.
```

The full analyzer remains non-clean because of pre-existing issues in legacy screens, Admin tests, and generated/legacy code outside this module. Do not treat the full analyzer as clean; the changed Module 1.13 files analyze with no issues.

### 3.2 Android debug APK

```powershell
flutter build apk --debug
# Built build\app\outputs\flutter-apk\app-debug.apk
```

### 3.3 Android emulator verification

An existing AVD `Pixel_4` (Android 17 / API 37, x86_64) was used. Launching through `flutter emulators --launch Pixel_4` initially left the emulator `offline` while loading its saved snapshot. A cold headless boot worked:

```powershell
& "$env:LOCALAPPDATA\Android\sdk\emulator\emulator.exe" -avd Pixel_4 -no-snapshot -no-boot-anim -no-window -gpu swiftshader_indirect -no-audio
adb -s emulator-5554 shell getprop sys.boot_completed
# 1

adb -s emulator-5554 install -r build\app\outputs\flutter-apk\app-debug.apk
adb -s emulator-5554 shell am start -n com.lockin.lockin/.MainActivity
adb -s emulator-5554 shell uiautomator dump /sdcard/window.xml
adb -s emulator-5554 shell screencap -p /sdcard/lockin.png
adb -s emulator-5554 pull /sdcard/lockin.png
```

Tapping the verified bottom-navigation coordinates (1080x2280 display) exercised all tabs:

- **Today:** header/date/status, quiet XP rule, Top 3, Habits, Tasks sections, and empty copy rendered.
- **Tasks:** migrated header, sort/create actions, `Open` / `Completed` / `All` filters, category lane, and empty state rendered.
- **Habits:** migrated header, `All` / `Due today` / `Completed today` filters, and empty state rendered.
- **Stats:** `Stats` header, period selector/date range, metric grid, Observations, and bottom navigation rendered.
- **Settings:** `Settings` title, local/cloud sync and Firebase foundation cards rendered; the emulator with the checked-in configuration reported `Firebase initialized successfully.`

Logcat showed no `FATAL EXCEPTION`, `ProviderException`, `core/no-app`, or unhandled Flutter exceptions during startup or tab navigation. Settings displayed `Guest data stays local.` for sync status.

## 4. Device status and remaining manual checks

- **Verified:** debug APK built; installed and launched on a headless `Pixel_4` Android 17 emulator; five-tab navigation and the Today/Tasks/Habits/Stats/Settings screens inspected via UI hierarchy and screenshots; no startup or navigation exceptions in logcat.
- **Not yet verified:** any physical Android device (including the owner's TECNO KM6), notifications, haptics feel, Focus accessibility/app-blocking, live Firebase auth/sign-up/sign-in, Firestore/Storage/Analytics network behaviour, release signing, and Play Console requirements.
- **Remaining debt:** full `flutter analyze` still reports 69 pre-existing issues; migration 11 -> 12 still needs a real schema-11 copy check; remaining unmigrated feature screens still use the legacy blue/cyan UI per the design docs.
