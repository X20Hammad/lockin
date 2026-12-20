# Module 15 Implementation

## Scope

Module 15 replaces the Admin Reports placeholder with deterministic demo moderation and feedback management. It does not connect Firebase, APIs, real users, notifications, or mobile application data.

## Reports Management

The Reports tab provides:

- Search by report ID, title, category, reporting user, and reported identity.
- Category, priority, status, and sort filters.
- Total, open, under-review, and resolved summary metrics.
- Report detail dialogs with internal notes and administrative history timelines.
- Moderator assignment and reassignment.
- Priority and status updates.
- Internal notes that are not displayed as user-facing messages.
- Confirmation before resolve or dismiss operations.

## Feedback Management

The Feedback tab provides:

- Search and category/status/sort filters.
- Total, average rating, suggestion, and recurring-pattern summaries.
- Feedback detail dialogs.
- Status updates and internal notes.
- A clearly labeled demo status for Implemented feedback; this does not claim a real mobile-app change.

## Architecture

Separate report and feedback feature folders contain domain models, repository contracts, deterministic in-memory repositories, and Riverpod providers/controllers.

The report repository validates required notes and enforces demo management permission at mutation boundaries. It records moderator assignment, priority, status, and note changes in a deterministic audit timeline.

The feedback repository enforces the same centralized moderation permission model for status and note mutations.

## Permissions

The existing `reviewReports` permission controls route access.

- Super Admin: can view and manage reports and feedback.
- Admin: can view and manage reports and feedback.
- Moderator: can view and manage reports and feedback.
- Support: can view the route and records but cannot mutate them.

The Super Admin and Admin roles continue to use the existing `AdminUser` and `AdminPermission` model. The signed-in demo administrator is protected from report actions targeting `ADM-2001` or `demo-local-admin`.

These checks are demo application authorization only and are not production security.

## Limitations

- All records and mutations exist only for the current app session.
- Reports and feedback do not represent real submissions or moderation decisions.
- Internal notes are local demo data only.
- No real content removal, account suspension, notifications, or mobile-app changes occur.
- Recurring suggestions are represented by deterministic demo summary logic.
- Browser layout and interaction behavior require manual verification.

## Verification

Commands run inside `admin/`:

```powershell
dart format lib test
flutter analyze
flutter test
flutter build web
```

Results:

- `dart format lib test`: passed.
- `flutter analyze`: passed with no issues.
- `flutter test`: passed all 47 tests.
- `flutter build web`: passed; output generated at `admin/build/web`.

No dependencies were added. No mobile app files or previous Modules 11–14 implementations were modified by Module 15.
