# ClassControl Specification

Functional requirements and acceptance criteria. Status labels: **APPROVED** (confirmed by the user), **PROPOSED** (recommended, awaiting approval), **DEFERRED** (future), **OPEN** (decision needed). Technical design: `docs/ARCHITECTURE.md`. Decisions and risks: `docs/PLANNING.md`. Delivery: `docs/IMPLEMENTATION_ROADMAP.md`.

## 1. Scope and actors

- Single actor: **student**. No teacher, parent or administrator roles in MVP.
- Platform: Android API 26 minimum, phones first, tablet-adaptable UI later.
- Offline-first, local data, no accounts.
- Language: Spanish MVP, localization-ready.
- Distribution: free test APK initially; Play Store and monetization undecided.
- Out of scope for MVP: accounts, cloud sync, OCR, voice entry, widgets, statistics, advanced calendar, ambient music, custom backgrounds.

## 2. Terminology

| Term | Meaning |
| --- | --- |
| Task | Homework, assignment, project, exam or study item |
| Subject | User-created course, for example "Matemáticas", with a color |
| Review | Daily check-in at the configured time (default 14:45) |
| Weekday review | Monday-Friday flow to register what teachers assigned |
| Weekend review | Saturday-Sunday flow to review pending work and plan study |
| Holiday exception | A date on which the daily review does not fire |
| Archived task | Task hidden from default lists but restorable |

## 3. Functional requirements

### FR-1 Subjects (APPROVED)

The student can create, edit and delete subjects. Each subject has a name and a color.

- AC-1.1 Names are required, trimmed and unique ignoring case.
- AC-1.2 Colors come from a predefined accessible palette.
- AC-1.3 Deleting a subject with tasks requires reassigning them or cancelling.
- AC-1.4 Changes are visible immediately across the app.
- AC-1.5 (PROPOSED) If no subject exists, the task form offers inline subject creation.

### FR-2 Task management (APPROVED)

The student can create, edit, complete, reopen, postpone, archive, restore and delete tasks.

Required fields: title, subject, type and status. Type is homework, assignment, project, exam or study. Due date is optional except for exams, where it is mandatory. Optional fields: description, notes, priority and due time. Priority has exactly three values: **low, medium, high**. Difficulty and estimated duration are DEFERRED.

- AC-2.1 A task cannot be saved without title and subject.
- AC-2.2 An exam cannot be saved without a due date.
- AC-2.3 Changes persist after restart and work offline.
- AC-2.4 Completing sets a timestamp; reopening clears it.
- AC-2.5 Deleting requires an explicit confirmation naming the task; deletion is irreversible (archive is the recoverable option).
- AC-2.6 Completed tasks are retained until the student deletes them; no automatic deletion ever occurs.
- AC-2.7 Priority exposes exactly low, medium and high.
- AC-2.8 Quick actions from a list complete a task or postpone it by one day (tomorrow if it has no due date), with an undo action.
- AC-2.9 Task lists can be filtered by subject, type and status (filters PROPOSED).
- AC-2.10 A due time cannot be set without a due date.

### FR-3 Weekday review (APPROVED)

Monday-Friday at the configured time (default 14:45), the app prompts the student to review what teachers assigned that day.

Flow:

1. Notification or in-app prompt opens the review screen.
2. Quick multi-task entry: the student registers one or more tasks with all relevant details without leaving the flow.
3. If no tasks exist, a **5-second countdown** runs, then the student must explicitly confirm that there was no homework. The countdown can be cancelled.
4. The outcome is stored in the review history.

- AC-3.1 The countdown is visible and cancellable; no automatic confirmation happens.
- AC-3.2 Confirmation is required before the review closes as "no tasks".
- AC-3.3 Multiple tasks can be added in one review session.
- AC-3.4 The review can be dismissed and resumed later the same day.
- AC-3.5 A holiday exception suppresses the reminder for that date.

### FR-4 Weekend review (APPROVED)

Saturday and Sunday at the configured time, the app prompts the student to review pending work and decide what to study. Adding tasks is allowed.

- AC-4.1 Pending tasks are grouped by due date and subject.
- AC-4.2 The student selects pending tasks and orders them; the selection and order are persisted.
- AC-4.3 Tasks can be added from the weekend flow.
- AC-4.4 Finishing records the outcome (pending count, ordered selection, tasks added).
- AC-4.5 Timed study blocks are not offered (DEFERRED).
- AC-4.6 (PROPOSED) If there are no pending tasks, the weekend review shows an empty state and allows adding tasks.

### FR-5 Dashboard, home and planning (APPROVED core; home APPROVED)

The dashboard shows:

- **Hoy**: tasks due today and the review action.
- **Próximo**: next deadlines and exams, capped to avoid overload.
- **Pendiente**: pending count with a link to the full list.

The home screen is configurable: the student can show or hide each of the three sections and change their order. Defaults are all visible in the order above.

- AC-5.1 Each section shows at most five cards.
- AC-5.2 Empty states are helpful: they explain the situation and offer a primary action.
- AC-5.3 Every card opens the related task or list.
- AC-5.4 No charts or statistics appear on the MVP dashboard.
- AC-5.5 Home section visibility and order persist across restarts.
- AC-5.6 At least one section must remain visible.
- AC-5.7 Weekly/monthly calendar, exam study plans and workload estimation are DEFERRED.

### FR-6 Reminders and notifications (APPROVED daily review; PROPOSED extra reminders)

- Daily review reminder at the configured time, with snooze (APPROVED).
- Holiday exceptions (APPROVED).
- Deadline and exam reminders (PROPOSED).
- Notification-fatigue prevention: at most one daily review plus a capped number of deadline reminders per day.

- AC-6.1 Snooze postpones the reminder 15 minutes (PROPOSED value), repeatable up to 3 times (PROPOSED value).
- AC-6.2 Denied notification permission shows an in-app explanation and a shortcut to settings; the app remains usable.
- AC-6.3 Reminders survive reboot and time-zone changes.
- AC-6.4 A missed reminder (device off, Doze) offers the review the next time the app opens.
- AC-6.5 Holidays skip review and deadline notifications for that date.
- AC-6.6 (PROPOSED) Catch-up applies only to the current day; older missed reviews are not shown again.

### FR-7 Backup and restore (APPROVED)

Manual export and import of all user data through the Android Storage Access Framework. Backups are **password-encrypted** with established cryptographic mechanisms (details in `ARCHITECTURE.md`).

- AC-7.1 Export produces one encrypted, versioned file with a timestamp in its name.
- AC-7.2 The password is entered twice on export and never stored; the UI warns that a lost password means an unrecoverable backup.
- AC-7.3 Import asks for the password and validates format, schema, integrity and references before showing a preview with entity counts.
- AC-7.4 A wrong password, tampered file or invalid reference is rejected without modifying existing data.
- AC-7.5 Import never overwrites silently: it requires explicit destructive confirmation, and an automatic pre-import safety copy is created first.
- AC-7.6 Import is atomic: on failure the previous data remains intact.
- AC-7.7 An older backup schema is migrated or rejected with a clear message.
- AC-7.8 No storage permission is requested for export/import.

### FR-8 Settings (APPROVED)

- Review time (default 14:45); separate weekday and weekend times proposed.
- Sound effects toggle.
- Home screen configuration (sections visible and order).
- Holiday exceptions management.
- Backup/export/import.
- Notification permission status.
- About/privacy information.

- AC-8.1 Changing the review time reschedules the next reminder.
- AC-8.2 Settings persist across restarts.
- AC-8.3 Sound respects the toggle and system volume.
- AC-8.4 Home configuration follows AC-5.5 and AC-5.6.

### FR-9 Search and archive (APPROVED)

- Search tasks by title and notes.
- Archive completed tasks and restore them later.
- Duplicate a task (PROPOSED).

- AC-9.1 Search results update while typing.
- AC-9.2 Archived tasks are excluded from default lists and visible in an "Archivadas" screen.
- AC-9.3 Restoring an archived task returns it to its previous list.
- AC-9.4 Archived tasks remain included in backups.

### FR-10 Review history (APPROVED)

The app stores each review: date, flow (weekday/weekend), outcome (completed, no tasks, pending), tasks added and ordered tasks selected for study.

- AC-10.1 History is read-only.
- AC-10.2 History is filterable by month.
- AC-10.3 History is included in backups.

### FR-11 Experience and accessibility (APPROVED quality goals)

- Polished Material 3 design, animations and optional SFX.
- Consistent transitions and performant animations.
- Respect "remove animations" accessibility settings.
- TalkBack labels, large fonts, contrast and touch targets.

- AC-11.1 All interactive elements have content descriptions.
- AC-11.2 Layouts work at 200% font scale without losing actions.
- AC-11.3 Animations are skipped when the system requests reduced motion.
- AC-11.4 SFX never play when the toggle is off.
- AC-11.5 Navigation transitions are consistent across screens and verified with a performance test on a reference device.

### FR-12 Deferred features

Voice entry, OCR, Android widgets, statistics, advanced themes, optional cloud sync, attachments, subtasks, recurring tasks, monthly calendar, exam study plans, workload estimation, timed study blocks, difficulty and estimated duration. Each needs separate approval and design.

## 4. Feature status matrix

| Feature | Status | MVP |
| --- | --- | --- |
| Task descriptions, subjects, types, deadlines, priority (3 levels), notes | APPROVED | Yes |
| Quick actions: complete, postpone | APPROVED | Yes |
| Confirm before delete | APPROVED | Yes |
| Retention of completed tasks | APPROVED | Yes |
| Statuses (pending/completed) | APPROVED | Yes |
| Archive, restore, search | APPROVED | Yes |
| Quick multi-task entry | APPROVED | Yes |
| Review history | APPROVED | Yes |
| Weekend ordered study selection | APPROVED | Yes |
| Today dashboard, upcoming deadlines | APPROVED | Yes |
| Configurable home sections | APPROVED | Yes |
| Helpful empty states | APPROVED | Yes |
| Consistent, performant transitions | APPROVED | Yes |
| Password-encrypted backups | APPROVED | Yes |
| Deadline and exam reminders | PROPOSED | Pending |
| Task filters, duplicate task | PROPOSED | Pending |
| Weekly calendar, exam study plan, workload estimation | DEFERRED | No |
| Monthly calendar | DEFERRED | No |
| Attachments, subtasks, recurring tasks | DEFERRED | No |
| Estimated duration, difficulty | DEFERRED | No |
| Timed study blocks | DEFERRED | No |
| Voice entry, OCR, widgets, statistics, themes, cloud sync, ambient music, backgrounds | DEFERRED | No |

## 5. Navigation and screen flow

Bottom navigation with three destinations:

1. **Hoy** - configurable dashboard.
2. **Tareas** - list, filters, search and archive.
3. **Más** - subjects, history, settings, backup.

Global action: floating "Nueva tarea" button.

| Screen | Entry points | Exit |
| --- | --- | --- |
| Hoy | App start, notification catch-up | Task detail, review, lists |
| Tareas / Archivadas | Tab, dashboard link | Task detail/edit |
| Tarea detalle/editar | List, dashboard card | Save/back |
| Materias / Materia editar | Más, task form | Save/back |
| Revisión (weekday/weekend) | Notification, dashboard CTA, catch-up | Save tasks, finish, dismiss |
| Confirmación sin tareas | No-task branch of review | Confirm/cancel back to review |
| Historial de revisiones | Más | Back |
| Ajustes | Más | Sub-screens |
| Personalizar inicio | Ajustes | Back |
| Exportar / Importar | Ajustes | File picker, password dialog, preview |
| Festivos | Ajustes | Back |

Primary flows:

- Notification → Revisión → quick add or no-task countdown → confirm → Hoy.
- Hoy → Tarea → complete/postpone → Hoy (undo available).
- Tareas → search/filter → Tarea → edit → back.
- Tareas → archived task → restore → list.
- Más → Ajustes → change review time → rescheduled reminder.
- Ajustes → Exportar → password (twice) → file picker.
- Ajustes → Importar → file picker → password → preview → confirm → data replaced or error.

## 6. Non-goals (MVP)

No accounts, cloud, ads, analytics, social features, teacher dashboards, desktop or iOS client.
