# ClassControl Planning

Status: **planning complete, awaiting sign-off**. No application code exists. This document tracks decisions, feature status, risks and the planning sign-off checklist. Requirements: `docs/SPEC.md`. Technical design: `docs/ARCHITECTURE.md`. Delivery: `docs/IMPLEMENTATION_ROADMAP.md`.

## 1. Product summary

ClassControl is an Android academic organizer for students. It manages homework, assignments, projects, exams and study tasks; prompts a daily review at 14:45 (configurable); and shows upcoming deadlines, exams and pending work without cluttering the dashboard.

## 2. Approved decisions

| ID | Decision | Consequence |
| --- | --- | --- |
| A1 | Student-focused Android app | Single user role; no teacher/admin/parent flows |
| A2 | Local-first with manual export/import | No account, backend or sync in MVP |
| A3 | Spanish MVP, localization-ready | Spanish UI; all strings externalized |
| A4 | Polished UI, animations, optional SFX | Backgrounds and ambient music deferred |
| A5 | Daily review at 14:45, configurable, snooze, holiday exceptions | Reminder engine supports time changes, snooze and skipped days |
| A6 | No-task flow: 5-second countdown, then explicit confirmation | Never auto-confirms |
| A7 | Weekend reviews include pending tasks and study planning | Weekend flow differs from weekdays |
| A8 | User-created subjects; exam date mandatory, other details optional | Subject CRUD is MVP |
| A9 | Weekend study: select pending tasks and order them | `ReviewTaskEntity.position`; timed blocks deferred |
| A10 | MVP includes search, archive, quick task entry and review history | Advanced calendar and statistics deferred |
| A11 | Priority low/medium/high; difficulty deferred | Three-level enum only |
| A12 | Completed tasks retained until the user deletes them | No automatic cleanup |
| A13 | Free test APK initially | Play Store and monetization undecided |
| A14 | Password-encrypted backups | PBKDF2-HMAC-SHA256 + AES-256-GCM |
| A15 | API 26 minimum, phones first, tablet adaptable later | `minSdk` 26 confirmed |

Approved improvements: confirm before deleting tasks; restore archived tasks; validate backups before restoring; prevent accidental overwrite on import; quick actions to complete/postpone; configurable home screen; helpful empty states; consistent and performant transitions.

## 3. Decision log

Status legend: **APPROVED**, **PROPOSED**, **DEFERRED**, **OPEN**.

| ID | Decision | Status | Notes |
| --- | --- | --- | --- |
| D1 | Primary user | APPROVED | Student only |
| D2 | Core workflow | APPROVED | Daily review, tasks, deadline overview |
| D3 | Data model | APPROVED | See `ARCHITECTURE.md`; ordered review selections |
| D4 | OCR | DEFERRED | Future |
| D5 | Reminders | APPROVED (product) + PROPOSED (exactness) | Exact alarm with inexact fallback |
| D6 | Data ownership | APPROVED | Local-first, manual encrypted export/import |
| D7 | Privacy | APPROVED (policy) | No internet permission proposed, no analytics |
| D8 | Device support | APPROVED | API 26+, phone-first |
| D9 | Language | APPROVED | Spanish MVP, localization-ready |
| D10 | Distribution | APPROVED (test APK) + OPEN (future) | Play Store and monetization later |
| D11 | Design and experience | APPROVED (UI, motion, SFX) / DEFERRED (backgrounds, music) | |
| D12 | Tooling | PROPOSED | See `ARCHITECTURE.md` |
| D13 | Backup format | APPROVED | Versioned JSON, password-encrypted |
| D14 | OCR languages | DEFERRED | Follows D4 |

Questions:

| ID | Question | Status |
| --- | --- | --- |
| Q1 | Behavior after the 5-second countdown | APPROVED: explicit confirmation |
| Q2 | Weekend "decide what to study" | APPROVED: select and order pending tasks |
| Q3 | Review configurability, snooze, holidays | APPROVED |
| Q4 | Subjects and exam fields | APPROVED |
| Q5 | Experience features in MVP | APPROVED: polish, animations, SFX; backgrounds/music deferred |

## 4. Feature status summary

Full matrix in `docs/SPEC.md` §4.

- **APPROVED for MVP**: task CRUD (subject, type, priority, deadline), user-created subjects, weekday and weekend reviews, quick multi-task entry, no-task confirmation, ordered weekend study, search, archive and restore, review history, configurable 14:45 reminder with snooze and holidays, dashboard with configurable sections, helpful empty states, quick complete/postpone, encrypted backups, Spanish UI, animations and optional SFX.
- **PROPOSED**: deadline/exam reminders, task filters, duplicate task; technical defaults T1, T4, T5, T9, T10 in `ARCHITECTURE.md`.
- **DEFERRED**: attachments, subtasks, recurring tasks, weekly/monthly calendar, exam study plans, workload estimation, timed study blocks, estimated duration, difficulty, widgets, voice entry, OCR, statistics, advanced themes, cloud sync, ambient music, custom backgrounds.
- **OPEN (future only)**: Play Store/monetization, merge import, cloud-sync trigger, OCR engine, attachment storage, tablet adaptation timeline.

## 5. Risk register

| ID | Risk | Impact | Mitigation |
| --- | --- | --- | --- |
| R1 | Ordered study selection is hard to use | Medium | Drag handles plus accessible up/down actions |
| R2 | OCR accuracy/privacy | Low for MVP (deferred) | On-device engine with review step when revisited |
| R3 | Exact alarms, Doze and notification permission | High: review may not fire | Exact when permitted, inexact fallback, catch-up, reschedule on boot/timezone |
| R4 | Room migrations or data loss | High | `exportSchema`, migration tests, backup before upgrade |
| R5 | Student data privacy (possibly minors) | High | Minimal data, no analytics, no internet, user-controlled deletion |
| R6 | Scope creep | High | Status labels and explicit MVP boundary |
| R7 | External NTFS drive slows or breaks Gradle builds | Medium | Build on internal disk or ext4 worktree |
| R8 | Compose/Material 3 dependency churn | Low/Medium | Version catalog, pinned stable versions |
| R9 | No test device or emulator matrix | Medium | Agree target devices before implementation |
| R10 | Battery use from alarms and media | Medium | One daily alarm, lifecycle-aware SFX |
| R11 | Licensing of sounds | Medium | Licensed or original assets, provenance recorded |
| R12 | Time-zone/DST and device-off edge cases | Medium | Centralized clock, tests, catch-up prompt |
| R13 | Notification fatigue or dashboard overload | Medium | One daily prompt, capped cards, configurable home |
| R14 | Accessibility gaps | Medium | System settings respected, TalkBack and large-font checks |
| R15 | Backup corruption or version mismatch | Medium (was High) | Authenticated encryption, validation, atomic replace |
| R16 | OEM battery killers block reminders | Medium | Guidance screen, battery-optimization exemption only if needed |
| R17 | Lost backup password is unrecoverable | High | Explicit warning, password confirmation, no false recovery promise |
| R18 | Import replaces existing data | High | Preview, destructive confirmation, pre-import safety copy, transaction |
| R19 | Configurable home recreates clutter | Low/Medium | Five-card section limit, at least one section visible, sensible defaults |

## 6. Genuinely unresolved future decisions

None block implementation. Future items: Play Store release and monetization; deadline/exam reminders (PROPOSED); task filters and duplication (PROPOSED); merge import (DEFERRED); cloud-sync trigger (DEFERRED); OCR engine (DEFERRED); attachment storage (DEFERRED); tablet adaptation timeline (later); separate weekday/weekend review times (PROPOSED).

## 7. Planning sign-off checklist

| Check | Evidence | Status |
| --- | --- | --- |
| Product purpose and actor defined | Brief + A1 | Pass |
| Core flows defined | SPEC FR-3, FR-4 | Pass |
| MVP boundary explicit | SPEC §4, PLANNING §4 | Pass |
| Acceptance criteria measurable | SPEC AC-1.1 to AC-11.5 | Pass |
| Data model defined | ARCHITECTURE §4 | Pass |
| Backup encryption and import safety | SPEC FR-7, ARCHITECTURE §7 | Pass |
| Notification reliability and DST | SPEC FR-6, ARCHITECTURE §5-6 | Pass |
| Privacy policy | ARCHITECTURE §8 | Pass |
| Migrations | ARCHITECTURE §12 | Pass |
| Automated test strategy | ARCHITECTURE §13, ROADMAP | Pass |
| Milestone entry/exit criteria | ROADMAP §3 | Pass |
| Documentation limits | `./scripts/check_md_limits.sh` | Pass |
| No code or Android project created | Workspace contains only docs and scripts | Pass |

Real blockers: none functional. Implementation requires explicit user approval and M0 environment verification (JDK, Android SDK, Gradle, device/emulator).

## 8. Next steps

1. User signs off this planning package.
2. Start M0 of `docs/IMPLEMENTATION_ROADMAP.md`: environment verification and project setup.
3. Keep SPEC/ARCHITECTURE/ROADMAP updated as the single source of truth during implementation.

No implementation starts until the user approves.
