# [BE_003] Sync on Postgres

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 2 blocked · 5 not_started
**Requirements:** FR-SYN-03, FR-SYN-06, FR-SYN-07, NFR-07 (`docs/requirements.md`)
**Design:** `technical-design.md` §6.3–6.4 · `backend-design.md` §6.3.1, §7 (merge rules still apply)
**Depends on:** [BE_002-database](../BE_002-database/README.md)

## Scope

Database-side support for the client's direct sync: the keyset index, a concurrency guard on read-merge-write, and the server-side rules (`updated_at`/`deleted_at` stamping, deletion wins, skew clamp) that the API would otherwise have enforced.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_003-01 | `updated_at` is stamped by the database, ignoring the client value | `supabase test db` | `blocked` | Blocked: Supabase CLI not installed; migrations never run (trigger exists) |
| BE_003-02 | Delta pull uses `(owner_id, updated_at, id)` indexes | `supabase test db` (`explain` shows index scan) | `blocked` | Blocked: Supabase CLI not installed; migrations never run (indexes exist) |
| BE_003-03 | A conditional update on a stale `updated_at` changes zero rows | `supabase test db` | `not_started` | — |
| BE_003-04 | `field_versions` values >24h in the future are clamped | `supabase test db` | `not_started` | — |
| BE_003-05 | Setting `deleted_at` stamps `now()`; clearing it is refused | `supabase test db` | `not_started` | — |
| BE_003-06 | A share member cannot update the shared event | `supabase test db` | `not_started` | — |
| BE_003-07 | Two offline edits to one event both survive after both devices sync | `cd app && flutter test integration_test/sync_convergence_test.dart` (local stack) | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)
- Requirements: in the shared epic at [MB_005-sync/requirements.md](../MB_005-sync/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
