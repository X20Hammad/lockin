# Firebase Setup for Lockin

## Prerequisites

Create or select one Firebase project for both Lockin applications. Register:

- One Android app for package `com.lockin.lockin`.
- One Web app for the separate Admin application.

The Web app and Android app belong to the same Firebase project.

Do not create credentials in source code. Do not commit service-account private keys.

## Install FlutterFire CLI

```powershell
dart pub global activate flutterfire_cli
flutterfire --version
firebase login
```

Install the Firebase CLI separately if `firebase` is not available.

## Configure the Mobile Android App

From the repository root:

```powershell
flutterfire configure --project=<your-project-id> --platforms=android
```

Choose or create the Android app for package `com.lockin.lockin`.

This normally creates `lib/firebase_options.dart` and `android/app/google-services.json`, and can update Android Gradle plugins.

After configuration, update `lib/main.dart` to use generated options:

```dart
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

The corresponding startup helper in `lib/core/firebase/firebase_status.dart` should call `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)`.

## Configure the Admin Web App

From `admin/`:

```powershell
flutterfire configure --project=<your-project-id> --platforms=web
```

Choose or create the Web app for Lockin Admin.

This normally creates `admin/lib/firebase_options.dart` and updates Web configuration metadata.

Update `admin/lib/main.dart` to use:

```dart
import 'firebase_options.dart';

await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);
```

The corresponding helper in `admin/lib/core/firebase/firebase_status.dart` should pass `DefaultFirebaseOptions.currentPlatform`.

## Firebase Console Services

Enable only the services required by future modules:

1. Authentication
2. Cloud Firestore
3. Firebase Analytics
4. Firebase Storage

For this foundation module, do not enable unrestricted public access.

## Deploy Deny-All Rules

From the repository root:

```powershell
firebase use --add
firebase deploy --only firestore:rules,storage
```

The repository currently includes:

- `firestore.rules`: deny all reads and writes.
- `storage.rules`: deny all reads and writes.

Later modules must replace these deny-all rules with explicit owner and trusted-admin rules.

## Verify Initialization

Mobile:

```powershell
cd C:\Users\User\Desktop\Lockin\Lockin
flutter run
```

Open Settings and confirm the Firebase foundation card reports a live connected status rather than configuration required or failed.

**Guest/local startup safety (Module 1.13):** the app must start and remain usable without Firebase configured, even when `Firebase.initializeApp` fails or reports `configurationRequired`. Do not eagerly resolve `FirebaseAuth`, `FirebaseFirestore`, `FirebaseAnalytics`, or `FirebaseStorage` instances during widget/provider construction or guest/local startup. `CloudSyncStatusController` and its sync actions check `firebaseStatusProvider.isConnected` (and authentication status) before touching cloud-sync code, and `CloudSyncService` resolves Firestore/Analytics lazily only when sync executes. A startup failure with `[core/no-app] No Firebase App '[DEFAULT]' has been created` in `cloudSyncStatusProvider` means this boundary regressed; see [`docs/testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md`](../testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md#21-startup-red-screen-when-firebase-is-unavailable).

Admin:

```powershell
cd C:\Users\User\Desktop\Lockin\Lockin\admin
flutter run -d chrome
```

Open Admin Settings and confirm Firebase initialization status.

No live Firebase connection is verified until a real project configuration and initialized app are available.

## Firebase Readiness

The following backend boundaries are prepared:

- Authentication replacement point: `AdminAuthRepository` and mobile auth controller/repository boundaries.
- Firestore candidates: users, profiles, tasks, habits, completions, focus sessions, challenges, content, reports, feedback, audit logs.
- Storage candidates: profile images and future permitted public assets.
- Analytics candidates: auth and meaningful product events.
- Server-side requirements: verified Admin claims and privileged mutations must not rely only on client role checks.
