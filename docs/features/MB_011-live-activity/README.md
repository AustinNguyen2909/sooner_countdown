# [MB_011] Live countdown

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-LIV-01 … FR-LIV-07 (`docs/requirements.md`)
**Design:** `technical-design.md` §10 · `app/lib/core/bridge/live_activity_*.dart`
**Depends on:** [MB_003-events](../MB_003-events/README.md)

## Scope

iOS Live Activity / Dynamic Island from T-8h; Android ongoing silent notification with a native chronometer.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_011-01 | Coordinator starts at T-8h and ends after the event | `cd app && flutter test test/core/bridge/live_activity_test.dart` | `passing` | 6a92a1f + working tree, 2026-10-27: 6 tests passed |
| MB_011-02 | Android ongoing silent notification ticks with a native chronometer | manual: Android device | `not_started` | Code exists: `live_activity_bridge.dart` |
| MB_011-03 | iOS Live Activity and Dynamic Island views render | manual: iPhone with Dynamic Island | `not_started` | — |
| MB_011-04 | Live countdown can be disabled per event and globally | `cd app && flutter test test/core/bridge/live_activity_test.dart` | `not_started` | Not verified to exist |
| MB_011-05 | UI copy says "the final hours", never "24 hours" | `! grep -rniE '24 ?hours' app/lib app/lib/l10n` | `not_started` | Copy not written yet |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
