# Supabase migrations

Design reference: [`../../docs/technical-design.md`](../../docs/technical-design.md)
Requirements: [`../../docs/requirements.md`](../../docs/requirements.md)

## Status

**Applied once, to a local stack** (2026-10-27, CLI 2.122.0, Postgres 17): all ten ran without error. Applied to the hosted dev project `sooner-countdown-dev` the same day, also without error. There is no local stack any more (`docs/DECISIONS.md` #7); apply them to the linked dev project, with `pg_cron` enabled first (see Prerequisites):

```bash
supabase db push --linked  # applies migrations the project lacks
supabase db lint --linked  # catches search_path and RLS issues
```

## Order

| File | Contents |
|---|---|
| `…090000_extensions_and_helpers` | pgcrypto, `uuid_generate_v7`, `set_updated_at` |
| `…090100_profiles_and_subscriptions` | `profiles`, `subscriptions`, `has_premium()`, `is_staff()` |
| `…090200_events_and_tags` | `tags`, `events`, `event_tags`, time-shape constraint, indexes |
| `…090300_shares` | `shares`, `share_members`, member read policy on `events`, realtime |
| `…090400_device_tokens` | FCM token registry, push coalescing ledger |
| `…090500_feedback` | `feedback_tickets`, rate limit, attachment bucket + policies |
| `…090600_analytics` | `analytics_events`, three materialised views, capacity monitor |
| `…090700_calendar_import` | v1.1 — `calendar_import_rules`, source linkage on `events` |
| `…090800_maintenance` | `pg_cron` schedules for purges and view refresh |
| `20260904090000_idempotency` | `idempotency_keys` + its 24h purge. **To be removed:** the thin hybrid has no idempotency keys (backend-design.md §14.4) |

## Conventions

1. **RLS is enabled on every table in `public`.** No exceptions. Verified by the check in the project's schema test.
2. **Every `SECURITY DEFINER` function sets `search_path = ''`** and fully qualifies object references. Without this a caller can shadow an unqualified name and execute code as the definer.
3. **`updated_at` is written by a server trigger, never accepted from the client.** Conflict resolution depends on it (§6.4); offline devices have unusable clocks.
4. **RLS predicates wrap `auth.uid()` as `(select auth.uid())`** so the planner treats it as a stable initplan rather than re-evaluating per row.
5. **Deletion is soft.** `events` and `tags` have no `DELETE` policy; clients set `deleted_at` so tombstones can propagate. Hard deletes happen only in `purge_tombstones()`.
6. **Entitlement and authorization are enforced here, not in the client.** The client reads and writes through PostgREST, so RLS is the authorization boundary (backend-design.md §8.4) and `has_premium()` gates every write path that costs money. Every policy needs a test.
7. **Scheduling belongs to `pg_cron`, not to the API.** The maintenance jobs are SQL functions scheduled in `…090800` (and, until it is removed, `20260904090000`). The API service ships no scheduler — two schedulers would run every job twice (backend-design.md §13.1).
8. **Join codes are minted by the API, never in SQL.** `generate_join_code()` was removed because it used `random()`; the check constraint on `shares.join_code` is what the database still enforces (backend-design.md §10.2.1).

## Prerequisites

- `pg_cron` must be enabled for the project (Dashboard → Database → Extensions) before `…090800` runs.
- `subscriptions` is written only by the RevenueCat webhook handler in the API service, on the elevated connection of backend-design.md §8.4.2. (This replaces the `revenuecat-webhook` Edge Function.)
- **Configure exactly one Database Webhook on `public.events`**, for updates with a non-null `share_id`, pointing at the API service's `POST /v1/webhooks/share-changed` with the shared secret (backend-design.md §12.3, §12.3.1). It is dashboard configuration, so `db reset` neither creates nor removes it. Do not deploy a `notify-share-members` Edge Function; two hooks send every member two wake-ups per change.

## Known review items

- **`events.reminders` and `events.workweek` carry shape constraints** (`jsonb_typeof = 'array'`, and workweek > 0 whenever working_days_only). With the client writing directly, element-level validation of `reminders` and `recurrence` must move into the database too — see below.
- **The delta-pull indexes are composite on `(owner_id, updated_at, id)`.** A timestamp-only cursor silently drops rows on a page boundary, and identical `updated_at` values are the normal case because a batch upsert stamps them all from one `now()` (backend-design.md §6.3.1).
- **`enforce_tag_limit()` is unreachable by design** — free users cannot write to `tags` at all, so the cap is a client rule (backend-design.md §5.7). Do not relax the RLS policy to "fix" it.
- **`purge_tombstones()` is a procedure, not a function**, so it can `commit` between batches, and is scheduled with `call`. Confirm pg_cron runs a transaction-controlling procedure on the first `db reset`; if it refuses, fall back to a non-committing loop.
- `uuid_generate_v7()` is the widely-circulated community implementation. Verify its version/variant nibbles against an RFC 9562 validator before relying on it for more than ordering.
- `refresh_analytics_views()` uses `REFRESH MATERIALIZED VIEW CONCURRENTLY`, which needs each view populated once first. Views are created `WITH DATA`, so a fresh `db reset` is fine — confirm after any view redefinition.
- Diagnostics PII-freedom (§14.2) is enforced by client construction and code review. The database cannot validate it.

## Pending for the thin hybrid

`backend-design.md` v2.0 moves validation and write rules that the API used to own into the schema. None of this is written yet; it is tracked in `docs/features/BE_002-database` and `docs/features/BE_003-sync`, and lands as in-place edits because nothing here has executed.

- **Drop `default public.uuid_generate_v7()`** on `events.id` and `tags.id`, so a missing id fails instead of minting an unreconcilable row (§5.2.1).
- **Triggers on `events`:** `time_zone` must exist in `pg_timezone_names`; clamp `field_versions` values more than 24h ahead of `now()` (§7.4); stamp `deleted_at` with `now()` when set and refuse to clear it (§6.5).
- **Checks on `events`:** `reminders` elements and the `recurrence` blob match the client's shapes (§14.6).
- **Triggers on `feedback_tickets`:** strip unknown diagnostics keys (§11.3); require `attachment_path` to start with the caller's uid (§11.4).
- **`device_tokens_owner_all`:** add `has_premium()` to `with check` (§12.2).
- **`should_send_share_push()`:** make the check-and-claim one statement; it currently reads then upserts, so concurrent calls can both send (§12.3).
- **Join rate limit:** a service-role-only counter table for `POST /v1/shares/join` (§14.5).
- **Member removal:** soft-delete `share_members` with `deleted_at` (§10.4.1, §21 #8).
- **Remove `20260904090000_idempotency.sql`** (§14.4).
- **RLS test suite** under `supabase/migrations/tests/`, run by `supabase test db` (§18).
