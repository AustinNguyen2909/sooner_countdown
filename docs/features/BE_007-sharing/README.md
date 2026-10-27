# [BE_007] Share create and join

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 7 not_started
**Requirements:** FR-SHR-01, FR-SHR-02, FR-SHR-05, FR-SHR-07 (`docs/requirements.md`)
**Design:** `backend-design.md` §10, §14.5 · `technical-design.md` §12
**Depends on:** [BE_005-api-service](../BE_005-api-service/README.md), [BE_002-database](../BE_002-database/README.md)

## Scope

`POST /v1/shares` and `POST /v1/shares/join`. Revoke, member list and reactions stay direct to Postgres under the existing RLS policies.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_007-01 | `POST /v1/shares` returns a valid code for a premium owner; 403 otherwise | Service test against local stack | `not_started` | — |
| BE_007-02 | A retried create returns the same share | Service test | `not_started` | — |
| BE_007-03 | The 11th join attempt in an hour is 429, across two instances | Service test | `not_started` | — |
| BE_007-04 | Join returns 404 unknown, 410 revoked, 409 already member | Service test | `not_started` | — |
| BE_007-05 | The owner can set `revoked_at` through PostgREST; others cannot | `supabase test db` | `not_started` | — |
| BE_007-06 | Removing a member soft-deletes their `share_members` row | `supabase test db` | `not_started` | — |
| BE_007-07 | Minted codes match the constraint, contain no `L`, and show no modulo bias | Service property test (thousands of codes) | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)
- Requirements: in the shared epic at [MB_008-sharing/requirements.md](../MB_008-sharing/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
