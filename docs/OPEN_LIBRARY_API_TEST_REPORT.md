# Open Library API Test Report

## External API Inventory

The confirmed external API is Open Library:

- Host: `openlibrary.org`
- Search endpoint: `https://openlibrary.org/search.json?q={query}`
- Work endpoint: `https://openlibrary.org/works/{work-key}.json`
- Cover endpoint: `https://covers.openlibrary.org/b/id/{cover-id}-M.jpg`

No second external API was found or added. Money Manager is a local database feature.

## Android Request Configuration

The app already declares `android.permission.INTERNET`. No network-security config blocks cleartext HTTP; the Open Library endpoints use HTTPS.

## Original Failure

The original service was constructing the Search API URI correctly through `Uri.https` and using a 15-second timeout, so the generic "internet connection" text was not a reliable diagnosis.

The definite code defect was exception classification: HTTP status, timeout, malformed JSON, unexpected structures, and client/network failures were mostly collapsed into a generic reachability message. This could make a successful but parse/status-related failure appear as an internet problem.

The live development environment could not confirm a service/network root cause because a real smoke request timed out after 20 seconds. Therefore no specific live-server or network-certificate root cause is claimed.

## Fix

The Study Hub service now:

- Validates and bounds page and limit values.
- Uses safely encoded `Uri.https` query parameters.
- Sends JSON Accept and a plain application User-Agent header.
- Applies a configurable 15-second timeout.
- Categorizes HTTP 400, 404, 429, 500+, timeout, network, malformed JSON, and unexpected response failures.
- Safely handles missing authors, subjects, publication year, cover, ISBN, key, and title fields.
- Records endpoint host, duration, status code, result count, and failure category.
- Provides retry support in the Study Hub discovery UI.

## Automated Tests

File: `test/features/study_hub/open_library_service_test.dart`

Verified with 13 mocked tests:

- Successful response and mapped book fields.
- Empty results.
- Malformed JSON.
- Unexpected structure.
- HTTP 400, 404, 429, and 500.
- Timeout.
- Network exception.
- Missing fields and cover.
- Query encoding and pagination bounds.
- Diagnostics output.

## Live Smoke Test

On 2026-12-17, `curl.exe --max-time 20 https://openlibrary.org/search.json?q=atomic%20habits...` timed out with HTTP status `000`, 0 bytes, and 20.016 seconds elapsed.

Live success and JSON mapping could not be verified in this environment.

## Android Device Verification

No Android device/emulator verification was possible in this environment. On a connected device, run:

```powershell
flutter run
```

Open Study Hub, search for `atomic habits`, and verify results, retry behavior, no cover, missing metadata, and pagination.

## Mobile Verification

- Focused Open Library tests: 13/13 passed.
- Mobile debug APK: passed; `build/app/outputs/flutter-apk/app-debug.apk` created.
- `flutter analyze`: 58 existing/info-level findings remained across unrelated project areas; no result was claimed clean.
- Full `flutter test`: 50 tests passed and 2 existing failures remained:
  - duplicate `focus_single_active` index in migration setup.
  - widget test expected a `NavigationBar` not present in the current app.

No Drift schema or migration was changed for this module.
