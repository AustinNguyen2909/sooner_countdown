# [MB_005] Client sync

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 2 passing · 0 active · 0 testing · 0 blocked · 7 not_started
**Requirements:** FR-SYN-01, FR-SYN-03, FR-SYN-06, FR-SYN-07, FR-SYN-08, FR-SET-05 (`docs/requirements.md`)
**Design:** `technical-design.md` §6 · `app/lib/core/sync/` · `event_remote_service.dart`
**Depends on:** [BE_003-sync](../BE_003-sync/README.md)

## Scope

Outbox, field-level merge and delta pull against Postgres directly. The rewrite to an HTTP sync API in `backend-design.md` §20 is cancelled.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_005-01 | Field-level merge with atomic time-shape and recurrence groups | `cd app && flutter test test/core/sync/conflict_merge_test.dart` | `passing` | 6a92a1f + working tree, 2026-10-27: 16 tests passed |
| MB_005-02 | Sync status reflects outbox and failures | `cd app && flutter test test/core/sync/sync_status_test.dart` | `passing` | 6a92a1f + working tree, 2026-10-27: 6 tests passed |
| MB_005-03 | Pull pages on `(updated_at, id)`; a batch sharing one timestamp across a page boundary arrives complete | `cd app && flutter test test/core/sync/event_remote_service_test.dart` | `not_started` | Known bug: `event_remote_service.dart:47` filters `updated_at` only |
| MB_005-04 | `SyncCursorStore` stores the `(updated_at, id)` pair | `cd app && flutter test test/core/sync/sync_cursor_store_test.dart` | `not_started` | — |
| MB_005-05 | Writes use the optimistic `updated_at` check and re-merge on conflict | `cd app && flutter test integration_test/sync_convergence_test.dart` (local stack) | `not_started` | Depends on BE_003-03 |
| MB_005-06 | Revoked shares' events are deleted locally and the widget payload rewritten | `cd app && flutter test test/core/sync/sync_engine_test.dart` | `not_started` | — |
| MB_005-07 | Permanently refused writes are parked, not retried | `cd app && flutter test test/core/sync/outbox_service_test.dart` | `not_started` | Outbox retries everything today |
| MB_005-08 | Clock skew is reported as `clock_skew_seconds` | `cd app && flutter test test/core/sync/sync_engine_test.dart` | `not_started` | — |
| MB_005-09 | Sync failure shows in Settings with a route to report it (FR-SYN-08) | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | Not verified |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design
- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
