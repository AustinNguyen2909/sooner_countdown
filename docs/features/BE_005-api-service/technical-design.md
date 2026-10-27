# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.


## 11. Backend (Supabase + the thin API service)

### 11.3 Edge Functions — superseded, none are deployed

> **There are no Edge Functions.** Each became an API endpoint, a direct
> PostgREST write, or a `pg_cron` job. This table is kept as the migration map,
> because the client still contains calls to three of them.

| Was | Is now | Client work |
|---|---|---|
| `revenuecat-webhook` | `POST /v1/webhooks/revenuecat` | None — server-to-server |
| `create-share` | `POST /v1/shares` | `ShareRemoteService` calls an Edge Function today; repoint it |
| `join-share` | `POST /v1/shares/join` | Same |
| `submit-feedback` | Direct insert into `feedback_tickets` (`backend-design.md` §11.2) | `FeedbackRemoteService`; repoint it |
| `notify-share-members` | Database Webhook → `POST /v1/webhooks/share-changed` on the API (§6.6) | None. Configure exactly one webhook, pointing at the API |
| `purge-tombstones` | `pg_cron`, in Postgres | None |

Two consequences worth being explicit about:

- **Sharing and feedback do not work at runtime yet.** They compile and are
  wired, but they call functions that will never be deployed. Sharing is a
  client change waiting on the API; feedback needs only the client change and
  two database triggers.
- **Join codes are minted by the API**, with a CSPRNG over the 31-symbol
  alphabet of §12.3 (`backend-design.md` §10.2.2). The `generate_join_code()` helper was removed from the
  schema because it used `random()`.

Scheduling lives in `pg_cron` rather than in the API, so maintenance does not
depend on the deployment target running a persistent process
(`backend-design.md` §13.1).
