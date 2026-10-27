# Project status

Per-feature status lives in [`docs/features/README.md`](../features/README.md);
project-wide state in [`docs/PROGRESS.md`](../PROGRESS.md). This page is the
orientation summary.

## Repository layout

| Path | Contents | Status |
|---|---|---|
| `app/` | Flutter client (Dart) | Everything except the native widget targets. 103 tests pass |
| `supabase/migrations/` | Postgres schema + RLS + `pg_cron` jobs | Written, **never executed** — see its README |
| `docs/` | Design, requirements, business analysis, backend design, feature folders | Authoritative |
| `ideas/` | Reference screenshots of the app being cloned | Input only |
| `.github/workflows/app-ci.yml` | Flutter CI | — |
| `.github/workflows/backend-ci.yml` | CI for a NestJS `backend/` | **Stale:** targets a directory that does not exist, and triggers on `supabase/migrations/**`, so a migration change runs a job that cannot pass. Replace it when the API service is scaffolded (`features/BE_005-api-service`) |

Not yet started: the API service (`api/`, language open), the Next.js admin
console, the Next.js public share pages. A NestJS `backend/` was described in
earlier versions of this page; it was never committed
(`git log --all -- backend` is empty).

## Backend direction: thin hybrid

Adopted 2026-10-27 ([`docs/DECISIONS.md`](../DECISIONS.md) #1), specified by
`docs/backend-design.md` v2.0. **The client keeps writing to Supabase Postgres
directly**, through PostgREST under RLS, which is what it already does. A small
API service owns only the RevenueCat webhook, share create and join, push
fan-out and account deletion. The v1.1 plan — a NestJS service owning every
write and the sync pull, with the client rewritten against it — is cancelled.

`backend-design.md` §20 lists the client changes this needs. They are fixes,
not a rewrite: a composite sync cursor, an optimistic write check, a revocation
query, parking permanently-refused writes, and repointing share and feedback.

## Known problems

- **Sync can drop events.** `EventRemoteService` pulls with `updated_at >
  cursor` only, so rows sharing a timestamp at a page boundary are never
  downloaded (`backend-design.md` §6.3.1; `features/MB_005-sync`).
- **Sharing and feedback fail at runtime.** `ShareRemoteService` and
  `FeedbackRemoteService` invoke the `create-share`, `join-share` and
  `submit-feedback` Edge Functions, which will never be deployed. Share create
  and join move to API endpoints (`POST /v1/shares`, `/v1/shares/join`);
  feedback becomes a direct insert into `feedback_tickets`
  (`technical-design.md` §11.3 carries the map).
- **The schema has never run**, and the hybrid needs changes to it before any
  client points at a hosted project: an RLS test suite, validation triggers,
  dropped id defaults, removal of `idempotency_keys`, and a race fix in
  `should_send_share_push()` (`backend-design.md` §19.2 step 3;
  `features/BE_002-database`).
- **Saving an event does not reschedule its reminders** until the next
  foreground pass (`event_repository.dart:144`).

## Unimplemented

The four native widget targets (§9, §18.2): iOS SwiftUI widget extension, Live
Activity extension views, Android Glance provider, Wear OS tile. The Dart side
of all four is done — payload contract, bridge, coordinator. What remains is
Swift and Kotlin.

FCM transport (§6.6) needs credentials rather than code — a Firebase project.

UI strings are mostly hard-coded English; only `app_en.arb` exists.
