# ClassControl Architecture

Technical design for the MVP. Requirements: `docs/SPEC.md`. Decisions and risks: `docs/PLANNING.md`. Delivery order: `docs/IMPLEMENTATION_ROADMAP.md`.

## 1. Constraints

- Android, Kotlin, single student user, offline-first, local data.
- API 26 minimum; phones first, tablet-adaptable UI later.
- No backend, accounts or cloud in MVP.
- Spanish UI, localization-ready.
- Free test APK initially; Play Store and monetization undecided.
- Minimal dependency set; avoid complexity the MVP does not need.

## 2. Stack evaluation

| Component | Verdict | Justification |
| --- | --- | --- |
| Kotlin | Adopt | First-class Android language; coroutines and Flow fit local reactive data. |
| Jetpack Compose + Material 3 | Adopt | Declarative UI, animation APIs, theming, accessibility semantics. |
| MVVM + unidirectional data flow | Adopt | Testable ViewModels exposing immutable `StateFlow` UI state; repository as data boundary. |
| Room | Adopt | Relational data, compile-time queries, migrations and Flow support. |
| DataStore (Preferences) | Adopt for settings | Small key/value settings; not a task database. |
| WorkManager | Adopt for deferrable work | Inexact reminder fallback, retryable maintenance; survives process death. |
| AlarmManager | Adopt for the daily review | Only reliable wall-clock trigger; exact when permitted, inexact fallback. |
| OCR | Defer | Future feature; not needed for the MVP. |
| Hilt/Dagger | Reject for MVP | Manual constructor injection through `AppContainer` is enough for one module. Revisit if modules grow. |
| Retrofit/OkHttp | Reject | No network in MVP. |
| Media3 | Reject | Ambient music deferred; short SFX use `SoundPool`. |
| Firebase/Analytics/Crashlytics | Reject | Privacy: no analytics or tracking; no internet permission. |
| Paging | Reject | Student data volumes are small; plain Room lists suffice. |

Additional libraries: Navigation Compose, `kotlinx-datetime` (dates and time zones), `kotlinx-serialization-json` (backup payload), Kotlin coroutines and lifecycle ViewModel Compose. Tests: JUnit, `kotlinx-coroutines-test`, Turbine, Room testing, Compose UI test, Robolectric, Macrobenchmark for animation/startup checks.

## 3. App structure

Single Gradle module (`:app`). Packages by feature plus shared core:

```text
com.classcontrol.app/
├── ClassControlApp.kt
├── MainActivity.kt
├── di/AppContainer.kt
├── core/
│   ├── database/     entities, DAOs, AppDatabase, converters, migrations
│   ├── datastore/    SettingsRepository
│   ├── clock/        Clock, DateTimeProvider
│   ├── notifications/ scheduler, channels, receivers
│   ├── backup/       models, crypto, exporter, importer, schema migrations
│   ├── designsystem/ theme, motion tokens, reusable components
│   └── ui/           navigation, root scaffold
└── feature/
    ├── today/        dashboard and home customization
    ├── tasks/        list, detail, edit, archive
    ├── subjects/
    ├── review/       weekday, weekend, no-task countdown, ordered study
    ├── history/
    └── settings/
```

Layers: Compose screen → ViewModel (`StateFlow<UiState>`) → repository → Room/DataStore/system services. Use cases only for genuinely complex logic: review scheduling, alarm calculation and backup import.

Manual dependency injection: `AppContainer` created in `Application` and passed to ViewModels through factories. No annotation processing beyond Room (KSP).

## 4. Data model

Room database entities:

| Entity | Key fields | Notes |
| --- | --- | --- |
| `SubjectEntity` | `id`, `name`, `colorKey`, `createdAt`, `updatedAt` | Unique normalized-name index |
| `TaskEntity` | `id`, `title`, `description`, `subjectId`, `type`, `priority`, `dueDate`, `dueTime`, `notes`, `status`, `isArchived`, `createdAt`, `updatedAt`, `completedAt` | FK to subject; indices on `subjectId`, `dueDate`, `(status, isArchived)` |
| `ReviewEntity` | `id`, `date`, `flow`, `outcome`, `startedAt`, `completedAt` | One row per review; index on `(date, flow)` |
| `ReviewTaskEntity` | `reviewId`, `taskId`, `kind`, `position` | `kind` = ADDED or SELECTED; composite key; `position` orders weekend study selections |
| `HolidayEntity` | `date`, `label` | Unique date index |

Enums: `TaskType` (HOMEWORK, ASSIGNMENT, PROJECT, EXAM, STUDY), `TaskStatus` (PENDING, COMPLETED), `Priority` (LOW, MEDIUM, HIGH), `ReviewFlow` (WEEKDAY, WEEKEND), `ReviewOutcome` (COMPLETED, NO_TASKS, PENDING), `ReviewTaskKind` (ADDED, SELECTED).

Storage: calendar dates as `epochDay: Long`, timestamps as UTC epoch milliseconds, optional times as minutes since midnight. Converters live in `core/database`.

Deferred entities: attachments, subtasks, recurrence rules, study blocks, difficulty and estimated duration. Adding them later requires a Room migration.

Settings in DataStore: weekday review time, weekend review time, SFX enabled, home sections visible and order, snooze count, notification permission acknowledged, last review prompt date.

Retention: no cleanup job deletes completed tasks. Archive is a manual flag; deletion is explicit and confirmed.

## 5. Key flows

### Review

1. The scheduler posts a notification at the configured time.
2. The notification opens `ReviewScreen` (or the app offers catch-up when opened later).
3. Weekday: quick multi-task entry; if no tasks, 5-second countdown → explicit confirmation.
4. Weekend: pending task list; the student selects tasks, orders them and can add tasks.
5. Saving writes tasks, `ReviewEntity` and ordered `ReviewTaskEntity` rows in one transaction.

Countdown state machine: `Idle → CountingDown(5s) → AwaitingConfirmation → Completed | Cancelled`. It is driven by a ViewModel coroutine, cancellable, and never auto-confirms.

### Quick actions

- Complete: sets status and timestamp; undo restores the previous state.
- Postpone: moves the due date one day later, or sets tomorrow when there is no due date; undo restores the previous date.
- Archive/restore: toggles `isArchived`; archived tasks stay in backups and in the "Archivadas" screen.

### Reminder scheduling

- Compute the next trigger from the configured local time, date, weekday/weekend flow and holidays.
- If `AlarmManager.canScheduleExactAlarms()`, use `setExactAndAllowWhileIdle`; otherwise `setAndAllowWhileIdle` plus a WorkManager fallback.
- On fire: the receiver checks holidays, posts the notification and schedules the next occurrence.
- Reschedule on `BOOT_COMPLETED`, `TIMEZONE_CHANGED`, `TIME_SET` and `MY_PACKAGE_REPLACED`.
- Snooze is a notification action with a capped count (15 minutes, up to 3 times; PROPOSED values); it does not shift the next day's schedule.
- No repeating alarms: one occurrence at a time.

## 6. Date and time

- Use `kotlinx-datetime`: `LocalDate`, `LocalTime`, `TimeZone.currentSystemDefault()`.
- Review times are wall-clock settings; recompute triggers after time-zone or time changes.
- DST gaps and overlaps are resolved by `ZonedDateTime` and covered by unit tests. A missed trigger is caught up when the app opens.
- Due dates are date-only, so they do not shift across time zones. Timestamps are stored in UTC.

## 7. Backup format and encryption

Outer envelope (authenticated, not secret):

```json
{
  "format": "classcontrol-backup",
  "schemaVersion": 1,
  "appVersion": "x.y.z",
  "exportedAt": "2026-01-01T12:00:00Z",
  "kdf": { "name": "PBKDF2-HMAC-SHA256", "iterations": 600000, "salt": "base64" },
  "cipher": { "name": "AES-256-GCM", "nonce": "base64" },
  "payload": "base64 ciphertext+tag"
}
```

- **KDF**: PBKDF2-HMAC-SHA256 with a random 16-byte salt and at least 600,000 iterations, using the platform provider (no new dependency). The iteration count is stored in the file so future devices can raise it without breaking old backups.
- **Cipher**: AES-256-GCM with a random 12-byte nonce. The canonical header (format, schema version, app version, exportedAt, KDF and cipher parameters) is authenticated as additional data, so metadata tampering fails decryption.
- **Password**: entered twice on export, never stored, minimum length enforced, no recovery. Import asks for it once.
- The decrypted payload contains subjects, tasks, reviews, review tasks, holidays and settings.
- `schemaVersion` is independent from the Room version. Each version has an explicit migration or is rejected. Unknown fields are ignored.
- Import validates JSON shape, referential integrity and counts after decryption. Invalid references abort the import.
- The file is never partially applied: data replacement happens in one Room transaction.
- Overwrite protection: the student must confirm a destructive replace after the preview, and an encrypted safety copy is written to app-private storage before the transaction. It is deleted after a successful import and kept after a failure.
- Merge import is DEFERRED; MVP replaces data only.

## 8. Privacy and security

- **No `INTERNET` permission in the MVP.** Data can only leave the device through a user-initiated encrypted export.
- No analytics, ads or third-party trackers.
- Notifications show generic text, not task titles, to avoid leaking academic data on the lock screen.
- Data lives in app-private storage; backups go to user-selected locations.
- Backups are always password-encrypted with authenticated encryption.
- Deletion is user-controlled. Uninstalling removes local data, so the UI encourages exporting first.
- The password is never written to disk or logs.

## 9. Offline-first

Room is the single source of truth. Every feature works without network: no caches to invalidate and no sync conflicts. If cloud sync is added later, it must be an explicit layer, not retrofitted into the UI.

## 10. Accessibility

- Material 3 semantics, content descriptions and logical focus order.
- Minimum 48dp touch targets, contrast-checked subject colors, support for 200% font scale.
- Respect system "remove animations"; keep SFX optional.
- TalkBack pass for review, task form and countdown.

## 11. Battery

- One daily alarm plus a small number of deadline reminders, not polling.
- WorkManager for deferrable jobs; no foreground service in the MVP.
- SFX through `SoundPool`, released with the lifecycle.
- Measure idle drain on a real device before release.

## 12. Migrations

- Room `exportSchema = true`; every schema change gets a version bump and an explicit `Migration`.
- Never use `fallbackToDestructiveMigration` in release builds.
- Migration tests use `MigrationTestHelper` with exported schemas.
- Backup schema migrations are separate and tested with fixtures from each version.
- Document compatibility between app version, Room version and backup schema version.

## 13. Testing strategy

| Level | Scope |
| --- | --- |
| Unit | Next-trigger calculation (weekday/weekend, holidays, DST, timezone), snooze, countdown state machine, backup serialization/validation/migration, encryption round-trip, wrong password and tamper rejection, repository logic |
| ViewModel | `UiState` transitions with Turbine and a fake clock; home configuration; quick actions |
| DAO / database | Room queries, relations and migrations (instrumented) |
| Compose UI | Review flow, no-task countdown, ordered weekend selection, task CRUD, archive/restore, home customization, accessibility semantics |
| Receiver / scheduler | Robolectric for boot, timezone and alarm receivers |
| Performance | Macrobenchmark for startup and navigation transitions |
| Manual | Notification permission, Doze, OEM battery savers, reboot, timezone change, TalkBack, large fonts, import failure rollback |

CI: unit tests and lint on every change; instrumented tests on an emulator or device.

## 14. Technical decision status

| ID | Decision | Status |
| --- | --- | --- |
| T1 | Manual DI instead of Hilt | PROPOSED |
| T2 | `minSdk` 26, latest stable target, phone-first | APPROVED |
| T3 | Versioned JSON backup with independent schema version | APPROVED |
| T4 | No internet permission in MVP | PROPOSED |
| T5 | Exact alarm with inexact fallback | PROPOSED |
| T6 | Weekend study selection ordered by the student; timed blocks deferred | APPROVED |
| T7 | Password-encrypted backups (PBKDF2-HMAC-SHA256 + AES-256-GCM) | APPROVED |
| T8 | Priority low/medium/high; difficulty and estimated duration deferred | APPROVED |
| T9 | Replace-only import with confirmation and safety copy | PROPOSED |
| T10 | Separate weekday/weekend review times | PROPOSED |
| T11 | Home sections configurable (visibility and order) | APPROVED |
