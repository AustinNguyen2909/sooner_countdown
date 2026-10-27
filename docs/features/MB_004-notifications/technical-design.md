# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

## 8. Notifications

### 8.1 Platform integration

`flutter_local_notifications` with `zonedSchedule` and explicit `tz.TZDateTime`. Never use `schedule` with a raw `DateTime` — it does not survive DST correctly.

**Permissions:**

| Platform | Requirement |
|---|---|
| iOS | `UNAuthorizationOptions` requested at the first reminder-setting action, not at launch |
| Android 13+ | `POST_NOTIFICATIONS` runtime permission |
| Android 12+ | `SCHEDULE_EXACT_ALARM`; on Android 14+ this is not user-grantable by default, so we declare `USE_EXACT_ALARM` (permitted for alarm/calendar-class apps, which we are) |

### 8.2 Reminder offsets

Stored per event as an array of offsets: `at_time`, `1_day_before`, `1_week_before`, plus a premium custom offset. Each expands to one scheduled notification per upcoming occurrence.

### 8.3 The 64-notification problem

**iOS permits only 64 pending local notifications per app.** A user with 40 events and three reminders each wants 120. This is a hard platform limit with no workaround, and handling it wrongly means reminders silently stop firing — the single worst failure mode this app has.

Strategy:

1. Maintain a **scheduling window**, not a full schedule. Sort all pending reminder instants ascending and schedule only the nearest 60, reserving 4 slots for system use.
2. Reschedule the window on app foreground, after any mutation, and from a background refresh task (`BGAppRefreshTask` on iOS, `WorkManager` on Android).
3. Schedule a **sentinel notification** at the far edge of the window whose delivery triggers a background refresh, so the window advances even if the user has not opened the app for weeks.
4. Surface honestly: if a user's configuration exceeds what the window can cover, Settings shows which reminders are actually scheduled rather than pretending all of them are.

Android has no equivalent hard cap but is subject to OEM battery restrictions, which is a worse problem because it is silent and vendor-specific. The doctor flow (§15.3) exists primarily for this.
