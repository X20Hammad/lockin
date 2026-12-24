# Module 20 Implementation

## Scope

Module 20 adds the first authenticated Firestore integration boundary while preserving Drift as the offline source of truth.

No guest data is uploaded automatically. No Drift migration or destructive database change was introduced.

## Mobile

### Profile integration

Authenticated profile saves can write a minimal profile document to:

- `users/{uid}`
- `profile.displayName`
- `profile.username`
- `profile.bio`
- `email`
- `createdAt`
- `updatedAt`

Image paths and private profile images remain local for this module. Storage is not used.

### Task and habit synchronization

Authenticated sync:

- Pushes all local commitments to `users/{uid}/commitments/{commitmentId}`.
- Pulls remote commitments and only replaces local records when remote `updatedAt` is newer.
- Pushes local completions to `users/{uid}/completions/{completionId}`.
- Pulls valid remote completions and merges them with local Drift data.
- Preserves task/habit IDs, recurrence fields, dates, counts, statuses, and timestamps.
- Prevents duplicate records through stable commitment/completion document IDs.
- Runs on authenticated app startup and connectivity recovery.

Drift remains authoritative for local UI operations. Guest mode never enters the sync provider.

Known limitation:

- Hard deletes and remote delete tombstones are not yet synchronized. Deletions are preserved locally, and archive/status changes sync through the commitment record. Safe deletion synchronization is deferred to a later conflict/tombstone phase.

## Connectivity and status

The app watches connectivity and exposes:

- Local guest mode.
- Offline with local preservation.
- Syncing.
- Synced.
- Temporary sync error.

Settings shows the current Firebase and local/cloud-sync status.

## Firestore Rules

`firestore.rules` now provides:

- Owner read/write access to `users/{uid}` and owned subcollections.
- Admin read access through trusted custom claims.
- Denied writes for client-supplied `admin`, `role`, or `adminRole` fields on the root user document.
- Denied access outside supported user/Admin paths.

Rules require deployment and need Firebase Console custom-claim provisioning for real Admin access.

## Admin

The Admin application keeps demo authentication and demo data fallback unchanged.

It now includes:

- A trusted Firebase custom-claim access check.
- A read-only real Firestore user/profile provider.
- A clear unavailable/authorized/denied status in the Users route.

No client-selected role grants Admin access. The dashboard and unsupported metrics remain demo/unavailable and are not represented as real data.

## Analytics

A privacy-safe `lockin_cloud_sync` Analytics event logs only a generic success result. It does not log account identifiers, titles, notes, passwords, or personal content.

## Manual setup

1. Deploy rules:

```powershell
firebase deploy --only firestore:rules
```

2. Create Firebase Auth users for testing.

3. Provision trusted custom claims through a server-side Firebase Admin SDK process:

```text
admin: true
```

or:

```text
adminRole: superAdmin
```

Client-side claims must never be used as a security shortcut.

4. Real Admin users can then sign into a future Firebase-backed Admin auth path and read real `users` documents according to rules.

## Verification

Use:

```powershell
cd admin
flutter analyze
flutter test

cd ..
flutter analyze lib/core/firebase lib/features/profile lib/features/auth lib/app.dart
flutter test test/core/firebase/cloud_sync_test.dart test/features/auth test/core/firebase/firebase_status_test.dart
flutter build apk --debug
```

No live Firestore credentials, emulator, or authorized test accounts were used in this environment.

Actual verification results:

- Mobile targeted analysis: passed with no issues.
- Mobile focused sync/auth tests: 17 passed.
- Mobile debug APK: passed.
- Admin analysis: passed with no issues.
- Admin full test suite: 61 passed.
- Admin Web build: passed.
- Live Firestore read/write and custom-claim Admin access were not exercised.
