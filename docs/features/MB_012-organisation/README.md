# [MB_012] Tags, filter, sort and search

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-ORG-01 … FR-ORG-07 (`docs/requirements.md`)
**Design:** `technical-design.md` §4.2, §5.1
**Depends on:** [MB_003-events](../MB_003-events/README.md)

## Scope

Local tags (max 3 on free), multi-tag filter, sort modes and search. Tags do not sync in v1.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_012-01 | Create, rename, delete tags; free tier capped at 3 | `cd app && flutter test test/features/events/tag_repository_test.dart` | `not_started` | — |
| MB_012-02 | Assign multiple tags in the editor | `cd app && flutter test test/features/events/event_editor_test.dart` | `not_started` | — |
| MB_012-03 | Filter by tags; sort soonest / created / alphabetical; search title and notes | `cd app && flutter test test/features/events/event_list_controller_test.dart` | `not_started` | — |
| MB_012-04 | 200+ events scroll at 60fps (FR-ORG-07) | manual: profile mode on a mid-tier device, no janky frames | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
