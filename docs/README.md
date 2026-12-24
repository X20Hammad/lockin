# Lockin documentation

This directory is the documentation index for Lockin and Lockin 2.0. Start with the project handoff if you are new to the branch or resuming work.

## Start here

| Document | Purpose |
| --- | --- |
| [LOCKIN_2_0_PROJECT_CONTEXT.md](LOCKIN_2_0_PROJECT_CONTEXT.md) | Verified handoff: product, original features, Lockin 2.0 vision, branches, design status, architecture, Firebase/Supabase status, offline/privacy, monetization, admin, testing, release, debt, current phase, agent rules, and key files. |
| [design_system/README.md](design_system/README.md) | Lockin 2.0 design direction, "The Quiet Ledger", decisions, and definition of done for UI modules. |
| [planning/PROJECT_ROADMAP.md](planning/PROJECT_ROADMAP.md) | Historical Lockin expansion roadmap (Stages A–C, original app and admin modules). Status entries are historical records and may lag the current branch. |

## Design system (source of truth for Lockin 2.0 UI)

| Document | Purpose |
| --- | --- |
| [design_system/FOUNDATIONS.md](design_system/FOUNDATIONS.md) | Finalized semantic colour system; finalized typography system (families, weights, exact scale, numeric/control typography, scaling, Flutter `TextTheme` mapping, custom tokens); finalized spacing, dimensions, and layout system (tokens, page margins, component dimensions, touch targets, responsive rules, per-screen layout specs, Flutter layout contract, consistency checklist); radius/elevation, motion, iconography, accessibility, and voice. |
| [design_system/COMPONENTS.md](design_system/COMPONENTS.md) | Page scaffolds, navigation, rows, buttons, forms, data display, overlays, shared states, and screen patterns with dimensions aligned to `FOUNDATIONS.md` section 4. |
| [design_system/IMPLEMENTATION_CONSTRAINTS.md](design_system/IMPLEMENTATION_CONSTRAINTS.md) | Audit of the Flutter implementation before Lockin 2.0 migration, constraints C1–C25, phased migration order, verification plan, current Module 1.13 status note and known baseline/debt notes, and open decisions (including the 40×48 calendar day-cell exception at 320px). |
| [design_system/README.md](design_system/README.md) | Design direction summary, status, decision log, and how to use the specification. |

## Setup and backend

| Document | Purpose |
| --- | --- |
| [setup/FIREBASE_SETUP.md](setup/FIREBASE_SETUP.md) | FlutterFire registration for the mobile Android app and Admin Web app, Firebase Console services, rules deployment, and readiness boundaries. |

## Implementation notes (historical module records)

These notes record implemented expansion modules from the original expansion roadmap. They may describe the previous blue/cyan UI; where they conflict with `design_system/`, the design system is the source of truth for Lockin 2.0. Module 17 (Admin stabilization) and Modules 21–28 (offline sync, Storage, Analytics, Admin cloud integration, notifications, backend security, integration testing, final submission) are not started and have no implementation notes.

| Module | Note |
| --- | --- |
| 8 | [implementation/MODULE_8_IMPLEMENTATION.md](implementation/MODULE_8_IMPLEMENTATION.md) — Open Library Study Hub, offline Money Manager, privacy and offline notes. |
| 9 | [implementation/MODULE_9_IMPLEMENTATION.md](implementation/MODULE_9_IMPLEMENTATION.md) — motion, reduced motion, haptics, loading skeletons. |
| 10 | [implementation/MODULE_10_IMPLEMENTATION.md](implementation/MODULE_10_IMPLEMENTATION.md) — stabilization audit, known limitations, release-readiness assessment. |
| 11 | [implementation/MODULE_11_IMPLEMENTATION.md](implementation/MODULE_11_IMPLEMENTATION.md) — separate Admin Flutter Web foundation and demo auth/roles. |
| 12 | [implementation/MODULE_12_IMPLEMENTATION.md](implementation/MODULE_12_IMPLEMENTATION.md) — Admin demo dashboard. |
| 13 | [implementation/MODULE_13_IMPLEMENTATION.md](implementation/MODULE_13_IMPLEMENTATION.md) — Admin demo user management. |
| 14 | [implementation/MODULE_14_IMPLEMENTATION.md](implementation/MODULE_14_IMPLEMENTATION.md) — Admin demo content and challenge management. |
| 15 | [implementation/MODULE_15_IMPLEMENTATION.md](implementation/MODULE_15_IMPLEMENTATION.md) — Admin demo reports and feedback. |
| 16 | [implementation/MODULE_16_IMPLEMENTATION.md](implementation/MODULE_16_IMPLEMENTATION.md) — Admin demo analytics and monitoring. |
| 18 | [implementation/MODULE_18_IMPLEMENTATION.md](implementation/MODULE_18_IMPLEMENTATION.md) — Firebase foundation in both Flutter projects, deny-all rules. |
| 19 | [implementation/MODULE_19_IMPLEMENTATION.md](implementation/MODULE_19_IMPLEMENTATION.md) — Firebase Email/Password authentication, verification, guest mode, config status. |
| 20 | [implementation/MODULE_20_IMPLEMENTATION.md](implementation/MODULE_20_IMPLEMENTATION.md) — authenticated Firestore profile/commitments/completions sync boundary, rules, Admin claim check and read-only users provider. |

## Testing reports

| Document | Purpose |
| --- | --- |
| [testing/OPEN_LIBRARY_API_TEST_REPORT.md](testing/OPEN_LIBRARY_API_TEST_REPORT.md) | External API inventory, Android request configuration, original failure analysis, and API test outcomes for Open Library. |
| [testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md](testing/RUNTIME_RECOVERY_AND_ANDROID_VERIFICATION.md) | Module 1.13 runtime-recovery root causes/fixes (Firebase guest startup, shell navigation height, migration upgrades), verification commands/results, headless `Pixel_4` Android emulator cold-boot/APK verification, and remaining physical-device checks. |

## Other repository references

- Root [README.md](../README.md): project overview, local development, and Android Focus app-blocking disclosure.
- Root [AGENTS.md](../AGENTS.md): agent workflow, Lockin 2.0 direction, branch discipline, design-doc source of truth, and reporting rules.
- [admin/README.md](../admin/README.md): separate Admin Flutter Web app setup, demo auth, routes, modules, and Firebase status.
- `ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md` is Flutter's generated asset boilerplate and is intentionally left in place.

## Documentation audit decisions (Module 1.3)

- Supporting documents were grouped under `docs/setup/`, `docs/implementation/`, `docs/testing/`, `docs/planning/`, and `docs/design_system/`; no useful documentation was deleted.
- Documentation links in the root README, Admin README, design-system README, and this index were updated for the new paths.
- The root `PROJECT_ROADMAP.md` moved to `docs/planning/PROJECT_ROADMAP.md`; `AGENTS.md` remains at the repository root because agents must read it before any code change.
- Historical module notes were preserved verbatim as records of what was implemented at the time; they are not updated to the Lockin 2.0 visual language.
- Root `New Text Document.txt` (empty) and `flutter_01.png` (empty) are tracked scratch files unrelated to documentation and were left untouched. `Lockin_Final_Project_Report.docx` is the owner's project report and was also left untouched.
- Status vocabulary used across Lockin 2.0 docs: **Confirmed/implemented** (verified in code/configuration), **Approved design decision** (specified, not yet implemented), **Planned/future** (agreed direction, not started), **Unresolved/needs decision** (no approved choice recorded).
