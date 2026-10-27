# [BE_004] Feedback ingest

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 2 blocked · 3 not_started
**Requirements:** FR-FBK-04, FR-FBK-06, FR-FBK-07, FR-FBK-08, FR-FBK-12 (`docs/requirements.md`)
**Design:** `backend-design.md` §11 · `technical-design.md` §14.2, §11.4
**Depends on:** [BE_002-database](../BE_002-database/README.md)

## Scope

Clients insert tickets and upload screenshots directly. The database enforces the rate limit, ownership of the attachment path and the diagnostics key whitelist.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_004-01 | A user can insert their own ticket; the 6th in an hour is rejected | `supabase test db` | `blocked` | Blocked: Supabase CLI not installed; migrations never run (policy + trigger exist) |
| BE_004-02 | Uploads are limited to the caller's folder, 2 MB, images only | `supabase test db` | `blocked` | Blocked: Supabase CLI not installed; migrations never run (bucket + policies exist) |
| BE_004-03 | Unknown diagnostics keys are stripped on insert | `supabase test db` | `not_started` | — |
| BE_004-04 | A ticket referencing another user's attachment path is rejected | `supabase test db` | `not_started` | — |
| BE_004-05 | Re-inserting a ticket with the same client id is a no-op | `supabase test db` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [technical-design.md](technical-design.md) — Client and integration design
- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)
- Requirements: in the shared epic at [MB_006-feedback/requirements.md](../MB_006-feedback/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
