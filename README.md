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
