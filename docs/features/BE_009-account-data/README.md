# [BE_009] Account deletion and data export

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-SYN-09, FR-SYN-10, FR-SET-08, NFR-08 (`docs/requirements.md`)
**Design:** `technical-design.md` §16 · `backend-design.md` §15
**Depends on:** [BE_005-api-service](../BE_005-api-service/README.md)

## Scope

GDPR/CCPA deletion of all server data. Export is produced on the device from the local database, which already holds everything the user owns.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_009-01 | `POST /v1/account/delete` removes the auth user | Service test against local stack | `not_started` | — |
| BE_009-02 | Deleting a user removes their rows from every user-owned table | `supabase test db` | `not_started` | — |
| BE_009-03 | The user's Storage objects are deleted | Service test | `not_started` | — |
| BE_009-04 | RevenueCat customer deletion is decided | A row in this folder's DECISIONS.md | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- Requirements: in the shared epic at [MB_005-sync/requirements.md](../MB_005-sync/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
