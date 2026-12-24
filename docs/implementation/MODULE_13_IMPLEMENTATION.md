# Module 13 Implementation

## Scope

Module 13 replaces the Admin Users placeholder with a responsive demo User Management directory and detail page.

No real backend, Firebase, external API, or mobile database is used.

## Features

- Search by demo name, email, or user ID.
- Filter by account status and role.
- Sort by name, registration date, and last activity.
- Clear filters.
- Responsive desktop table and mobile cards.
- Dedicated `/users/:id` detail route.
- Demo status and role mutations.
- Simulated password reset.
- Confirmed demo-user deletion.
- Prevention of modifying the signed-in demo administrator.
- Permission-based action visibility.

## Architecture

- `domain/demo_user.dart`: demo users, statuses, roles, sorting, and activity.
- `domain/user_repository.dart`: replaceable user repository contract.
- `data/demo_user_repository.dart`: deterministic in-memory mutations for the current session.
- `application/user_providers.dart`: query state and filtered/detail providers.
- `domain/user_actions.dart`: centralized action permission and signed-in-admin rules.
- `presentation/users_screen.dart`: directory and responsive list/table.
- `presentation/user_detail_screen.dart`: responsive profile/detail page.

## Demo behavior

The repository resets to deterministic seed data when a new repository instance is created. Changes remain consistent until app session/provider recreation. The signed-in demo admin is `ADM-2001`; status, role, reset, and delete actions are hidden for that account.

## Limitations

- Mutations are not persisted across full app restarts.
- Password reset is only simulated.
- Role/status changes are local demo operations.
- User detail values are fictional.
- Real authorization and deletion must be implemented by a trusted future backend.

## Verification

The following Admin commands are required:

```powershell
dart format lib test
flutter analyze
flutter test
flutter build web
```

Actual verification:

- `dart format lib test`: passed.
- `flutter analyze`: passed with no issues.
- `flutter test`: passed, 20 tests.
- `flutter build web`: passed; output created at `admin/build/web`.
