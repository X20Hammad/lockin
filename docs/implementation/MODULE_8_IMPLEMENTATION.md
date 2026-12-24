# Module 8 Implementation

## Scope

Module 8 adds the Open Library Study Hub and an offline personal Money Manager to the existing Lockin application. It does not add Firebase, cloud synchronization, banking connections, or payment services.

## Study Hub

### Open Library

Open Library is a public catalog of books and library metadata. It was selected because it provides a documented public search API and cover image service without requiring an API key for basic discovery.

- API documentation: https://openlibrary.org/developers/api
- Search API documentation: https://openlibrary.org/dev/docs/api/search
- Cover documentation: https://openlibrary.org/dev/docs/api/covers
- Works endpoint reference: https://openlibrary.org/developers/api

Open Library is a REST API: Flutter sends an HTTP URL, receives JSON, and maps selected fields into typed Dart models. REST responses are not trusted as complete; every optional field is handled as nullable or omitted.

### Endpoints used

- Search: `https://openlibrary.org/search.json`
- Work details: `https://openlibrary.org/works/{workKey}.json`
- Cover: `https://covers.openlibrary.org/b/id/{coverId}-{size}.jpg`

Example search request:

```text
https://openlibrary.org/search.json?q=computer%20science&page=1&limit=20&fields=key,title,author_name,first_publish_year,subject,cover_i,isbn
```

Example work request:

```text
https://openlibrary.org/works/OL45804W.json
```

Example search JSON:

```json
{
  "numFound": 1,
  "docs": [
    {
      "key": "/works/OL45804W",
      "title": "Example title",
      "author_name": ["Example author"],
      "first_publish_year": 2000,
      "subject": ["Computers"],
      "cover_i": 12345,
      "isbn": ["9780000000000"]
    }
  ]
}
```

Relevant fields:

- `key`: stable Open Library work identifier.
- `title`: book title.
- `author_name`: author names.
- `first_publish_year`: earliest returned publication year.
- `subject`: topics for display.
- `cover_i`: cover image identifier.
- `isbn`: ISBN candidates.
- `description`: work description, where available.
- `subjects`: detailed work subjects.
- `numFound`: total search result count.

### Implementation flow

`OpenLibraryService` sends time-limited HTTP GET requests, verifies status codes, decodes JSON, and converts documents into `OpenLibraryBook`. It returns typed exceptions for HTTP, JSON, response, and connection failures.

The service is registered through Riverpod and disposed with the provider. The Study Hub UI does not make direct network calls.

Search supports title, author, and subject text through the public `q` parameter. Results are paged with `page` and `limit`. A result key set prevents duplicate work records while loading more pages. The screen keeps an in-memory cache keyed by normalized query text.

The work-details sheet requests `/works/{key}.json`, when available. Missing descriptions, ISBNs, publication years, subjects, and covers are omitted or represented by unavailable states.

Cover URLs are generated only for a valid `cover_i` value. Missing or failed images render a designed book icon.

### Saved library and offline behavior

The Drift `reading_books` table stores work key, title, authors, subjects, cover information, status, progress, notes, completion timestamp, and Open Library reference. The work key is the primary key, preventing duplicate saves.

Saved books are read from Drift and remain available offline. API search requires an internet connection.

Reading statuses are:

- Want to Read
- Currently Reading
- Completed

The UI supports page-progress and total-page updates, personal notes, status changes, removal, and a monthly reading target.

Reading goals are stored in `reading_goals` by period key. Completed books in the current month are counted only from saved books whose status is `completed` and whose completion timestamp belongs to that month.

### API limitations

Open Library availability, result completeness, rate limits, cover availability, and descriptions vary. Some fields may be missing. This implementation does not cache API responses or book details to disk beyond the saved library; in-memory search caching lasts only while the Study Hub screen/provider remains alive.

## Money Manager

An external financial API is unnecessary because Lockin never connects to a bank or account. All transactions are user-entered.

### Storage

Amounts are stored as integer minor units. PKR is displayed with a 100-minor-unit rupee conversion; a historical transaction does not change when the display preference changes.

Drift tables:

- `money_transactions`: income/expense type, integer amount, category, calendar date, description, timestamps.
- `money_budgets`: month key and integer expense limit.
- `savings_goals`: title, target, optional target date and description.
- `savings_contributions`: goal foreign key, integer amount, date, note and timestamp.

Transaction and contribution IDs are UUIDs. Contributions cascade when their savings goal is deleted.

### Calculations

Totals are derived from all stored transactions:

- Income: sum of `income` amount fields.
- Expenses: sum of `expense` amount fields.
- Balance: income minus expenses.
- Monthly expenses: sum of expense records for the selected calendar month.
- Category totals: expense sums grouped by category.

Monthly budget usage is `monthly expenses / monthly limit`. Usage below 80 percent is on track, 80–100 percent is a warning, and greater than 100 percent is exceeded.

Savings progress is the sum of persisted contributions for one goal divided by that goal's target.

### Currency handling

The default currency is PKR. Users can select PKR, USD, EUR, GBP, or INR. The preference is persisted in SharedPreferences. The numeric transaction values are unchanged. The application does not convert currency or use exchange rates. This module treats every historical amount as belonging to the currently selected base-currency preference; it does not claim multi-currency accounting.

The UI shows contribution and target amounts in the selected display code, but no historical amount is rewritten.

### Privacy

Money data stays in the local Drift database and is not uploaded or logged. The app does not request banking credentials or connect to accounts.

## Overall architecture

```text
UI
  -> Riverpod provider/controller
  -> Study service or Drift repository
  -> Open Library REST API or local SQLite database

Study search:
  TextField -> OpenLibraryService -> parsed models -> Study Hub UI

Saved library:
  UI -> StudyHubRepository -> Drift reading_books/reading_goals

Money:
  UI -> MoneyManagerRepository -> Drift money_transactions/budgets/savings
```

## Dependencies added

- `http`: documented REST HTTP client for Open Library.
- `url_launcher`: opening the corresponding Open Library record in the system browser.

No Firebase, charting, AI, finance, or synchronization dependency was added.

## Database migration

Schema version increased from 10 to 11.

Added tables:

- `reading_books`
- `reading_goals`
- `money_transactions`
- `money_budgets`
- `savings_goals`
- `savings_contributions`

Existing tables and data are preserved. New indexes support money dates and savings contributions. Drift generated code was regenerated with `build_runner`.

## Navigation

The existing five bottom-navigation tabs are unchanged.

**Settings → More Tools** opens:

- Study Hub
- Money Manager

## Created and modified files

### Study Hub

- `lib/features/study_hub/domain/open_library_models.dart`: typed search/book API models.
- `lib/features/study_hub/data/open_library_service.dart`: HTTP search and work-detail client.
- `lib/features/study_hub/domain/saved_book.dart`: local reading-library model.
- `lib/features/study_hub/data/study_hub_repository.dart`: Drift saved-book and reading-goal repository.
- `lib/features/study_hub/presentation/study_hub_screen.dart`: discovery, details, library, progress, and goal UI.

### Money Manager

- `lib/features/money_manager/domain/money_models.dart`: transactions, budgets, savings goals and contributions.
- `lib/features/money_manager/data/money_manager_repository.dart`: Drift finance repository and integer-unit calculations.
- `lib/features/money_manager/presentation/money_manager_screen.dart`: dashboard, CRUD, filters, budget, and savings UI.

### Shared integration

- `lib/features/more_tools/presentation/more_tools_screen.dart`: More Tools entry screen.
- `lib/core/router/route_names.dart`: new route identifiers and paths.
- `lib/core/router/app_router.dart`: new route declarations.
- `lib/features/settings/presentation/settings_screen.dart`: More Tools settings entry.
- `android/app/src/main/AndroidManifest.xml`: Internet permission for Open Library.
- `pubspec.yaml` and `pubspec.lock`: `http` and `url_launcher` dependencies.

### Database

- `lib/core/database/tables/reading_books.dart`
- `lib/core/database/tables/reading_goals.dart`
- `lib/core/database/tables/money_transactions.dart`
- `lib/core/database/tables/money_budgets.dart`
- `lib/core/database/tables/savings_goals.dart`
- `lib/core/database/tables/savings_contributions.dart`
- `lib/core/database/app_database.dart`
- `lib/core/database/app_database.g.dart`

## Manual testing

### Study Hub

1. Open Settings → More Tools → Study Hub.
2. Search a title, author, and subject.
3. Confirm loading, empty, failure, and retry behavior.
4. Load the next page and confirm a result is not duplicated.
5. Open a result and verify missing fields are handled safely.
6. Save a book, change its status, update pages and notes, and remove it.
7. Set a monthly reading goal and verify progress.
8. Close and reopen the app and verify saved books remain offline.

### Money Manager

1. Open Settings → More Tools → Money Manager.
2. Add income and expense transactions.
3. Edit and delete a transaction.
4. Search and filter by type and category.
5. Set a monthly expense budget and verify remaining, warning, and exceeded states.
6. Create, edit, and delete a savings goal.
7. Add several contributions and verify progress and history.
8. Change the currency and verify amounts are not converted.
9. Restart the app and verify database persistence.

### Integration

Verify the existing task, habit, Focus, notifications, Android app-blocking, calendar, gamification, and Settings flows remain usable. The Android manifest now declares Internet access for Open Library only.

## Known limitations

- Open Library search and work detail behavior were not verified against live network data in this implementation session.
- Search caching is in memory only and is cleared when the screen/provider lifecycle ends.
- The implementation does not download or store copyrighted book content.
- The money UI parses displayed decimal input and stores rounded hundredths as integer minor units.
- Savings goals are manual targets, not inferred account balances.
- Currency changes are display preferences only and do not represent exchange-rate conversion.
- No custom expense categories, automated bank sync, or transaction attachments are included.
- No API response disk cache is implemented.
- Device network/API verification is required on the user's phone.

## Future Firebase considerations

Future synchronization may require user-owned remote records, synchronization metadata, conflict resolution, and security rules. Saved books, reading goals, transactions, budgets, savings goals, and contributions should remain in Drift as an offline source of truth. No Firebase dependency or configuration was added in this module.
