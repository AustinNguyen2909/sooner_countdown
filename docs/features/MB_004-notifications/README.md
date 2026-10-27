# [MB_004] Notifications and reminders

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 1 blocked · 3 not_started
**Requirements:** FR-NOT-01 … FR-NOT-08, FR-SET-04 (`docs/requirements.md`)
**Design:** `technical-design.md` §8 · `app/lib/core/notifications/`
**Depends on:** [MB_002-countdown-time](../MB_002-countdown-time/README.md)

## Scope

Reminders scheduled with `zonedSchedule` inside the platform's pending-notification limit, advanced by a sentinel and background refresh.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_004-01 | Reminder window, planner and sentinel stay within the platform limit | `cd app && flutter test test/core/notifications` | `passing` | 6a92a1f + working tree, 2026-10-27: 17 tests passed |
| MB_004-02 | Permission is requested at the first reminder action, never at launch | `cd app && flutter test test/features/events/event_editor_test.dart` | `not_started` | Code exists: editor |
| MB_004-03 | Settings discloses which reminders are scheduled | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | Code exists: `settings_view.dart` |
| MB_004-04 | Reminders fire after reboot and at the right local time after a timezone change | manual: device matrix (Pixel, Samsung, Xiaomi, iPhone) | `blocked` | Blocked: needs physical devices |
| MB_004-05 | Premium custom reminder offset (FR-NOT-03) | `cd app && flutter test test/features/events/event_editor_test.dart` | `not_started` | Not verified to exist |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
