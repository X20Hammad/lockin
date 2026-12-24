# Lockin Admin

The Lockin Admin app is a separate Flutter Web application for administrative tooling. It does not share the mobile app's navigation. Admin screens currently use local deterministic demo data and explicit local demo authentication; the app includes the Firebase foundation and a trusted custom-claim read-only Firestore users provider, but it is not yet backed by real Admin sign-in, full Firestore data, or server-side privileged operations.

## Install and run

```powershell
cd admin
flutter pub get
flutter run -d chrome
```

## Demo authentication

This Module 11 implementation uses explicit local demo authentication. It is not secure production authentication.

- Default email: `superadmin@lockin.local`
- Demo password: `demo123`
- Email containing `admin` gets the Admin role.
- Email containing `moderator` gets the Moderator role.
- Email containing `support` gets the Support role.

Use role-specific demo emails to inspect permission behavior. Log out to clear the local demo session.

## Routes

- `/dashboard`
- `/users`
- `/content`
- `/challenges`
- `/reports`
- `/analytics`
- `/monitoring`
- `/settings`
- `/login`
- `/unauthorized`

## Architecture

```text
admin/lib/
  app.dart
  main.dart
  core/
    firebase/
    providers/
    router/
    theme/
    widgets/
  features/
    auth/
    dashboard/
    users/
    content/
    challenges/
    reports/
    analytics/
    monitoring/
    settings/
    shell/
```

UI, domain models, repository interfaces, and demo implementations are separated.

## Future replacement

The `AdminAuthRepository` interface can be implemented with Firebase Authentication later. Route and permission checks are UI guards only; trusted server or backend authorization will be required for real security.

## Module 13 demo users

The Users route provides a fictional, deterministic demo directory with search, filters, sorting, detail pages, status/role mutations, simulated password reset, and confirmed deletion. Mutations remain local to the current app session and are not real account operations.

## Module 14 demo content and challenges

The Content route manages fictional announcements, tips, study resources, and motivational messages. It supports search, filters, sorting, create/edit/preview, status changes, confirmation before deletion, and optional scheduled-publication metadata (not actual scheduling).

The Challenges route manages fictional daily, weekly, and custom challenges with search, filters, sorting, create/edit, detail views, status changes, duplication, archive, and confirmed deletion. Date range, duration, and XP are validated; the summary counts and participant values are fictional.

Both routes use replaceable repositories and Riverpod providers. Existing role permissions gate route access and management actions. All mutations are local to the current app session. Scheduling metadata, XP rewards, participant counts, and content delivery are simulated only; these client-side permissions are not production security.

## Dashboard demo data

Module 12 uses a deterministic in-memory demo repository. Dashboard ranges, metrics, charts, feature usage, activity categories, and system statuses change only when the selected range or filter changes.

All dashboard values are fictional sample data and are not real platform statistics.

## Module 15 demo reports and feedback

The Reports route contains separate Reports and Feedback tabs using deterministic fictional records.

- Reports support search, status/priority/category filters, sorting, summary metrics, assignment, status and priority updates, internal notes, confirmation, and audit timelines.
- Feedback supports search, category/status/sort filters, rating summaries, status updates, internal notes, and demo detail views.

Super Admin, Admin, and Moderator roles can manage demo records. Support can view records but cannot mutate them. Internal notes remain private demo fields. No real moderation, notification, account, or content action occurs.

## Module 16 demo analytics and monitoring

The Analytics route provides four deterministic date ranges, platform metrics, trend comparisons, feature activity, moderation distributions, feedback ratings, content activity, and challenge status charts.

The Monitoring route provides clearly simulated service statuses, refresh timestamps, events, incident history, and administrative activity filters. It does not claim real infrastructure health or uptime.

## Module 20 Firebase foundation

The mobile app now has authenticated Firestore profile and task/habit synchronization boundaries. Drift remains local-first, guest data stays local, and conflict resolution prefers newer `updatedAt` records.

The Admin Users route includes a trusted custom-claim check and a read-only Firestore profile provider. It remains a demo Admin app until Firebase-backed Admin authentication and server-provisioned claims are implemented. No demo role grants trusted Admin access.

## Firebase foundation

The Admin app includes Firebase Core, Firestore, Authentication, Analytics, and Storage dependencies plus startup status reporting. Firebase initialization remains configuration-aware and does not claim a live connection when credentials are missing. Live Firebase authentication, Firestore reads, and custom-claim access have not been verified with authorized accounts in this environment.

Current demo authentication is unchanged. See [Firebase setup](../docs/setup/FIREBASE_SETUP.md), [Module 18 implementation notes](../docs/implementation/MODULE_18_IMPLEMENTATION.md), and [Module 20 implementation notes](../docs/implementation/MODULE_20_IMPLEMENTATION.md) for FlutterFire registration, rules, and current integration boundaries. See the [documentation index](../docs/README.md) for all project docs.
