# Module 19 Implementation

## Authentication Architecture

Module 19 replaces the mobile local auth placeholder with a Firebase Email/Password repository behind the existing `AuthRepository` interface.

The Firebase repository:

- Observes `FirebaseAuth.authStateChanges()`.
- Restores Firebase sessions on app restart.
- Creates, signs in, signs out, resets passwords, sends verification emails, and reloads verification status.
- Maps common Firebase Auth failures to safe user-facing messages.
- Never stores passwords or ID tokens in SharedPreferences.

The existing `AuthController`, Riverpod provider, GoRouter architecture, and guest preference remain in place.

## Signup and Login

- Signup validates email, password, and confirmation.
- Firebase account creation uses Email/Password.
- Signup sends email verification immediately.
- Login validates input and maps duplicate, weak-password, invalid-credential, disabled-account, and network errors.
- Verified users enter the normal app.
- Unverified users are sent to an email-verification screen.

No public signup action grants roles or administrator privileges.

## Email Verification

The verification screen supports:

- Resend verification email.
- Reload Firebase verification status.
- Continue in local/guest mode.
- Logout.

The verification route redirects verified users to Today and guests to Login.

## Password Reset

Password reset calls Firebase Auth. The UI returns a neutral success message and does not reveal account existence.

## Guest Mode and Local Data

Guest mode remains available. Firebase sign-out and guest selection return to guest mode without deleting Drift/SQLite records or migrating guest data. No cloud synchronization or guest-data merge was implemented.

## Configuration

Preflight verification found:

- Firebase project ID: `lockin-82fc0`.
- Android package: `com.lockin.lockin`.
- `lib/firebase_options.dart` exists and contains the Android app configuration.
- `android/app/google-services.json` exists and matches the project/package/app ID.
- Android Gradle plugin configuration contains the Google services plugin.
- Mobile startup now initializes Firebase using `DefaultFirebaseOptions.currentPlatform`.

No live signup/login was performed. No authorized test credentials were supplied and no account was created.

## Tests

Added mock-repository authentication tests for:

- Initial guest state.
- Login success and failure.
- Signup success and failure.
- Logout and guest preservation.
- Password reset.
- Email verification and resend state.
- Auth-state stream updates.
- Verification-route behavior.
- Firebase status states.

Focused auth and Firebase tests passed. Study Hub API regressions passed.

The full mobile suite was attempted but the environment produced Dart OOM and also retained the pre-existing migration-index failure. The migration issue and widget expectation issue from earlier baseline verification remain unrelated to authentication.

## Build and Analyzer

- Targeted authentication and startup analysis: passed with no issues.
- Focused authentication, Firebase status, and Study Hub tests: 27 passed.
- Debug APK build: passed after lowering the Gradle JVM heap from 8 GB to 2 GB.
- APK: `build/app/outputs/flutter-apk/app-debug.apk`.

No Admin project files were modified for Module 19.
