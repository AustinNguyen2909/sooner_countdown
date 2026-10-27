# [BE_002] Schema, RLS and database jobs

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 2 blocked · 6 not_started
**Requirements:** FR-MON-06, FR-SYN-07, NFR-08 (`docs/requirements.md`)
**Design:** `backend-design.md` §5, §8.4, §13 · `technical-design.md` §11.2 · `supabase/migrations/README.md`
**Depends on:** [BE_001-init](../BE_001-init/README.md)

## Scope

Postgres schema, row-level security and `pg_cron` maintenance. Under the thin-hybrid direction the client reads and writes through PostgREST, so **RLS is the security boundary again**, not defence-in-depth. Validation that `backend-design.md` §14.6 put in the API has to move into constraints and triggers here.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_002-01 | Schema lint is clean | `supabase db lint` | `blocked` | Blocked: Supabase CLI not installed; migrations never run |
| BE_002-02 | All `pg_cron` jobs succeed, including `call purge_tombstones()` | `select jobname, status from cron.job_run_details join cron.job using (jobid)` → all `succeeded` | `blocked` | Blocked: Supabase CLI not installed; migrations never run |
| BE_002-03 | RLS: owner isolation, free users cannot write `events`/`tags`, members read-only, revoked share hidden, staff policies | `supabase test db` | `not_started` | Suite not written |
| BE_002-04 | RLS is enabled on every table in `public` | `supabase test db` | `not_started` | — |
| BE_002-05 | `time_zone` not in `pg_timezone_names` is rejected | `supabase test db` | `not_started` | — |
| BE_002-06 | Malformed `reminders` elements and `recurrence` blobs are rejected | `supabase test db` | `not_started` | — |
| BE_002-07 | Insert into `events`/`tags` without an `id` fails (defaults dropped) | `supabase test db` | `not_started` | — |
| BE_002-08 | `idempotency_keys` and its job are gone | `test ! -e supabase/migrations/20260904090000_idempotency.sql` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [technical-design.md](technical-design.md) — Client and integration design
- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
