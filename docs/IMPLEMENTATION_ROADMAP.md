# ClassControl Implementation Roadmap

Milestones for the MVP. Planning only: no code is written until the user approves the scope. Requirements: `docs/SPEC.md`. Technical design: `docs/ARCHITECTURE.md`.

## 1. Principles

- Deliver vertical slices: data, ViewModel and UI for each feature, with tests.
- Do not start a milestone until its entry criteria are met.
- DEFERRED features are not built; PROPOSED features need approval first.
- Run `./scripts/check_md_limits.sh` after documentation changes.
- Keep the app installable from the first milestone onward.

## 2. Overview

| Milestone | Scope | Depends on | Effort |
| --- | --- | --- | --- |
| M0 | Environment verification and project setup | User approval | S |
| M1 | Foundations: design system, navigation, Room, DataStore, clock | M0 | M |
| M2 | Subjects and tasks, quick actions, deletion safety | M1 | L |
| M3 | Dashboard, lists, search, archive, home customization, empty states | M2 | M |
| M4 | Review flows, quick entry, ordered weekend study, history | M2 | L |
| M5 | Reminders, notifications, snooze and holidays | M1, M4 | L |
| M6 | Encrypted backup, restore safety and migrations | M2 | M |
| M7 | Polish, SFX, accessibility, performance and release candidate | M3-M6 | M |

## 3. Milestones

### M0 - Environment and project setup

- **Entry**: user approves this planning package.
- **Scope**: verify JDK, Android SDK, Gradle and emulator/device; use an internal-disk workspace if the external NTFS drive causes problems (R7); create the Android project with `minSdk` 26, version catalog, package structure and CI skeleton.
- **Tests**: project builds; empty unit test and lint run.
- **Exit**: clean build, documented tool versions, no dependency beyond the approved set.

### M1 - Foundations

- **Entry**: M0 exit criteria met.
- **Scope**: Material 3 theme and motion tokens; navigation shell (Hoy, Tareas, Más); Room database skeleton; DataStore settings; `Clock`/`DateTimeProvider`; `AppContainer` manual DI.
- **Tests**: clock abstraction unit tests; Compose navigation smoke test; DataStore persistence test.
- **Exit**: app runs offline with empty screens and a green test suite.

### M2 - Subjects and tasks

- **Entry**: M1 exit criteria met.
- **Scope**: subject CRUD with colors; task CRUD with required and optional fields; types, three-level priority and statuses; exam-date validation; quick complete/postpone with undo; confirmed deletion; completed-task retention.
- **Tests**: DAO and relation tests; repository tests; ViewModel state tests; Compose UI tests for create/edit/complete/postpone/delete; exam validation; undo behavior.
- **Exit**: all FR-1 and FR-2 acceptance criteria pass on a device.

### M3 - Dashboard, lists, search, archive and home

- **Entry**: M2 exit criteria met.
- **Scope**: Hoy dashboard with capped cards; upcoming deadlines and exams; pending overview; task filters; search; archive and restore; configurable home sections (visibility and order); helpful empty states.
- **Tests**: queries for upcoming and pending; card-limit test; search behavior; archive/restore; home configuration persistence and minimum-one-section rule; empty-state UI.
- **Exit**: FR-5 and FR-9 acceptance criteria pass; every card navigates correctly.

### M4 - Review flows, quick entry, ordered study and history

- **Entry**: M2 exit criteria met.
- **Scope**: weekday review with quick multi-task entry; no-task 5-second countdown and explicit confirmation; weekend review with pending tasks, ordered study selection and task entry; review history.
- **Tests**: countdown state machine (cancel, confirm, no auto-confirm); multi-entry transaction; ordered selection persistence and reorder; history records; Compose tests for both flows.
- **Exit**: FR-3, FR-4 and FR-10 acceptance criteria pass; killing the app mid-review loses nothing already saved.

### M5 - Reminders and notifications

- **Entry**: M1 and M4 exit criteria met.
- **Scope**: alarm scheduler with exact/inexact strategy; notification channels; permission request and denial handling; snooze; holiday exceptions; reschedule on boot, timezone and time changes; missed-review catch-up; fatigue caps; deadline/exam reminders only if approved.
- **Tests**: next-trigger unit tests (weekday/weekend, holiday, DST, timezone change); snooze cap and day-boundary catch-up; Robolectric receiver tests; manual tests for permission denial, Doze, reboot and OEM battery savers.
- **Exit**: the review fires reliably at the configured time on test devices; fallback and catch-up work.

### M6 - Encrypted backup, restore and migrations

- **Entry**: M2 exit criteria met.
- **Scope**: password-encrypted export/import through the Storage Access Framework; PBKDF2 + AES-GCM; validation, preview, destructive confirmation and pre-import safety copy; atomic replace; older backup schema migration; Room migration tests.
- **Tests**: round-trip of all entities; wrong password; tampered file; missing references; older schema fixture; interrupted import; no storage permission requested; restore on a clean install.
- **Exit**: FR-7 acceptance criteria pass and a manual restore reproduces the data.

### M7 - Polish and release candidate

- **Entry**: M3-M6 exit criteria met.
- **Scope**: consistent transitions and animations; optional SFX; accessibility pass (TalkBack, 200% fonts, reduced motion, contrast); performance and battery profiling; final Room migration check; release build; privacy/about screen.
- **Tests**: full regression suite; manual device matrix; accessibility checks; Macrobenchmark transitions/startup; idle battery measurement.
- **Exit**: all MVP acceptance criteria pass; no known data-loss or reminder-reliability bug; documentation validated.

## 4. Dependencies and parallel work

- M0 → M1 → M2 is the critical path.
- M3 and M4 run in parallel after M2.
- M5 depends on M4 (review screen) and M1 (scheduler foundations).
- M6 runs in parallel with M5 after M2.
- M7 is last, but accessibility and performance checks run continuously.

## 5. Deferred backlog (not scheduled)

Attachments, subtasks, recurring tasks, weekly/monthly calendar, exam study plans, workload estimation, timed study blocks, estimated duration, difficulty, widgets, voice entry, OCR, statistics, advanced themes, cloud sync, merge import, ambient music and custom backgrounds. Each needs a new approval, specification and architecture note.

## 6. Definition of done

- Milestone acceptance criteria pass with evidence (test output or device checklist).
- No new dependency without justification in `docs/ARCHITECTURE.md`.
- Room schema exported and migrations tested when the schema changes.
- Backup schema updated and tested when entities change.
- Accessibility checked for new screens.
- Markdown documentation updated and validated.
