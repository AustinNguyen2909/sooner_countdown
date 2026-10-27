# [MB_017] Calendar auto-import

**Tags:** `mobile` · **Release:** 1.1 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 3 not_started
**Requirements:** FR-CAL-01 … FR-CAL-09 (`docs/requirements.md`)
**Design:** `technical-design.md` §22 · `…090700_calendar_import.sql`
**Depends on:** [MB_003-events](../MB_003-events/README.md), [MB_012-organisation](../MB_012-organisation/README.md)

## Scope

Import device calendar events by rule, idempotently, never auto-deleting orphans.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_017-01 | Connect device calendars on iOS and Android | manual: device | `not_started` | v1.1 |
| MB_017-02 | Rules by calendar and keyword, auto-tagged, 24 months, 200 per rule | `cd app && flutter test test/features/calendar_import` | `not_started` | v1.1 |
| MB_017-03 | Re-import is idempotent; local title edits win; deleted sources orphan, never delete | `cd app && flutter test test/features/calendar_import` | `not_started` | v1.1 |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
