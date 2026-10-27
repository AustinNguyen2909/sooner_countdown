# [MB_003] Event management

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 0 blocked · 7 not_started
**Requirements:** FR-EV-01 … FR-EV-13 (`docs/requirements.md`)
**Design:** `technical-design.md` §4, §5 · `app/lib/features/events/`
**Depends on:** [MB_002-countdown-time](../MB_002-countdown-time/README.md)

## Scope

Create, edit, view and delete countdowns, stored locally in Drift.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_003-01 | Repository persists events and rewrites the widget payload | `cd app && flutter test test/features/events/event_repository_test.dart` | `passing` | 6a92a1f + working tree, 2026-10-27: 10 tests passed |
| MB_003-02 | Editor edits title, emoji, all-day/timed, recurrence, reminders, working days, display format | `cd app && flutter test test/features/events/event_editor_test.dart` | `not_started` | Code exists: `event_editor_view.dart`; test not written |
| MB_003-03 | List shows upcoming and Past sections; detail shows the event | `cd app && flutter test test/features/events/event_list_test.dart` | `not_started` | Code exists: `event_list_view.dart`, `event_detail_view.dart` |
| MB_003-04 | Delete offers 5-second undo (FR-EV-08) | `cd app && flutter test test/features/events/event_delete_test.dart` | `not_started` | Currently a confirm dialog |
| MB_003-05 | Duplicate an event (FR-EV-13) | `cd app && flutter test test/features/events/event_repository_test.dart` | `not_started` | — |
| MB_003-06 | Saving an event reschedules its reminders | `cd app && flutter test test/features/events/event_repository_test.dart` | `not_started` | TODO at `event_repository.dart:144` |
| MB_003-07 | Emoji inferred from the title (FR-EV-03) | `cd app && flutter test test/features/events/emoji_inference_test.dart` | `not_started` | Not verified to exist |
| MB_003-08 | Free palette vs premium palette with gradients (FR-EV-04) | `cd app && flutter test test/features/events/event_editor_test.dart` | `not_started` | Not verified to exist |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
