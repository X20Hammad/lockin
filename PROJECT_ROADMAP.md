# Lockin --- Project Roadmap

> **Project:** Lockin --- Smart Productivity & Focus Management System\
> **Current baseline:** Existing Flutter application is implemented and
> pushed to GitHub. Preserve it; do not rewrite it.\
> **Development order:** Main user app → separate admin app →
> Firebase/backend integration.\
> **AI policy:** No AI integration. A suitable free, non-AI third-party
> API may be selected later.

## Product vision

Lockin is an offline-first productivity and focus-management ecosystem.
The existing mobile app remains the foundation. The project will expand
into a polished user application and a separate administrative
application, then connect both to Firebase.

## Existing technology and constraints

-   Flutter and Dart
-   Riverpod state management
-   GoRouter navigation
-   Drift / SQLite local persistence
-   SharedPreferences where already appropriate
-   Existing task, habit, Today dashboard, Focus Mode, Android
    app-blocking, statistics, weekly review, notification and
    visual-design implementations
-   Existing five-tab navigation: Today, Tasks, Habits, Stats, Settings
-   Focus Mode remains a route/screen, not a sixth bottom-navigation tab

### Non-negotiable engineering rules

1.  Read `AGENTS.md` before changing code.
2.  Preserve existing working features, data and architecture. Do not
    rewrite the app.
3.  Implement only the active module. Do not start later modules early.
4.  Inspect relevant existing files before editing; avoid broad,
    unnecessary exploration.
5.  Do not add AI functionality.
6.  Do not integrate Firebase until Stage C.
7.  Keep the application usable offline and retain Drift as the local
    source of truth during Stages A and B.
8.  Do not introduce fake production functionality. Any temporary
    preview/demo data must be clearly identified and isolated.
9.  Avoid unnecessary dependencies and unrelated refactors.
10. Do not run unrelated tests, `flutter analyze`, builds or other
    expensive checks unless the active module explicitly requests them
    or the user authorizes them.
11. At module completion, report: files changed, functionality
    implemented, architecture/data changes, checks actually run and
    their results, known limitations, and manual verification steps.
12. Do not claim a check passed unless it was actually run.
13. Keep modules small, reviewable and independently committable.
    Recommend a commit after each accepted module.
14. Update this roadmap's status only when implementation has actually
    been completed and verified.

## Stage A --- Main Lockin application

### Module 0 --- Project audit and expansion blueprint

**Status:** Skipped by user to conserve tokens.

Originally intended to map existing architecture and identify extension
points. Do not run this as a separate module. For each later module,
inspect only the relevant existing code before editing.

### Module 1 --- Authentication-ready architecture

**Status:** Implemented; Android debug build compiled successfully

**Goal:** Prepare the existing app for future account-based operation
without connecting Firebase yet.

**Scope:** - Inspect the current app entry point, routing, providers,
settings, persistence and theme conventions. - Define minimal
user/profile domain models and authentication state abstractions
appropriate to the existing architecture. - Add repository
contracts/interfaces for authentication and user profiles, with no
Firebase SDK implementation. - Add authentication state handling and
route-guard structure without breaking existing guest/local use. - Add
polished Login, Sign Up and Forgot Password screens consistent with
Lockin's current design system. - Add form validation, loading,
disabled, success and error states. - Add a guest/local mode path so
current features remain usable without an account. - Prepare a clean
boundary so Firebase Auth can be implemented later without rewriting
screens or business logic. - Keep credentials out of local plaintext
storage. Do not invent a fake login system or hardcode credentials. - Do
not implement cloud profile persistence, Firebase, Firestore, Storage,
Analytics or real authentication in this module.

**Acceptance criteria:** - Existing app functionality and navigation
continue to work. - Authentication screens are reachable through
sensible routes. - Forms validate input and show appropriate UI
states. - Guest/local mode remains available. - Auth and profile
abstractions are ready for a later Firebase implementation. - No
Firebase dependency or Firebase configuration is added.

### Module 2 --- User profile and personalization

**Status:** Implemented; Android debug build compiled successfully

-   Profile screen with display name, username and bio.
-   Profile editing and local persistence.
-   Productivity goals and preferences.
-   Preferred focus duration and personalization settings.
-   Theme/preferences integration.
-   Local profile-image selection/storage abstraction; Firebase Storage
    integration is deferred to Stage C.
-   Clear separation between profile UI, domain logic and persistence.

### Module 3 --- Productivity gamification

**Status:** Implemented; Android debug build compiled successfully

-   XP rules for meaningful task, habit and focus completion.
-   Levels and progress.
-   Achievement definitions and unlock conditions.
-   Achievement history and milestone celebrations.
-   Daily/weekly challenges where feasible.
-   Prevent XP farming through repeated or invalid actions.
-   Persist all progress locally.

### Module 4 --- Productivity intelligence (non-AI)

**Status:** Implemented; Android debug build compiled successfully

-   Deterministic insights based on actual recorded app data.
-   Productive-day/time analysis where data supports it.
-   Frequently postponed task patterns.
-   Habit consistency and focus trends.
-   Weekly/monthly summaries and transparent rule-based suggestions.
-   Never label rule-based logic as AI.
-   No fabricated statistics.

### Module 5 --- Smart calendar and scheduling

**Status:** Implemented; Android debug build compiled successfully

-   Monthly, weekly and daily calendar views.
-   Tasks and habits by date.
-   Deadline and overdue indicators.
-   Workload distribution and overloaded-day warnings.
-   Rescheduling and date navigation.
-   Preserve the existing Today dashboard and task/habit behavior.

### Module 6 --- Accountability and challenges

**Status:** Implemented; Android debug build compiled successfully

-   Local-first architecture for private groups and shared challenges.
-   Group goals, challenge participation and progress views.
-   Privacy controls; private tasks, notes and reflections are never
    shared by default.
-   Prepare repository boundaries for later cloud collaboration.
-   Do not pretend local-only group data is synchronized between users.

### Module 7 --- Enhanced Focus Environment

**Status:** Implemented; Android debug build compiled successfully

-   Improve focus goals, session summaries and distraction statistics.
-   Optional break reminders and ambient-sound integration where
    appropriate.
-   Polish timer, pause/resume and completion transitions.
-   Preserve existing focus-session lifecycle and Android app-blocking
    implementation.
-   Do not rewrite native blocking unless a verified defect requires it.

### Module 8 --- External non-AI API integration

**Status:** Implemented; Android debug build compiled successfully

-   Build a reusable API client/service boundary.
-   Add typed request/response models, serialization, timeout and error
    handling.
-   Add loading, empty, offline and failure states.
-   Add caching where appropriate.
-   Select one genuinely free, suitable, non-AI API only after checking
    its current free-tier limits, terms, authentication and reliability.
-   Keep API keys out of source control; use appropriate
    configuration/secrets handling.
-   Do not choose or integrate a provider without user approval.

### Module 9 --- Main app animation and interaction polish

**Status:** Implemented; targeted test and Android debug build passed

-   Consistent onboarding and authentication transitions.
-   Task completion and list transitions.
-   XP/achievement animations.
-   Chart and progress transitions.
-   Focus timer transitions.
-   Polished sheets, dialogs, loading skeletons and empty states.
-   Haptic feedback for meaningful actions.
-   Respect reduced-motion settings and maintain performance.
-   Avoid animation for its own sake.

### Module 10 --- Main app stabilization

**Status:** Implemented; stabilization tests and Android debug build passed

-   Review all user flows and CRUD operations.
-   Verify local persistence and migrations.
-   Verify offline behavior and lifecycle recovery.
-   Review navigation, accessibility and responsive layouts.
-   Resolve regressions and known defects.
-   Prepare a stable main app before beginning admin integration.
-   Run only the checks/builds authorized for this module.

## Stage B --- Separate Lockin Admin application

**Admin app direction:** A separate Flutter Web application with its own
project structure, routes and responsive administrative interface. It
must not be a hidden admin screen inside the user app.

### Module 11 --- Admin app foundation

**Status:** Implemented; Admin analysis, tests, and Web build passed

-   Create a separate Flutter Web project in an agreed repository
    location.
-   Establish responsive layout, navigation, theme and reusable
    components.
-   Add admin-authentication and role-authorization abstractions only;
    real Firebase authentication is deferred.
-   Define service/repository contracts for later backend integration.

### Module 12 --- Admin dashboard

**Status:** Implemented; Admin dashboard tests and Web build passed

-   Dashboard layout and KPI cards.
-   User, activity and feature-usage analytics views.
-   Charts and date filters.
-   Clearly label any temporary preview data; never present it as live
    production data.

### Module 13 --- User management

**Status:** Implemented; tests and Web build passed

-   User list, search, filters and detail view.
-   Account status and moderation workflow UI.
-   Activity overview.
-   Define privileged actions for later trusted server-side
    implementation.
-   Do not enable client-side self-assigned admin privileges.

### Module 14 --- Content and challenge management

**Status:** Implemented; Admin tests and Web build passed

-   Create, edit, publish/unpublish challenges.
-   Configure challenge duration and details.
-   Manage announcements and featured content.
-   Local development workflows backed by repository abstractions.

### Module 15 --- Reports and feedback

**Status:** Implemented; Admin tests and Web build passed

-   Feedback/report inbox.
-   Status filters and detail views.
-   Administrative notes and resolution workflow.
-   Preserve an audit trail design for later backend support.

### Module 16 --- Admin analytics and monitoring

**Status:** Implemented; Admin tests and Web build passed; Open Library fix and focused API tests passed

-   Registration, retention and engagement views.
-   Focus and feature-usage trends.
-   API/service error views where data becomes available.
-   Clearly distinguish unavailable metrics from zero values.

### Module 17 --- Admin app stabilization

**Status:** Not started

-   Verify navigation and workflows.
-   Responsive layout testing.
-   Loading, empty and error states.
-   Accessibility and usability review.
-   Prepare deployment configuration.
-   Do not connect Firebase yet.

## Stage C --- Firebase and backend integration

**Firebase is mandatory for the course deliverable.** The final system
must demonstrate Firebase Authentication, Cloud Firestore, Firebase
Analytics and Firebase Storage. The deliverable also requires
email/password login, signup, dashboard, CRUD operations and screenshots
of login, signup, dashboard and feature pages. Real-time updates and
profile page are optional in the supplied brief.

### Module 18 --- Firebase project setup and architecture

**Status:** Implemented; safe scaffolding/build verification complete; live Firebase connection blocked by missing project configuration

-   Create/configure Firebase project and register Android and web apps.
-   Configure environment-specific options.
-   Add Firebase SDKs only now.
-   Define Firestore collections, ownership and indexes.
-   Establish security rules and deployment approach.

### Module 19 --- Firebase Authentication

**Status:** Implemented; Android configuration verified and mocked tests passed; live Firebase authentication test pending authorized credentials

-   Email/password signup and login.
-   Logout and password reset.
-   Auth-state persistence and account lifecycle.
-   Create user profile on registration.
-   Connect existing auth UI/repositories to Firebase.
-   Admin authentication and verified role authorization.
-   Never trust a client-supplied admin flag.

### Module 20 --- Firestore integration

**Status:** Implemented; local/Firestore sync foundation and secure rules complete; live Firebase synchronization blocked on console rules/custom-claims provisioning

-   Persist user profiles and relevant application data.
-   Implement create/read/update/delete operations.
-   Enforce per-user data ownership.
-   Connect admin-managed data such as challenges and announcements.
-   Validate data and handle errors.

### Module 21 --- Offline-first synchronization

**Status:** Not started

-   Keep Drift/SQLite as the local database.
-   Add cloud synchronization and sync status.
-   Upload local changes and retrieve remote changes.
-   Handle conflicts, deletions, duplicate prevention and retries.
-   Handle offline/online transitions and partial failures.
-   Do not replace the existing local database with Firestore.

### Module 22 --- Firebase Storage

**Status:** Not started

-   Profile image uploads and replacement.
-   Organized per-user storage paths.
-   Upload progress and file validation.
-   Deletion and cleanup.
-   Storage security rules.

### Module 23 --- Firebase Analytics

**Status:** Not started

-   Track meaningful events such as signup, login, task completion,
    habit completion, focus-session completion and challenge
    participation.
-   Avoid sending passwords, private task names, notes or sensitive user
    content.
-   Validate events in Firebase tooling.

### Module 24 --- Admin and user app cloud integration

**Status:** Not started

-   Connect admin views to real backend data.
-   Enable authorized user-management workflows.
-   Connect challenge and announcement management.
-   Connect feedback/report management.
-   Add audit logging for privileged operations.
-   Use trusted server-side functions for privileged changes.

### Module 25 --- Notifications and real-time updates

**Status:** Not started

-   Firebase Cloud Messaging where appropriate.
-   Challenge, announcement and group notifications.
-   User notification preferences.
-   Real-time updates where useful.
-   Preserve existing local notification behavior and avoid duplicate
    notifications.

### Module 26 --- Backend security and API layer

**Status:** Not started

-   Firestore and Storage security rules.
-   Role-based access control.
-   Firebase App Check where appropriate.
-   Server-side validation and privileged operations.
-   Rate limiting where appropriate.
-   Cloud Functions for trusted operations.
-   Document REST endpoints if required by the instructor.
-   Do not describe direct Firestore SDK access as custom REST API
    development.

### Module 27 --- Full integration testing and security audit

**Status:** Not started

-   Authentication and account lifecycle.
-   User data isolation.
-   CRUD and synchronization.
-   Offline operation and conflict handling.
-   Storage and analytics.
-   API failures and recovery.
-   Admin authorization and unauthorized access.
-   Notifications and multi-device behavior.
-   Performance, crash and security testing.
-   Record actual results and unresolved limitations.

### Module 28 --- Final submission and documentation

**Status:** Not started

Prepare: - Project title and overview. - Group members, registration
numbers and contributions. - Frontend languages/tools. - Backend/cloud
technologies. - Feature descriptions. - Firebase services used. -
Architecture diagram. - Use-case diagram. - Data model and API
documentation. - Security/role model. - Testing results. - Setup and
installation instructions. - Actual screenshots: login, signup,
dashboard, feature pages and admin dashboard. - Final APK and admin
deployment/demo.

## Definition of done for every module

A module is complete only when: - Its stated scope is implemented. -
Existing functionality has not regressed. - Relevant persistence and
error states work. - No later-stage integration has been added
prematurely. - The agent reports exact files changed and checks actually
performed. - Known limitations and manual verification steps are
documented. - The user has reviewed and accepted the result.

## Current execution position

-   Existing Lockin app: implemented and pushed to GitHub.
-   Module 0: intentionally skipped.
-   **Next module: Module 1 --- Authentication-ready architecture.**
-   Firebase: deferred until Stage C, after the main app and admin app
    are built.
-   AI integration: excluded.
