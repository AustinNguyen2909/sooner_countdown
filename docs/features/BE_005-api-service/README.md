# [BE_005] Thin API service

**Tags:** `backend` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-MON-06, NFR-08 (`docs/requirements.md`)
**Design:** `backend-design.md` §8.1–8.2, §14.1, §14.3, §15–17
**Depends on:** [BE_002-database](../BE_002-database/README.md)

## Scope

The small service that owns only what RLS cannot: the billing webhook, share create/join, push fan-out and account deletion. Everything else goes straight to Supabase. It stays the extension point for future server features.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_005-01 | `backend-design.md` describes the thin hybrid | `grep -q '^\*\*Version:\*\* 2.0' docs/backend-design.md` | `passing` | 6a92a1f + working tree, 2026-10-27: grep matched |
| BE_005-02 | Unauthenticated requests are refused by default | `curl -s -o /dev/null -w '%{http_code}' -X POST localhost:3000/v1/shares` → `401` | `not_started` | — |
| BE_005-03 | Errors are RFC 9457 bodies; 429/503 carry `Retry-After` | Service test suite | `not_started` | — |
| BE_005-04 | CI builds and tests the service; `backend-ci.yml` no longer targets `backend/` | CI green on a pull request touching the service | `not_started` | Current workflow is stale |
| BE_005-05 | Staging deployment is reachable | `curl -fsS https://<staging-api>/health` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [technical-design.md](technical-design.md) — Client and integration design
- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
