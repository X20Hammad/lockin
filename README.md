# Lockin

Lockin is an offline-first Flutter productivity and focus app for Android and iOS, with a separate Flutter Web admin application in `admin/`. It combines tasks, recurring habits with streaks, a daily Top 3, focus sessions (including Android Focus app blocking), reminders, stats and heatmap, weekly review, calendar, profile, gamification, accountability, Study Hub (Open Library), and a local Money Manager. Cloud authentication and synchronization use Firebase behind local-first boundaries.

## Project structure

- `lib/core/` contains shared domain types, Drift storage, routing, themes, Firebase services, and providers.
- `lib/features/` contains accountability, auth, calendar, categories, focus, gamification, habits, money manager, more tools, profile, reminders, settings, shell, stats, Study Hub, tasks, Today, and weekly review features.
- `admin/` is the separate Admin Flutter Web application.
- `test/` and `admin/test/` contain automated tests.
- `docs/` holds the Lockin 2.0 design system, project context handoff, setup guide, historical implementation notes, testing reports, and roadmap.

## Documentation

- [Documentation index](docs/README.md)
- [Lockin 2.0 project context](docs/LOCKIN_2_0_PROJECT_CONTEXT.md)
- [Lockin 2.0 design direction](docs/design_system/README.md)
- [Firebase setup](docs/setup/FIREBASE_SETUP.md)
- [Runtime recovery and Android verification](docs/testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md)
- [Admin app README](admin/README.md)

## Local development

Install Flutter and the platform tooling for the device you plan to use, then run from the repository root:

```sh
flutter pub get
flutter run
```

For the separate Admin Web app:

```sh
cd admin
flutter pub get
flutter run -d chrome
```

The local Drift database is named `lockin`. Schema changes must use additive migrations and regenerate `lib/core/database/app_database.g.dart` with build_runner.

Notifications require OS permission. Android release signing must be configured with a release keystore before publishing. Firebase initialization is configuration-aware; the mobile app remains usable in guest/local mode and Admin keeps its demo fallback when Firebase is unavailable. Firebase configuration files and rules are described in the [Firebase setup guide](docs/setup/FIREBASE_SETUP.md).

## Android Focus app blocking

On Android, Focus can block apps selected from the device's launchable-app list. The list and icons come from `PackageManager` launcher queries; Lockin excludes itself, home launchers, Settings handlers, dialers, emergency handlers, and apps that provide Accessibility services. The manifest uses narrow `<queries>` intent filters and does not request `QUERY_ALL_PACKAGES`.

Blocking uses a user-enabled `AccessibilityService` that observes only foreground window/package-change events. It does not retrieve the window hierarchy, read screen content, or record app history. A native accessibility overlay covers a selected app only while the persisted Focus timer is running. Pausing clears the native blocking state; resuming restores it. Ending early from the overlay immediately clears blocking and asks Lockin to persist the session as finished in Drift when the app returns to the foreground. If Android prevents the service from bringing Lockin forward, the pending end is saved and processed the next time Lockin opens; selected apps are unblocked immediately.

Users must first accept the separate in-app disclosure, then manually enable **Lockin Focus app blocking** in Android's Accessibility settings. They can disable the service there at any time or withdraw consent in Lockin. Without the service enabled, selected apps cannot be blocked. This feature is not available on iOS.

Lockin is not an accessibility tool and does not declare `isAccessibilityTool=true`. Before Google Play distribution, complete the Play Console AccessibilityService declaration, provide the requested demonstration video showing the in-app disclosure/consent and blocking flow, and ensure the privacy policy and Data safety answers accurately describe the on-device foreground package processing and app-selection feature. Review the current [Google Play AccessibilityService policy](https://support.google.com/googleplay/android-developer/answer/10964491) before submission.
