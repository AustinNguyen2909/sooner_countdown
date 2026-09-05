# Supabase migrations

Design reference: [`../../docs/technical-design.md`](../../docs/technical-design.md)
Requirements: [`../../docs/requirements.md`](../../docs/requirements.md)

## Status

**These migrations have not been executed.** No Postgres instance or Docker daemon was available in the authoring environment, so they have had a static review only. Run against a local stack before trusting them:

```bash
supabase start
supabase db reset          # applies every migration from scratch
supabase db lint           # catches search_path and RLS issues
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
| `20260904090000_idempotency` | `idempotency_keys` + its 24h purge (backend-design.md §14.4.1) |

## Conventions

1. **RLS is enabled on every table in `public`.** No exceptions. Verified by the check in the project's schema test.
2. **Every `SECURITY DEFINER` function sets `search_path = ''`** and fully qualifies object references. Without this a caller can shadow an unqualified name and execute code as the definer.
3. **`updated_at` is written by a server trigger, never accepted from the client.** Conflict resolution depends on it (§6.4); offline devices have unusable clocks.
4. **RLS predicates wrap `auth.uid()` as `(select auth.uid())`** so the planner treats it as a stable initplan rather than re-evaluating per row.
5. **Deletion is soft.** `events` and `tags` have no `DELETE` policy; clients set `deleted_at` so tombstones can propagate. Hard deletes happen only in `purge_tombstones()`.
6. **Entitlement is enforced here, not in the client.** `has_premium()` gates every write path that costs money.
7. **Scheduling belongs to `pg_cron`, not to the API.** All five maintenance jobs are SQL functions scheduled in `…090800` and `20260904090000`. The NestJS service deliberately ships no scheduler — two schedulers would run every job twice (backend-design.md §13.1).
8. **Join codes are minted by the API, never in SQL.** `generate_join_code()` was removed because it used `random()`; the check constraint on `shares.join_code` is what the database still enforces (backend-design.md §10.2.1).

## Prerequisites

- `pg_cron` must be enabled for the project (Dashboard → Database → Extensions) before `…090800` runs.
- `subscriptions` is written only by the RevenueCat webhook handler in the NestJS API, on the elevated connection of backend-design.md §8.4.2. (This replaces the `revenuecat-webhook` Edge Function.)
- **Do not configure the `public.events` → `notify-share-members` Database Webhook.** Push fan-out moved into the API (backend-design.md §12.3.1); enabling both sends every share member two wake-ups per change. `share_push_ledger` and `should_send_share_push()` are still used — by the API now.

## Known review items

- **`events.reminders` and `events.workweek` now carry shape constraints** (`jsonb_typeof = 'array'`, and workweek > 0 whenever working_days_only). The API validates the *contents* — the database only refuses the shapes that have no meaning (backend-design.md §14.6).
- **The delta-pull indexes are composite on `(owner_id, updated_at, id)`.** A timestamp-only cursor silently drops rows on a page boundary, and identical `updated_at` values are the normal case because a batch upsert stamps them all from one `now()` (backend-design.md §6.3.1).
- **`enforce_tag_limit()` is unreachable by design** — free users cannot write to `tags` at all, so the cap is a client rule (backend-design.md §5.7). Do not relax the RLS policy to "fix" it.
- **`purge_tombstones()` is a procedure, not a function**, so it can `commit` between batches, and is scheduled with `call`. Confirm pg_cron runs a transaction-controlling procedure on the first `db reset`; if it refuses, fall back to a non-committing loop.
- `uuid_generate_v7()` is the widely-circulated community implementation. Verify its version/variant nibbles against an RFC 9562 validator before relying on it for more than ordering.
- `refresh_analytics_views()` uses `REFRESH MATERIALIZED VIEW CONCURRENTLY`, which needs each view populated once first. Views are created `WITH DATA`, so a fresh `db reset` is fine — confirm after any view redefinition.
- Diagnostics PII-freedom (§14.2) is enforced by client construction and code review. The database cannot validate it.
