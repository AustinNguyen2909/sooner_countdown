# [MB_002] Countdown and time semantics

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 0 blocked · 3 not_started
**Requirements:** FR-CD-01 … FR-CD-07, NFR-03, NFR-11 (`docs/requirements.md`)
**Design:** `technical-design.md` §3.3, §7 · `app/lib/core/time/`
**Depends on:** [MB_001-init](../MB_001-init/README.md)

## Scope

Calendar-day countdowns, recurrence, working days, midnight rollover, all through `Clock`.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_002-01 | Countdowns count calendar days across DST, leap years and zone changes; recurrence and working days resolve correctly | `cd app && flutter test test/core/time` | `passing` | 6a92a1f + working tree, 2026-10-27: 26 tests passed |
| MB_002-02 | Midnight rollover and ticker fire at local midnight via `Clock` | `cd app && flutter test test/core/time/midnight_rollover_test.dart` | `not_started` | Code exists: `midnight_rollover.dart`, `ticker.dart`; no test |
| MB_002-03 | `core/time` line coverage is 100% (NFR-11) | `cd app && flutter test --coverage test/core/time` → `lcov --summary app/coverage/lcov.info` | `not_started` | Not measured |
| MB_002-04 | Today / Tomorrow strings (FR-CD-06/07) | `cd app && flutter test test/features/events/countdown_formatter_test.dart` | `not_started` | Code exists: `countdown_formatter.dart` |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
