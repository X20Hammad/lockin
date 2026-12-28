# Lockin 2.0: Master Plan

Revised 2026-12-27 after the owner's review. This file replaces the old module list (the old 1.27 to 1.33 modules are dropped or merged below). Keep it in `docs/` and tell agents to read it together with `AGENTS.md`.

Legend: **Effort** S (small), M (normal), L (large). **Risk** Low, Med, High. **Model tier**: use your strongest available model for High-risk modules and review their diffs; cheaper models are fine for Low.

---

## 0. The plan in one paragraph

Lockin 2.0 is a **local-only upgrade of v1.0**, shipped as a GitHub release. It removes Firebase, login and the admin app, adds **JSON backup and restore** and **exact reminders**, and gets a new look: **Inter type, bento layouts, one consistent shape and spacing system, a liquid-glass floating tab pill and top bar, and satisfying haptics**. Supabase, ads, Play Store and iOS are all **version 3.0**.

---

## 1. Locked decisions

| # | Decision | Notes |
|---|---|---|
| 1 | v2.0 is local-only | No accounts, no cloud, no login or signup. |
| 2 | Supabase moves to v3.0 | Not touched in v2.0. |
| 3 | Ads move to v3.0 | No ad SDK in v2.0. |
| 4 | No iOS in v2.0 | App blocking can't work on iOS, so it is off the plan. |
| 5 | v2.0 ships on GitHub Releases | Same as v1.0. No Play Store yet. |
| 6 | v2.0 is an upgrade of v1.0 | Same package name; it should install over v1.0 (see section 10.1 on signing). |
| 7 | Firebase, auth and the admin app are removed together | One module (1.28). The old plan of keeping login for a while was dropped because it would leave screens talking to nothing. |
| 8 | Four tabs | Today, Tools, Stats, You (section 3.2). |
| 9 | The four tabs live in a floating liquid-glass pill | The pill is the tab bar. |
| 10 | Profile moves to a left drawer | Opened by a three-lines button, top left. Edge-swipe opening is disabled. |
| 11 | Swipe left/right between tabs is dropped | It conflicts with swipe-to-delete, horizontal lists and the Android Back gesture. |
| 12 | Glass is a "cheap fake" made as good as possible | Blur + tint + edge highlight; shaders only if they stay smooth (module 1.34). |
| 13 | Font is Inter | Bundled in the app, not fetched at runtime. |
| 14 | Haptics: heavy but satisfying | Still a defined map, not random buzzing (section 3.6). |
| 15 | Icons: replace the current set with a good one; no animated icons for now | Animated icons are a later nice-to-have. |
| 16 | Backup format: `.json`, no password | A password may come later. |
| 17 | Reminders use exact alarms | Module 1.33. |
| 18 | "Storage" means optimisation and smoothness | Not shrinking the app. Size is not a goal, but feature value should justify it. |
| 19 | Copy: "Your data is stored on this device." | Replaces "synced", because nothing syncs. |
| 20 | Admin app is deleted entirely | Module 1.28. |

---

## 2. Release strategy

**v2.0 (this plan).** Local-only. Publish to GitHub Releases as `app-release.apk` with a checksum and release notes, like v1.0.

**v3.0 (later, separate plan).** Supabase backend, ads and consent, Play Store release, production-readiness and a full security pass. See section 8.

Between them, nothing in v2.0 should block v3.0: all data keeps stable text IDs (UUIDs) and `updated_at` style fields where they already exist, so sync can be added later.

---

## 3. Target design (the "v2 design language")

### 3.1 Principles

1. **Calm content, glass chrome.** Content areas stay quiet and readable. Liquid glass is used only on chrome: the floating tab pill, the top bar, and sheets. It is not used on lists or text blocks.
2. **Bento for overviews, lists for lists.** Bento tiles are for Today's overview, Stats and the Tools launcher. Tasks, Habits, transactions and settings stay as clean rows.
3. **One of everything.** One font (Inter), one radius family, one spacing scale, one haptic map, one icon set.
4. **Satisfying by default.** Strong haptics and smooth motion, but every effect has a reason and a place in the map.
5. **Still accessible.** Glass never reduces contrast below 4.5:1 for text, "Reduce transparency" and "Reduce motion" settings exist, 48px tap targets stay, and layouts survive 200% text and 320px width.

This amends the old Quiet Ledger rules (no gradients, no shadows, no glow): the new rules allow glass sheens and a floating-pill shadow on chrome, and an optional ambient backdrop (decided in 1.34/1.35). Everything else from the old rules still applies unless the v2 spec says otherwise.

### 3.2 The four tabs

| Tab | Contents |
|---|---|
| **Today** | Large collapsing "Lockin" title. A bento overview (Top 3, progress, streaks, XP, Focus quick-start), then a three-way segment: **Today** (agenda), **Tasks** (all tasks with filters), **Habits** (all habits). Create and edit open as full-screen routes. |
| **Tools** | A bento launcher: Focus, Calendar, Study Hub, Money Manager, Accountability. (Study Hub is the feature that uses the network.) |
| **Stats** | Summary tiles, heatmap, observations, and the link to Weekly Review. |
| **You** | Grouped settings, **Backup and restore** at the top, the "Your data is stored on this device" row, storage info. |

**Drawer (left, hamburger top left):** Profile (photo, name, level and XP, achievements, challenges) with an edit screen.

Tools tab contents beyond Study Hub, Money Manager, Focus and Calendar (Accountability) and Weekly Review living under Stats are proposals; confirm in module 1.42.

### 3.3 Token families (specified in module 1.35)

- **Type:** Inter variable font. Tabular numerals for money, stats and timers. A large-title style that collapses.
- **Shape:** one radius scale (provisionally 12 / 16 / 20 / 28) with a nesting rule (inner radius = outer radius minus padding). Superellipse ("curved but not circular") shapes where the Flutter SDK supports them, rounded rectangles otherwise.
- **Spacing:** 4-based scale (4, 8, 12, 16, 24, 32, 48), screen gutters, section gaps and a single bento gap value.
- **Glass:** blur sigma, tint opacity (light and dark), edge highlight, shadow, minimum contrast tint.
- **Motion:** durations (fast, normal, slow), curves, and spring settings. Satisfying but not bouncy-silly.
- **Haptics:** the tier map in section 3.6.
- **Color:** keep the neutral palette and the semantic colors (amber warning, green positive, red negative). Whether to add one accent color is decided in 1.35.

### 3.4 Glass rules

- At most **two blurred surfaces on screen at once** (pill + top bar). Sheets replace the top bar's blur while open.
- Blur is applied to a single `BackdropFilter` per surface, inside a `RepaintBoundary`; blur sigma is a token and is never animated.
- The top bar is transparent at rest and fades its glass in only after content scrolls under it.
- A tint floor guarantees text contrast over any backdrop. The "Reduce transparency" setting swaps glass for solid tinted surfaces.
- Glass needs something to blur. The v2 spec decides the backdrop strategy: tonal bento tiles only, or a subtle static ambient backdrop behind the content layer (decided from the 1.34 spike).

### 3.5 Shape and crop rules

- Photos and cards use fixed aspect ratios (1:1, 4:5, 3:4 for book covers) with `BoxFit.cover` and the same radius token.
- Bento tiles grow with content (and with text scale) instead of clipping.

### 3.6 Haptic map (heavy but intentional)

| Tier | Feel | Used for |
|---|---|---|
| Tick | very light | press-down on any tappable icon or row, tab hover/scrub, segment change |
| Light | light impact | toggles, chips, selecting an item, opening a sheet |
| Medium | medium impact | confirming an action (save, add, tab switch, drawer open) |
| Heavy | heavy impact | completing a task or habit, finishing a Focus session, restoring a backup |
| Success | double pattern | milestones (streak, achievement, level up) |
| Warning/Error | distinct pattern | validation failure, destructive confirm |

Rules: a haptic fires on **press and on state change, never on scroll or passive events**; one trigger per interaction; an intensity setting (Off / Standard / Strong, default **Strong**) scales the tiers; the existing "Meaningful haptics" setting becomes this control.

---

## 4. Rules for every module

These carry over from `AGENTS.md` and still apply:

1. Read `AGENTS.md` (and, after 1.35, `docs/DESIGN_V2.md` and `docs/QUICKSTART.md`). Search the big docs instead of reading them in full.
2. Work on the `lockin-2.0` branch. Agents do not commit or push; the owner does.
3. One module at a time. Do not start the next one.
4. Do not change Drift schema, routes or dependencies unless the module says so. Any dependency added needs approval and a license check.
5. If something is ambiguous, ask instead of inventing tokens or behavior.
6. Every module ends with a report: files changed and why, decisions beyond the prompt, checks actually run with exact results, failures and limitations, and manual verification still needed. Never claim a check that was not run.
7. Run with explicit timeouts (for example `flutter test --timeout 120s`). Stop and report if a step stalls.
8. Screenshots go outside the repo (for example `C:\Users\User\Desktop\Lockin_screens\<module>`).
9. Owner checkpoint after each module: `flutter analyze`, `flutter test --timeout 120s`, `flutter build apk --debug`, then commit.

**Standard checks (the "full set"):** `dart format --output=none --set-exit-if-changed` on changed files, full `flutter analyze`, full `flutter test`, `flutter build apk --debug`, emulator verification where the module says so.
**Budget checks:** format and focused analyze only (for low-risk, display-only modules when quota is tight).

---

## 5. Roadmap overview

| Stage | Modules | Goal |
|---|---|---|
| **A. Ground clearing and data safety** | 1.27 to 1.33 | Clean repo, no Firebase, smaller code, storage and performance baseline, backup and restore, exact reminders |
| **B. Design v2 foundations** | 1.34 to 1.41 | Glass spike, design spec, Inter, shapes, spacing, glass components, haptics, icons |
| **C. New shell** | 1.42 to 1.47 | Four tabs, glass pill, shrink on scroll, glass top bar and large title, drawer and Profile, keyboard safety |
| **D. Screens** | 1.48 to 1.60 | Bento, every screen on the new design, You tab and backup UI |
| **E. Polish and release** | 1.61 to 1.66 | Motion, haptics, accessibility, performance, real-device test, release v2.0 |

Module 1.26 (the current polish pass) finishes the old design. Do not start more polish modules on the old look.

---

# Stage A: Ground clearing and data safety

### Module 1.27: Pre-flight (signing, repo hygiene, baselines)
- **Effort** S | **Risk** Low | **Tier** cheap model OK for hygiene; do the signing check yourself.
- **Goal:** know how v1.0 was signed, clean the repo, record baselines.
- **Scope:**
  1. **Signing check (owner, no agent).** Follow section 10.1: find out whether the v1.0 APK and your current build use the same signing certificate, and decide the v2.0 signing plan.
  2. Remove tracked junk (`New Text Document.txt`, `flutter_01.png`, `admin/flutter_01.png`, any Office lock files); add `~$*`, `*.tmp`, `.env` to `.gitignore`.
  3. Pin `material_ui` (currently `any`) to the locked version, or confirm and remove it if unused.
  4. Delete merged local branches (`git fetch --prune`, `git branch --merged`).
  5. Tag `v1.0.0` on the commit that v1.0 was built from (if not tagged).
  6. Record baselines in `docs/BASELINES.md`: test count, analyzer count, line counts, debug APK size, release APK size, cold-start time and scroll-frame times on your phone (measured in profile mode).
- **Out of scope:** any code change beyond the above.
- **Acceptance:** `git status` clean, tag exists, baseline doc exists, signing decision written down.

### Module 1.28: Remove Firebase, auth and the admin app
- **Effort** L | **Risk** High (wide changes) | **Tier** strongest model; review the diff.
- **Goal:** the app runs with zero Firebase, zero accounts and zero admin code, offline, with no behavior loss for local features.
- **Scope:**
  1. Delete the `admin/` app, `tooling/`, `firestore.rules`, `storage.rules`, `firebase.json`, `firestore.indexes.json`, `lib/firebase_options.dart`, `android/app/google-services.json` and the Gradle plugin lines for Google services.
  2. Remove Firebase packages from `pubspec.yaml` (core, auth, firestore, storage, analytics and any others); run `flutter pub get`.
  3. Remove the whole auth system: login, signup, forgot password, email verification screens; auth controller, repository and providers; `FirebaseAuthErrorMapper`; route guards and redirects; guest/account state. Routes `/login` etc. are removed.
  4. Remove Settings rows "Local / cloud sync", "Firebase foundation", "Local mode", Log in / Sign up. Add a single plain row: **"Your data is stored on this device."** (final styling comes in 1.58).
  5. Profile keeps working as a local profile; remove "Guest / Local account" wording (use plain local wording).
  6. Remove or rewrite tests that depended on Firebase or auth; keep all non-auth tests.
  7. Confirm the app boots offline, with no network permission needed for core features (INTERNET stays for Study Hub).
  8. Update `AGENTS.md`, docs and README (no more Firebase mentions); note the removal in the changelog.
- **Hard limits:** do not change the Drift schema or any local data behavior. Do not touch Focus, reminders, or Money Manager logic.
- **Acceptance:** zero references to Firebase in `lib/`, `pubspec.yaml`, Android and docs (grep proves it); analyzer count does not increase; all remaining tests pass; app starts and all local features work on the emulator; before and after APK size and cold-start time recorded.
- **Verification:** full set + emulator walk-through of every tab.
- **Risk notes:** this removes the v1.0 cloud path permanently; local data is untouched.

### Module 1.29: Dead code and duplication cleanup
- **Effort** M | **Risk** Med | **Tier** medium.
- **Goal:** less code, same behavior.
- **Scope:**
  1. Delete files nothing imports (candidates from the audit: `calendar_models.dart`, the old `app_text_styles.dart`, the old `empty_state.dart`; verify with search before deleting).
  2. Extract shared form and field widgets duplicated between the task and habit forms.
  3. Remove unused imports, variables and packages (audit `pubspec.yaml` against actual imports).
  4. Run `dart fix --apply`; fix remaining analyzer issues; target **zero analyzer issues**.
  5. Replace "big solution for a small problem" spots found by search (very long `build` methods, repeated helper functions, copy-pasted blocks), only where it is a verbatim or behavior-neutral refactor.
  6. Report lines of code before and after.
- **Hard limits:** no behavior change; no schema, route or provider-architecture changes.
- **Acceptance:** analyzer at zero; tests identical in count and passing; line count reduced; the diff is mostly deletions and moves.

### Module 1.30: Split the surviving oversized screens
- **Effort** M | **Risk** Med | **Tier** medium.
- **Goal:** make screens that will survive the redesign small and readable.
- **Scope:** split `task_form_screen`, `habit_form_screen`, `calendar_screen`, `money_manager_screen`, `weekly_review_screen` and `profile_screen` into small local widgets (verbatim move, as done in earlier modules). **Today, Stats and Settings are exempt**: they are rebuilt in the redesign and splitting them now is wasted work.
- **Hard limits:** pure presentation moves; money calculations stay character-for-character.
- **Acceptance:** no `build` method over about 150 lines in the listed screens; tests pass; diff review (`git diff --color-moved`) shows moves, not rewrites.

### Module 1.31: Storage and performance baseline
- **Effort** L | **Risk** High (touches the database file and migrations) | **Tier** strongest model.
- **Goal:** the app stays smooth and its data stays healthy as it grows. (This is optimisation, not shrinking the app.)
- **Scope:**
  1. **Measure first** (profile mode, real phone): cold start, time to first frame, scroll frame times on Today, Tasks, Stats, Calendar and Study Hub, memory after 5 minutes of use. Save numbers.
  2. **Data layer audit:** review indexes for the main queries (completions by date, commitments by type and status), look for N+1 patterns and per-frame provider rebuilds, move heavy calculations (stats, heatmap, weekly review) off the UI thread where they are slow.
  3. **Image and cache hygiene:** decode book covers and profile photos at display size (`cacheWidth`), cap the cover cache by size and age with eviction, clean temp files.
  4. **Database health:** enable WAL where it is not, schedule an idle `PRAGMA optimize`, decide VACUUM policy, and run an integrity check at a sensible interval (not on every launch).
  5. **Pre-migration safety copy:** before any schema migration, copy the database file; restore it automatically if the migration fails.
  6. **Retention policy:** decide what grows without bound (completions, focus sessions, gamification events) and whether anything needs capping. Default: keep user history; cap logs and caches only.
  7. **Android Auto Backup decision:** decide explicitly (recommended default: disable Auto Backup for the database so a half-written SQLite file is never restored, and rely on JSON backup).
  8. **Real v1.0 migration test:** build v1.0 from its tag in debug, create sample data, pull the database file, and add it as a test fixture; prove the current schema migrates it with all data intact. (This closes the long-standing "schema 11 to 12 never tested on real data" gap.)
  9. Write `docs/STORAGE_AND_PERFORMANCE.md` (about 150 lines): decisions above, performance budgets, how to re-measure.
- **Provisional budgets** (confirm after measuring): scripted 30-second scroll has no more than 1% janky frames; cold start to first frame within a budget set from the baseline (not worse than baseline); no memory growth over 5 minutes of use; list screens use lazy builders.
- **Acceptance:** documented numbers before and after, migration fixture test passing, safety-copy behavior tested, budgets written down.

### Module 1.32: Backup and restore (.json)
- **Effort** L | **Risk** High (data integrity) | **Tier** strongest model.
- **Goal:** the user can export all data to a file and import it back, safely.
- **Format:** a single `.json` file.
  - Header: `format` ("lockin-backup"), `formatVersion`, `appVersion`, `schemaVersion`, `exportedAt` (UTC), device-independent only.
  - Body: categories, commitments, completions, reminders, focus sessions, gamification state, money data (transactions, budgets, savings goals, contributions), study library (books and notes), accountability groups/members/challenges, and the settings the user would expect restored (theme, haptics, goals). Profile photo is **excluded in the first version** (optionally embedded as base64 later or a zip variant).
  - A content checksum (SHA-256 over the body) to detect truncation or corruption. No encryption or password.
- **Export flow:** build the JSON in an isolate, then offer **Save to a folder** (Android Storage Access Framework, no broad storage permission) and **Share**. File name `lockin-backup-YYYY-MM-DD-HHmm.json`.
- **Import flow (treat the file as untrusted):**
  1. Pick a file; enforce a maximum size; parse in an isolate.
  2. Validate header, version (reject newer-than-supported with a clear message; migrate older versions), checksum, field types and lengths, enum values and referential integrity.
  3. Show a **summary preview** (counts per type, date range) and let the user choose **Merge** (keep existing, add or update by ID) or **Replace** (wipe then restore).
  4. Take an **automatic backup of the current data first** (kept until the import succeeds).
  5. Apply everything in **one database transaction**; roll back fully on any failure.
  6. Re-schedule reminders after import; refresh providers; show a success summary or a precise error.
- **Dependencies (need approval, license check):** a file picker/saver and a share package (for example `file_picker` and `share_plus`); no others.
- **Tests:** round trip (export then import into an empty database gives identical data); merge and replace behavior; every validation failure; hostile and truncated files; large data set; a v1.0-era fixture; import failure leaves the old data untouched.
- **UI in this module:** minimal (two buttons on the existing Settings screen). The final design arrives in 1.58.
- **Acceptance:** all tests pass; a manual export then wipe then import round trip on the emulator restores everything, including reminders firing.

### Module 1.33: Exact reminders
- **Effort** M | **Risk** High (native, manifest) | **Tier** strongest model.
- **Goal:** reminders fire at the chosen minute.
- **Scope:**
  1. Switch task and habit reminders from inexact to **exact scheduling** (`exactAllowWhileIdle`).
  2. Permission model for the GitHub build: use `USE_EXACT_ALARM` (auto-granted on recent Android for apps that qualify). Record in the docs that **for the Play release in v3.0 this permission is restricted by Play policy** and must be revisited (the alternative is `SCHEDULE_EXACT_ALARM`, which on newer Android needs the user to allow "Alarms and reminders" in system settings). Verify Android's and Google's current rules before v3.0.
  3. Keep the reboot restore (`RECEIVE_BOOT_COMPLETED`) working; re-register alarms after app updates and timezone or clock changes.
  4. Remove the "arrives within a few minutes" copy if it was added.
  5. Add a small help row in the You tab (later) about battery optimization on aggressive phone brands; not needed in this module beyond the doc note.
- **Verification (emulator + your phone):** set reminders 2 to 3 minutes ahead; confirm delay under a few seconds with the screen off and the app in the background; confirm after reboot; confirm after a timezone change; log evidence (`dumpsys alarm`, `dumpsys notification`).
- **Hard limits:** manifest changes only for the permissions above; no schema changes.
- **Acceptance:** measured delivery delay under about 10 seconds in tests; no regression in permission-denied handling.

---

# Stage B: Design v2 foundations

### Module 1.34: Glass spike (go/no-go)
- **Effort** M | **Risk** Med | **Tier** strongest model for the shader variant.
- **What a "spike" is:** a small throwaway prototype built only to answer a question before committing real work. **"Go/no-go"** is the decision at the end: if it looks great and runs smoothly, go; if not, switch to the fallback.
- **The question:** can fake liquid glass look good and stay smooth on **your real phone**?
- **Scope (on a throwaway branch `spike/glass`):**
  1. Build one screen with a floating pill (four tabs) and a collapsing top bar over **rich content** (colored bento tiles, a photo, scrolling lists), because glass over a flat background looks like a grey bar.
  2. **Variant A:** `BackdropFilter` blur + tint + edge highlight + subtle sheen (the "cheap fake").
  3. **Variant B:** A plus a lens-style edge refraction using a fragment shader (only if it is smooth; community packages exist, but verify their maintenance and license before using any).
  4. **Variant C (fallback):** solid tinted bar with hairline and soft shadow.
  5. Try 2 or 3 backdrop strategies: tonal tiles only, a subtle static ambient gradient behind content, a user accent.
  6. Measure each variant in `--profile` mode on your phone: average fps, p95 and p99 frame times, janky-frame %, memory; also a scroll with the keyboard open and with a bottom sheet over it.
- **Go/no-go rule:** choose the best-looking variant that holds the budgets (no more than 1% janky frames in a 30-second scroll, no sustained frame time over 16 ms). Prefer A unless B is clearly better and still smooth. If none hold, ship C everywhere and keep A only for the pill.
- **Output:** screenshots and a half-page result written into `docs/GLASS_SPIKE.md`, the chosen variant and backdrop strategy, and the performance numbers. The spike code is thrown away; only the findings are kept.

### Module 1.35: Design v2 spec and docs reset
- **Effort** M | **Risk** Low | **Tier** medium.
- **Goal:** one short, current source of truth, so agents (especially cheaper ones) stop reading 500KB of docs.
- **Scope:**
  1. Write `docs/DESIGN_V2.md` (aim for 600 lines or less): all token families from section 3.3 with concrete values, the glass rules and chosen variant from 1.34, the haptic map, the tab map and screen inventory, component list with usage rules, and the **amended rules** (where gradients, glass and shadows are allowed).
  2. Write `docs/QUICKSTART.md` (about 150 lines): the ten rules agents break most, token names, key widget APIs, where to find things.
  3. Move the Quiet Ledger docs to `docs/archive/quiet_ledger/` (do not delete; mark them superseded).
  4. Slim `AGENTS.md`: current rules only; move per-module verification history into `docs/CHANGELOG.md`.
  5. Decide and record: accent color (yes or no), backdrop strategy, orientation (recommended: portrait only), minimum supported text scale.
- **Acceptance:** an agent can do a module by reading `AGENTS.md`, `QUICKSTART.md` and a few `DESIGN_V2.md` sections.

### Module 1.36: Inter and type tokens
- **Effort** M | **Risk** Low | **Tier** cheap-to-medium.
- **Scope:** bundle **Inter** (variable font, SIL Open Font License; include the license text and show it in the app's licenses page), remove the old serif and sans fonts, map the whole `LockinTypography` scale to Inter, enable tabular numerals for money, stats and timers, add the large-title style used by the collapsing title, verify line heights and 200% text scale, update tests.
- **Hard limits:** no runtime font downloading (offline-first); no new text styles outside the scale.
- **Acceptance:** no remaining references to the old fonts; every screen still lays out at 320px width and 200% text.

### Module 1.37: Shape, radius and crop system
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:**
  1. Central shape tokens with the nesting rule; use **superellipse shapes if the Flutter SDK in use supports them** (recent versions include `RoundedSuperellipseBorder`; verify), otherwise rounded rectangles.
  2. A `LockinFrame` widget for photos and covers: fixed aspect-ratio presets, `BoxFit.cover`, shared radius, a placeholder and error state.
  3. Apply to profile photo, book covers, chips, buttons, inputs, dialogs, pickers, sheets and the date/time picker shapes (fixes the picker corners that did not match the system).
- **Acceptance:** no raw radius numbers left in presentation code; every photo or cover goes through `LockinFrame`.

### Module 1.38: Spacing system and enforcement
- **Effort** M | **Risk** Low | **Tier** cheap-to-medium.
- **Scope:** finalize spacing tokens and gap helpers; define page gutters, section gaps and the bento gap; add a **test or script that fails on raw numeric `EdgeInsets`, `SizedBox` and `Padding` values in presentation code** (with a short allowlist) so spacing cannot drift again; fix the screens that survive the redesign.
- **Acceptance:** the check passes in CI-like local runs; spacing in surviving screens uses tokens only.

### Module 1.39: Glass components
- **Effort** L | **Risk** High (performance) | **Tier** strongest model.
- **Scope:** build `LockinGlass` (surface), `LockinGlassPill`, `LockinGlassBar` and the glass sheet style, based on the 1.34 result; performance rules (`RepaintBoundary`, one backdrop per surface, no animated blur sigma, no nested blur); the contrast tint floor; the **"Reduce transparency"** setting (a solid fallback) and the OS animation setting; light and dark variants; tests for fallback behavior and contrast.
- **Acceptance:** a demo screen holds the performance budgets on your phone; contrast checks pass over a worst-case backdrop; reduce-transparency works.

### Module 1.40: Haptics system v2
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:**
  1. A single `Haptics` service implementing the tier map in section 3.6 with Flutter's `HapticFeedback` calls and, if approved, a vibration package for custom patterns on Android (check permissions and license first).
  2. A shared `LockinPressable` wrapper that gives **every tappable icon and row** a press-down tick and an activation haptic, with debouncing; replaces scattered haptic calls.
  3. Intensity setting: Off / Standard / Strong (default Strong), replacing the single "Meaningful haptics" toggle.
  4. Audit and replace all existing haptic call sites; no haptics on scroll or passive events.
  5. Unit tests with a mocked platform channel (one trigger per interaction, correct tier, respects the setting).
- **Acceptance:** one place defines haptics; the owner tries each tier on a real phone and confirms it feels satisfying (real motors vary, so tune on your device).

### Module 1.41: Icon set swap
- **Effort** M | **Risk** Low | **Tier** cheap-to-medium.
- **Goal:** replace the generic icons with one consistent, thoughtful set. No animation yet.
- **Scope:**
  1. Pick **one** open-source set with a regular and a fill weight (candidates: Phosphor, Lucide, Tabler; verify the Flutter package, maintenance and a permissive license first). Recommendation: Phosphor, because its fill weight gives a clean selected state.
  2. Build a one-screen **icon preview** (all candidate icons for the four tabs plus top-bar actions) and **get your approval from a screenshot before replacing anything**.
  3. Choose distinct tab icons for **Today**, **Tools**, **Stats** and **You** (not the generic dashboard/checklist/chart/sliders look), with outlined (unselected) and filled (selected) forms.
  4. Replace every `Icons.*` usage through one central `LockinIcons` mapping; consistent stroke weight and sizes (20 and 24).
  5. Remove unused icon usage and verify tree shaking keeps the app lean.
- **Acceptance:** zero `Icons.` references in presentation code; icons share one visual style; tooltips/semantics preserved on every icon-only button.

---

# Stage C: New shell

### Module 1.42: Four-tab shell and route map (structure only)
- **Effort** L | **Risk** High | **Tier** strongest model.
- **Goal:** move to the new information architecture **before** restyling, using a plain temporary tab bar.
- **Scope:**
  1. `StatefulShellRoute` with four branches: Today, Tools, Stats, You. Preserve per-tab state and scroll position; tapping the active tab scrolls to top.
  2. Today tab: the segmented **Today / Tasks / Habits** structure, hosting the existing list screens as the segments (restyle comes later).
  3. Tools tab: a simple list launcher for Focus, Calendar, Study Hub, Money Manager, Accountability. Remove the old "More Tools" route.
  4. Stats tab hosts Stats, with Weekly Review reachable from it. You tab hosts the existing Settings content.
  5. Route compatibility: every existing deep link and route name keeps working or redirects; create/edit screens stay full-screen on the root navigator.
  6. Optional stretch (proposed, not confirmed): **drag along the pill to scrub between tabs** (added in 1.43).
- **Acceptance:** no feature lost or unreachable (checklist of every old screen and its new path); back button behavior correct; tests updated; emulator walk-through of each destination.

### Module 1.43: Floating glass pill
- **Effort** L | **Risk** High | **Tier** strongest model.
- **Scope:** the glass pill holding the four tabs, floating above the system gesture area with safe-area insets; a sliding liquid selection indicator between tabs; tab icons from 1.41; press states and haptics; semantics and TalkBack order; minimum 48px targets; a **bottom clearance system** so scrolling content is never hidden and floating elements never overlap primary actions; the "Reduce transparency" fallback; optional scrub-along-the-pill gesture (only if it does not conflict with anything; drop it if it adds risk).
- **Acceptance:** performance budgets hold; no content hidden behind the pill; works in light and dark; 320px width and 200% text.

### Module 1.44: Shrink on scroll
- **Effort** M | **Risk** Med | **Tier** strongest model.
- **Scope:** the pill collapses to a compact form when scrolling down and expands on scroll up, at the top of the list, or on tap. Driven by scroll notifications at the shell level (works with nested scrollables), with hysteresis so it does not flicker, ignoring overscroll, animated with transforms instead of re-layout, and respecting reduced motion.
- **Acceptance:** smooth on your phone; correct on short and long lists; no behavior change when content does not scroll.

### Module 1.45: Glass top bar and collapsing "Lockin" title
- **Effort** L | **Risk** High | **Tier** strongest model.
- **Scope:** replace "Good morning" with a big **Lockin** title that collapses into a glass top bar as content scrolls (sliver-based large title). Leading: the hamburger button (drawer, 1.46). Trailing: contextual actions per tab with tooltips (add, sort, etc.). The bar is transparent at rest, glass after scroll. Each tab has its own large title (Today shows "Lockin"; others use their name; confirm in the spec).
- **Acceptance:** two blurred surfaces maximum; budgets hold; correct behavior with the keyboard open and with short content.

### Module 1.46: Drawer and Profile relocation
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:** a left drawer opened **only by the button** (edge-drag opening disabled so it never fights Android's Back gesture). It shows the profile card (photo via `LockinFrame`, name, level and XP), achievements and challenges, and an Edit profile entry; the existing profile form screen stays as the edit screen. Remove Profile from Settings. Remove all remaining login/signup/guest wording.
- **Acceptance:** all profile data and editing still works; the drawer works with TalkBack; Back closes the drawer first.

### Module 1.47: Keyboard safety and overlay rules
- **Effort** M | **Risk** Med | **Tier** strongest model.
- **Goal:** the keyboard never hides what you are typing or the primary action, anywhere.
- **Scope:**
  1. The pill hides (or docks) while the keyboard is open; the top bar stays usable.
  2. Focused fields scroll into view; forms keep their primary action reachable; bottom sheets with fields use scroll-controlled behavior with keyboard-inset padding.
  3. A single overlay rule: snackbars and banners float above the pill and the keyboard and **never cover a primary action** (fixes the notification snackbar covering Save).
  4. Audit **every** screen that has a text field (task, habit, category sheet, profile, money dialogs, savings, Study Hub search and notes, accountability dialogs, weekly review reflections, backup import) at 320px width and 200% text.
  5. Widget tests with simulated keyboard insets for the main forms.
- **Acceptance:** an audit table (screen, result) shows every form passes on the emulator with the keyboard open.

---

# Stage D: Screens

### Module 1.48: Bento system
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:** a `LockinBento` grid component: two-column base with tile spans (1x1, 2x1, 2x2-ish), content-driven heights that grow with text scale (no fixed aspect ratio traps), one gap token, responsive from 320px to wide phones, tonal tile surfaces from the design spec, press states with haptics, semantics for each tile (one merged label), and a tile API for stat, action, list-preview and media tiles.
- **Acceptance:** demo screen at 320px, 360px, 411px and 200% text without overflow; light and dark.

### Module 1.49: Today tab
- **Effort** L | **Risk** Med | **Tier** medium-strong.
- **Scope:** bento overview (Top 3, today's progress, streaks, XP, Focus quick-start tile, next reminder), then the segments: **Today** (agenda: due tasks and scheduled habits), **Tasks** (full list with filters), **Habits** (full list). Lists stay lists. Quick actions use contextual top-bar buttons (no FAB). Keep all existing behavior and data.
- **Acceptance:** nothing lost from the old Today, Tasks and Habits screens; budgets hold on a populated database.

### Module 1.50: Tasks and Habits lists and forms
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:** restyle rows, filters (the Open/Completed/All status filter plus a single compact "Category" control, as decided in 1.26) and the task and habit forms: consistent section labels (Reminder section matches Priority and Category), one primary Save, clear errors, keyboard-safe. Delete confirmations where missing.
- **Acceptance:** forms pass the keyboard audit; behavior unchanged.

### Module 1.51: Stats tab
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:** summary bento tiles, heatmap tile, observations, Weekly Review entry; Inter tabular numerals; all calculations untouched.
- **Acceptance:** numbers identical to before; budgets hold; 200% text works.

### Module 1.52: Tools tab launcher
- **Effort** S | **Risk** Low | **Tier** cheap.
- **Scope:** bento launcher tiles for Focus, Calendar, Study Hub, Money Manager, Accountability, each with a one-line factual description; tiles use the icon set; Study Hub tile notes it needs the internet.
- **Acceptance:** each tile opens the right screen.

### Modules 1.53 to 1.57: Tool screens conformance (one module each)
Because tokens (font, shape, spacing, glass) already propagate, each of these is mostly a visual conformance pass plus keyboard and spacing checks.
- **Module 1.53 Focus:** Focus timer ring, controls, duration chips; keep session persistence and blocking untouched. **Risk** Med.
- **Module 1.54 Calendar:** day grid (keep the full-column hit areas), agenda; new shapes. **Risk** Low.
- **Module 1.55 Study Hub:** search, results, library; new frames for covers. **Risk** Low.
- **Module 1.56 Money Manager:** ledger, budgets, savings, dialogs; tabular numerals; **diff-safeguard for all money math** as in 1.23; add the missing delete confirmations. **Risk** High (financial data).
- **Module 1.57 Accountability:** groups, members, challenges; add the missing confirmation on removing a member. **Risk** Low.

Each module: hard limits (no logic, schema or route changes), budget checks at minimum, and a final emulator look.

### Module 1.58: You tab and Backup and restore UI
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:** grouped settings, with **Backup and restore** as the first group:
  - **Data:** Backup and restore (Export, Import with the preview screen from 1.32), "Your data is stored on this device.", storage info (database size, cache size, Clear cache).
  - **Appearance:** theme, Reduce transparency.
  - **Feedback:** haptics intensity, Reduce motion.
  - **Notifications:** status row with Open settings, reminder help (battery optimization tips).
  - **Focus:** app-blocking consent and the Accessibility disclosure, Focus apps.
  - **About:** version, open-source licenses (including Inter's license), project link.
- Remove duplicates and anything related to accounts.
- **Acceptance:** every old setting is still reachable; backup export and import work end to end from this screen.

### Module 1.59: Weekly Review, dialogs, pickers, empty states, copy pass
- **Effort** M | **Risk** Low | **Tier** cheap-to-medium.
- **Scope:** Weekly Review in the new design; all dialogs, date/time pickers and sheets use the shape tokens; empty and error states in one plain, factual voice; one pass over all user-visible copy (plurals, wording, no developer text).
- **Acceptance:** copy audit table; no stray default Material blues or radii.

### Module 1.60: First-run onboarding (optional)
- **Effort** S to M | **Risk** Low | **Tier** cheap-to-medium.
- **Scope:** two or three short screens on first launch: what Lockin does, where the data lives (on this device, with a pointer to Backup), notification permission asked in context, and the Accessibility disclosure for app blocking only when the user opens Focus apps. Skippable. Skip this module if you want to ship faster.

---

# Stage E: Polish and release

### Module 1.61: Motion pass
- **Effort** L | **Risk** Med | **Tier** strongest model.
- **Scope:** apply the motion tokens: tab and route transitions, list insert and remove, completion feedback, the pill's liquid indicator, large-title collapse, sheet and dialog motion; no bounce for its own sake; reduced motion fully respected. Profile on a real phone and fix any jank.
- **Acceptance:** budgets hold in `--profile` mode; reduced motion switches everything to instant or fades.

### Module 1.62: Haptics pass
- **Effort** M | **Risk** Low | **Tier** medium.
- **Scope:** apply the haptic map consistently to every interaction (task complete = Heavy, tab switch = Medium, toggles = Light, icon press = Tick, milestones = Success, errors = Warning); remove spam; verify the intensity setting on your phone.
- **Acceptance:** a written haptic audit (interaction, tier) matches the map.

### Module 1.63: Accessibility audit and golden tests
- **Effort** L | **Risk** Med | **Tier** medium-strong.
- **Scope:** TalkBack pass on every screen; 200% text and 320px width; contrast over glass in light and dark; focus order; tooltips and semantics on every icon button; "Reduce transparency" and "Reduce motion" verified; add **golden tests** for the key screens (Today, Tasks, Stats, Tools, You; light and dark; normal and large text).
- **Acceptance:** audit table with results and fixes; goldens committed.

### Module 1.64: Performance verification against budgets
- **Effort** M | **Risk** Med | **Tier** strongest model.
- **Scope:** re-measure everything from 1.31 on your phone in profile and release modes; compare to the baselines in `docs/BASELINES.md`; fix hotspots (rebuilds, blur cost, image decode, heavy queries); confirm no memory growth over 5 minutes; confirm startup is not worse than baseline.
- **Acceptance:** results table before and after; budgets met or exceptions justified in writing.

### Module 1.65: Real-device verification
- **Effort** L | **Risk** High | **Owner-run, with agent fixes.**
- **Checklist (on your physical Android phone, release build):**
  1. Install v1.0, add real data, then install the v2.0 release build **over it** (tests the upgrade and the signing decision).
  2. App blocking (Focus and Focus apps): enable the accessibility service, start a session, confirm the chosen apps are blocked and the session survives closing and reopening.
  3. Exact reminders: screen off, app in background, after reboot, after a timezone change.
  4. Backup then wipe then restore on the device; reminders reschedule.
  5. Keyboard behavior on every form; glass smoothness; haptics; battery sanity.
  6. Release smoke test: R8/minification and obfuscation do not break the accessibility service, notifications or Drift (test the release APK, not debug).
  7. Fix every failure found, one small module each.
- **Acceptance:** all items pass or are listed as known issues in the release notes.

### Module 1.66: Release v2.0
- **Effort** M | **Risk** Med | **Tier** medium.
- **Scope:**
  1. Set the version to `2.0.0` (and an incremented build number).
  2. Update README (what it is, screenshots, features, install and upgrade instructions, known limitations: no iOS, no cloud, Android only), the changelog and license notices (Inter's OFL, packages).
  3. Build the signed release APK (per the signing decision), produce a SHA-256 checksum, and test-install it.
  4. Merge `lockin-2.0` into `main` through a pull request; tag `v2.0.0`.
  5. Publish the GitHub Release with the APK, the checksum and release notes (what is new, what was removed: Firebase, accounts, admin app, and how to back up before upgrading).
  6. Keep the v1 Firebase project locked down, or shut it down once you are sure nobody depends on it. (No v2 code uses it.)
- **Acceptance:** a clean install and an upgrade from v1.0 both work from the published APK.

---

## 8. Version 3.0 parking lot (not planned in detail)

- **Supabase backend:** architecture and threat model first; schema and **RLS on every table with penetration tests**; auth with secure token storage and guest-to-account migration; sync with offline queue, conflicts and delete tombstones; storage buckets; account deletion and data export; `service_role` keys never in the client or repo.
- **Ads:** monetization model decision, consent (UMP) and privacy updates, AdMob placements (never during Focus), optional "remove ads" purchase with server-side entitlement.
- **Play Store:** final package name decision (permanent), Play App Signing, store listing and assets, privacy policy, Data safety form, accessibility-service declaration with a demo video, closed-testing requirements for your account type, staged rollout, and revisiting exact-alarm permission policy.
- **Security hardening:** MASVS-style checklist, obfuscated builds, secure storage, Play Integrity, dependency audit, secret scanning, CI pipeline, rate limits.
- **Optional features:** real shared accountability groups, password-protected backups, animated icons, widgets, iOS (without app blocking, or a separate Screen Time API project).

---

## 9. Open questions and pending decisions

1. **Signing** (section 10.1): run the checks and decide before 1.27 finishes.
2. **Ambient backdrop vs tonal tiles only** for glass: decided from the 1.34 spike.
3. **Accent color:** yes or no (decided in 1.35).
4. **Tools tab contents:** is Accountability there, and does Weekly Review live under Stats? (Proposed; confirm in 1.42.)
5. **Scrub along the pill:** keep as a stretch in 1.43 or drop?
6. **Orientation:** recommended portrait only for v2.0.
7. **Onboarding (1.60):** include or skip.
8. **Backup:** include the profile photo (later zip variant) or leave it out.
9. **Icon set:** your approval of the preview screen in 1.41.
10. **Dependencies to approve:** file picker and share package (1.32), a vibration package (1.40, optional), an icon package (1.41).

---

## 10. Appendix

### 10.1 What "signing" is, and why it matters for "an upgrade of v1.0"

Every Android app is stamped with a cryptographic key when it is built. To install a new version **over** an old one, Android requires the new version to carry the **same stamp** (same signing certificate) and the same package name (`com.lockin.lockin`). If the stamps differ, Android refuses the update ("App not installed" or `INSTALL_FAILED_UPDATE_INCOMPATIBLE`), and the only way is to uninstall first, which deletes the app's data.

Flutter's default project template signs **release builds with the machine's debug key** unless a release key is configured. That debug key lives at `C:\Users\<windows-user>\.android\debug.keystore`. Your folders suggest two different Windows users (`hp` for the original project and `User` now), so v1.0 and your current builds may use **different** debug keys.

**Check it (PowerShell):**

1. Find `keytool` (it ships with Android Studio's JDK). Typical path: `C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe`.
2. Fingerprint of the v1.0 APK you released:
   `keytool -printcert -jarfile path\to\v1.0\app-release.apk`
   Note the **SHA-256** line. If the owner says `CN=Android Debug`, it was debug-signed.
3. Fingerprint of the key your current machine would use:
   `keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android`
4. Check the old user's key if it still exists: `C:\Users\hp\.android\debug.keystore` (same command with that path).
5. **If the fingerprints match,** you can build v2.0 normally and it will install over v1.0.
6. **If they do not match but the old keystore still exists,** copy that old `debug.keystore` into the current user's `.android` folder (back up the current one first) and rebuild; the stamps will then match.
7. **If the old key is gone,** v2.0 cannot update v1.0. Users must install fresh (v1.0 has no export, so their data cannot be saved), which is acceptable only if v1.0 has very few users.

**Going forward:** create a proper **release keystore** for v2.0 builds from now on, store it in a safe place plus a password manager, **never commit it** (`*.jks` and `key.properties` are already ignored in `android/.gitignore`). If you must match v1.0's debug key for the upgrade path, use that key for v2.0 and plan a new key for the Play release in v3.0 (Play App Signing).

### 10.2 Module prompt template

```
MODULE <id>: <name>

Read AGENTS.md first (and docs/QUICKSTART.md, plus the sections of docs/DESIGN_V2.md you need). Work on the lockin-2.0 branch. Do not commit or push.

SCOPE: <what to build or change>
HARD LIMITS: <what must not change>
REQUIREMENTS: <details, accessibility, keyboard, haptics tier, tokens only>
TESTS: <what to add or update>
CHECKS: format, analyze, test (with timeouts), build, emulator steps. Never claim a check you did not run.
DOCS: update the module row and the changelog.
REPORT: files changed and why, decisions beyond the prompt, checks run with exact results, failures and limitations, manual verification needed.
Do not start the next module.
```

### 10.3 Model routing (free tiers, limited quota)

- **Strongest model available:** 1.28, 1.31, 1.32, 1.33, 1.34, 1.39, 1.42 to 1.45, 1.47, 1.56, 1.61, 1.64. These touch data, native code, gestures or performance.
- **Medium:** 1.29, 1.30, 1.35, 1.37, 1.40, 1.46, 1.48 to 1.51, 1.58, 1.62, 1.63, 1.66.
- **Cheap model is fine:** 1.27 (hygiene), 1.36, 1.38, 1.41, 1.52, 1.54, 1.55, 1.57, 1.59, 1.60.
- For any module, review the diff yourself or paste it to a stronger reviewer before committing: `git diff --stat`, then `git diff --color-moved` for moves.

### 10.4 Risk register

| Risk | Impact | Mitigation |
|---|---|---|
| Glass is janky on your phone | Misses the 60fps goal | 1.34 spike with a go/no-go gate and a solid fallback |
| Glass looks like a grey bar on flat backgrounds | No wow factor | Backdrop strategy decided in 1.34/1.35; bento tiles supply color |
| v2.0 cannot update v1.0 (signing mismatch) | Existing installs must uninstall | Signing check in 1.27; keep the old debug key if it exists |
| Backup import corrupts data | Data loss | One transaction, validation, automatic pre-import backup, hostile-file tests |
| Removing Firebase breaks hidden code paths | Crashes | 1.28 grep proof, full tests, emulator walk-through |
| Schema migration fails on real user data | Data loss | Safety copy before migration; real v1.0 fixture test in 1.31 |
| Exact alarms rejected on Play later | v3.0 blocker | Documented in 1.33; revisit before the Play release |
| Cheap models overstep scope | Regressions | Hard limits, diff review, owner runs the checks |
| Scope grows again | Never ships | Anything not in sections 5 to 7 waits for v3.0 |

### 10.5 Definition of done for v2.0

- Firebase, auth and the admin app are gone (proved by search).
- Analyzer at zero, tests green, debug and release builds succeed.
- Backup export and import work end to end; exact reminders fire on time.
- New shell, bento screens, Inter, shape and spacing systems, glass pill and top bar, haptics and the new icons are in place.
- Performance budgets are met on your phone; the real-device checklist (1.65) passes.
- v2.0.0 is published on GitHub with notes, and a v1.0-to-v2.0 upgrade has been tested.
