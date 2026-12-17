# Lockin Admin

The Lockin Admin app is a separate Flutter Web application for future administrative tooling. It does not share the mobile app's navigation and does not contain Firebase or real backend integration.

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
