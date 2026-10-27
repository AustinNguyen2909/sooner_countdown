# [MB_010] Home screen widgets and Wear OS tile

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 0 blocked · 5 not_started
**Requirements:** FR-WID-01 … FR-WID-13, FR-LOC-05, NFR-05 (`docs/requirements.md`)
**Design:** `technical-design.md` §9, §18.2 · `app/lib/core/bridge/`
**Depends on:** [MB_003-events](../MB_003-events/README.md)

## Scope

Native widgets that render from a payload of absolute targets and do their own day arithmetic, so they stay correct without the app running.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_010-01 | Widget payload carries absolute targets and survives the native round trip | `cd app && flutter test test/features/events/event_repository_test.dart` | `passing` | 6a92a1f + working tree, 2026-10-27: 10 tests passed |
| MB_010-02 | iOS home small/medium/large, lock screen and StandBy widgets render from the payload | XCTest on the widget extension + manual cold-boot check | `not_started` | — |
| MB_010-03 | Android Glance widget at minute resolution updates at midnight | Instrumented test + manual cold-boot check | `not_started` | — |
| MB_010-04 | Wear OS tile shows the next event at day resolution | manual: emulator | `not_started` | — |
| MB_010-05 | User picks the widget's events; shared events are flagged | `cd app && flutter test test/core/bridge/widget_payload_test.dart` | `not_started` | — |
| MB_010-06 | Native code reports `widgets_installed` | manual: diagnostics shows the real count | `not_started` | Always 0 today |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
