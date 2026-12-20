# Lockin

Lockin is an offline-first Flutter app for managing tasks, recurring habits, daily priorities, focus sessions, reminders, and weekly reflection.

## Project structure

- `lib/core/` contains shared domain types, Drift storage, routing, themes, and providers.
- `lib/features/` contains the task, habit, Today, reminder, focus, stats, weekly review, and settings features.
- `android/` and `ios/` contain the native app configuration.

## Local development

Install Flutter and the platform tooling for the device you plan to use, then run:

```sh
flutter pub get
flutter run
```

The local Drift database is named `lockin`. Schema changes must use additive migrations and regenerate `lib/core/database/app_database.g.dart` with build_runner.

Notifications require OS permission. Android release signing must be configured with a release keystore before publishing.

## Android Focus app blocking

On Android, Focus can block apps selected from the device's launchable-app list. The list and icons come from `PackageManager` launcher queries; Lockin excludes itself, home launchers, Settings handlers, dialers, emergency handlers, and apps that provide Accessibility services. The manifest uses narrow `<queries>` intent filters and does not request `QUERY_ALL_PACKAGES`.

Blocking uses a user-enabled `AccessibilityService` that observes only foreground window/package-change events. It does not retrieve the window hierarchy, read screen content, or record app history. A native accessibility overlay covers a selected app only while the persisted Focus timer is running. Pausing clears the native blocking state; resuming restores it. Ending early from the overlay immediately clears blocking and asks Lockin to persist the session as finished in Drift when the app returns to the foreground. If Android prevents the service from bringing Lockin forward, the pending end is saved and processed the next time Lockin opens; selected apps are unblocked immediately.

Users must first accept the separate in-app disclosure, then manually enable **Lockin Focus app blocking** in Android's Accessibility settings. They can disable the service there at any time or withdraw consent in Lockin. Without the service enabled, selected apps cannot be blocked. This feature is not available on iOS.

Lockin is not an accessibility tool and does not declare `isAccessibilityTool=true`. Before Google Play distribution, complete the Play Console AccessibilityService declaration, provide the requested demonstration video showing the in-app disclosure/consent and blocking flow, and ensure the privacy policy and Data safety answers accurately describe the on-device foreground package processing and app-selection feature. Review the current [Google Play AccessibilityService policy](https://support.google.com/googleplay/android-developer/answer/10964491) before submission.
