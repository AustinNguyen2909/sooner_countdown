# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 5. Data Model

### 5.1 The critical modelling decision: floating versus absolute time

This is the most consequential rule in the schema, and getting it wrong
produces the bug class that destroys ratings in this product category.

**All-day events are floating.** "Christmas is 25 December" is true regardless
of where you are. If a user in Ho Chi Minh City flies to London, Christmas does
not move. These are stored as a bare calendar date with no timezone, and the
client computes the countdown against the *device's current* local midnight.

**Timed events are absolute.** "The flight departs 14:35" is a specific instant.
These are stored as a UTC timestamp plus the IANA zone the event was created in,
so the client can still display the original local time after the user has
travelled.

Storing an all-day event as `2026-12-25T00:00:00Z` is the tempting shortcut and
it is wrong. It puts Christmas at 07:00 on 25 December for a user in Vietnam and
at 16:00 on 24 December for one in Los Angeles, and it silently shifts every
anniversary by a day for half the world.

**The database refuses to represent the wrong shape.** Exactly one
representation is populated per row, enforced by the `events_time_shape` check
constraint. With the client writing directly, this constraint is the only
server-side guard, and a violation reaches the client as a Postgres
`check_violation` (`23514`), which the outbox must treat as permanent (§7.3).

### 5.2 `events`

| Column | Type | Notes |
|---|---|---|
| `id` | `uuid` | **Client-generated, UUID v7.** Time-ordered, which keeps index locality on sync. The server never mints event ids (§5.2.1) |
| `owner_id` | `uuid` | Must equal `auth.uid()`; enforced by the insert/update policies |
| `title` | `text` | 1–120 chars |
| `emoji` | `text` | Single grapheme cluster, ≤ 8 bytes |
| `colour` | `bigint` | ARGB |
| `notes` | `text` | Nullable, ≤ 10 000 chars |
| `kind` | `event_kind` | `allDay` \| `timed` |
| `local_date` | `date` | Set when `kind = allDay`. Floating — no timezone |
| `instant_utc` | `timestamptz` | Set when `kind = timed` |
| `time_zone` | `text` | IANA id. Set when `kind = timed` |
| `recurrence` | `jsonb` | §5.4. Null for one-off events |
| `display_format` | `display_format` | `auto` \| `days` \| `monthsDays` \| `full` \| `hms` — premium |
| `working_days_only` | `boolean` | §5.5 |
| `workweek` | `smallint` | Bitmask, Mon=1 … Sun=64. Default 31 (Mon–Fri) |
| `reminders` | `jsonb` | Array of offsets |
| `is_pinned` | `boolean` | Drives widget selection |
| `next_occurrence_utc` | `timestamptz` | **Client-computed.** §5.3 |
| `share_id` | `uuid` | Nullable. Non-null once shared |
| `field_versions` | `jsonb` | Per-field timestamps backing conflict merge (§7) |
| `created_at` | `timestamptz` | |
| `updated_at` | `timestamptz` | **Stamped by the `set_updated_at()` trigger.** §7.4 |
| `deleted_at` | `timestamptz` | Soft-delete tombstone, nullable. Stamped by trigger (§6.5) |

#### 5.2.1 Never let the database default an id

`events.id` and `tags.id` currently carry `default public.uuid_generate_v7()`,
which predates the client-generated scheme. **Drop both defaults** so a missing
id is a `not_null_violation` instead of a silently minted row.

A defaulted id produces a row the client can never reconcile: the client has a
local row under its own id, the server has a second row under a different one,
and the delta pull hands the client a duplicate event it will happily insert.
The user sees the same countdown twice, on every device, permanently. Under v1.1
an API schema stood in front of the default; with the client writing directly,
nothing does, so the default itself must go.

`uuid_generate_v7()` is the widely-circulated community implementation, flagged
in the migrations README as unverified against RFC 9562 — one more reason not to
depend on it.

The time-shape constraint:

```sql
constraint events_time_shape check (
  (kind = 'allDay'
    and local_date  is not null
    and instant_utc is null
    and time_zone   is null)
  or
  (kind = 'timed'
    and instant_utc is not null
    and time_zone   is not null
    and local_date  is null)
)
```

### 5.3 `next_occurrence_utc` is written by the client, never derived here

This column exists only as a sort key. It is computed and sent by the client and
stored verbatim.

"The next occurrence of this recurring event" depends on the *device's current
local calendar*. A yearly event on 29 February resolves to 28 February in a
non-leap year; a monthly event on the 31st resolves to the 30th in April; a
recurring all-day event rolls over at the device's local midnight, which the
server does not know and which changes when the user travels. Storing what the
client computed keeps one authority for calendar arithmetic.

**Consequence:** no constraint or trigger may validate or recompute this field.

### 5.4 `recurrence`

A constrained subset of RFC 5545 RRULE, stored as jsonb:

```json
{ "freq": "yearly", "interval": 1, "byMonthDay": 25, "byMonth": 12 }
```

Supported: `daily`, `weekly`, `monthly`, `yearly`, each with an `interval`, plus
`byMonth`, `byMonthDay` and a single `byWeekday`. Deliberately unsupported:
`BYSETPOS`, `COUNT`, `UNTIL`, multi-value `BYDAY`.

**Note the key casing.** These keys are camelCase, unlike every other JSON
column, which is snake_case. That is inherited from the client's stored
representation and is settled: normalising it would mean migrating stored data
for a cosmetic gain (§21 #3).

A check constraint (or a trigger calling an immutable validation function)
rejects unknown `freq` values, `interval < 1`, and out-of-range
`byMonth`/`byMonthDay`/`byWeekday` (§14.6). The database does not expand the
rule.

### 5.5 Working days

`working_days_only` with the `workweek` bitmask means the client counts only
days whose weekday bit is set. **Public holidays are not subtracted** — holiday
calendars are per-country, per-region, and need annual maintenance. The client
labels this "working days" rather than "business days" for exactly that reason.
The schema rejects `working_days_only = true` with `workweek = 0`, which has no
next occurrence at all.

### 5.6 Supporting tables

| Table | Key columns | Notes |
|---|---|---|
| `profiles` | `id` | One row per auth user |
| `tags` | `id`, `owner_id`, `name`, `colour` | Unique on `(owner_id, name)`. Not synced in v1 (§6.6). Free-tier cap is a client rule (§5.7) |
| `event_tags` | `(event_id, tag_id)`, `owner_id` | Carries `updated_at`/`deleted_at` for a future tag sync |
| `shares` | `id`, `event_id`, `owner_id`, `join_code`, `revoked_at` | §10 |
| `share_members` | `(share_id, user_id)`, `display_name`, `reaction` | |
| `subscriptions` | `user_id`, `entitlement`, `is_active`, `expires_at` | Mirror of RevenueCat state, written only by §9 |
| `device_tokens` | `token`, `user_id`, `platform`, `app_version` | §12 |
| `share_push_ledger` | `share_id`, `last_sent_at` | Push coalescing, service role only (§12.3) |
| `feedback_tickets` | `id`, `user_id`, `category`, `message`, `diagnostics` | §11 |
| `analytics_events` | `id`, `user_id`, `name`, `properties` | Write-only from the device; nothing writes it yet (§6.6) |
| `calendar_import_rules` | `id`, `owner_id`, `calendar_id`, `title_filter` | v1.1 |

All tombstoned rows (`deleted_at is not null`) are retained for **90 days** so
deletions reach a device that has been offline, then purged (§13).

### 5.7 The free-tier tag cap is a client rule, not a server one

The schema contains an `enforce_tag_limit()` trigger that caps free users at
three tags, and it can never fire. `tags_owner_write` requires `has_premium()`,
so a free user cannot insert a row into `tags` at all — the trigger's free-tier
branch is unreachable by construction.

That follows from sync being premium: **a free user's tags never reach this
database**, so the server cannot enforce a limit on data it never sees. The cap
is enforced by the client against its local database; the worst case if a
client ignores it is that a free user has more local tags than the paywall
intends, which costs nothing and syncs nowhere.

The trigger stays as latent defence: if entitlement rules ever change so that
free users do sync, the cap holds on day one. This section is the reason **not**
to "fix" the trigger by relaxing the RLS policy that makes it unreachable.

---


## 8. Authentication and Authorization

### 8.4 Row-level security is the boundary

RLS is enabled on every table in `public`, with no exceptions, and is now the
only thing standing between one user's rows and another's on the client path. A
policy bug is a cross-tenant leak, so **every policy has a test** (§18), and the
suite runs in CI against a real Postgres.

Policy conventions, already followed by the migrations:

- Predicates wrap `auth.uid()` as `(select auth.uid())` so the planner treats it
  as a stable initplan.
- Every `security definer` function sets `search_path = ''` and fully qualifies
  object references.
- No `delete` policy on `events` or `tags` — deletion is a soft delete (§6.5).

#### 8.4.1 How the caller's identity reaches Postgres

**On the client path, PostgREST does this for you:** it verifies the JWT, sets
`request.jwt.claims`, and switches to the `authenticated` role for the
request's transaction.

**In the API service**, any query that should run *as the user* has to do the
same by hand, inside a transaction, because transaction-mode pooling discards
session state:

```ts
await db.transaction().execute(async (trx) => {
  await sql`select set_config('request.jwt.claims', ${JSON.stringify(claims)}, true)`.execute(trx);
  await sql`set local role authenticated`.execute(trx);
  // …the actual queries…
});
```

Both statements are transaction-local, so a pooled connection cannot leak one
caller's identity to the next. Two details bite if missed:

- **The role must literally be `authenticated`.** `has_premium(uuid)` and
  `is_staff()` are granted to `authenticated` only.
- **Claims must be the full JWT claim set**, not just `sub`. `auth.uid()` reads
  `->>'sub'` and `auth.role()` reads `->>'role'`.

#### 8.4.2 Connection tiers

| Tier | Role | Used by | May touch |
|---|---|---|---|
| **Client** | `authenticated`, via PostgREST | The Flutter app | Everything the policies allow: `events`, `tags`, `event_tags`, `shares` (owner), `share_members` (own row), `feedback_tickets`, `device_tokens`, `profiles`, `analytics_events` (insert) |
| **User** | `authenticated`, claims per transaction (§8.4.1) | API: share creation (§10.3) | `shares` insert and `events.share_id` update, under the owner's own policies |
| **Elevated** | Service role | API: the operations below, and nothing more | As listed |

The elevated operations, each with the reason no RLS path exists:

| Operation | Why elevated |
|---|---|
| §9.2 webhook writes `subscriptions` | No write policy by design; a webhook has no caller identity |
| §10.3 join inserts `share_members` | No insert policy: joining must pass the rate limit and code check first |
| §12.3 push reads member tokens and writes `share_push_ledger` | Tokens belong to other users; the ledger has no policies |
| §15 account deletion calls `auth.admin.deleteUser` | Requires the service-role key |

Each is a place where a missing predicate becomes a cross-tenant leak, so each
carries its own explicit check in application code. **Keep the elevated path to
these four.** A fifth is a reviewed decision; §15 says to grep for it.

There is no jobs tier: `pg_cron` runs `security definer` functions inside the
database (§13.1).

---

## 13. Scheduled Jobs

**Scheduling lives in Postgres, via `pg_cron`.** Installed by
`supabase/migrations/…090800_maintenance.sql`:

| Job | Schedule | Purpose | Implementation |
|---|---|---|---|
| `purge-tombstones` | Daily 03:00 | Hard-delete rows with `deleted_at` older than 90 days | `call purge_tombstones()` |
| `purge-stale-tokens` | Weekly | Remove device tokens unseen for 180 days | `purge_stale_device_tokens()` |
| `purge-resolved-attachments` | Weekly | Delete feedback screenshots 180 days after ticket resolution (§11.4) | `purge_resolved_attachments()` |
| `refresh-analytics` | Hourly | Refresh the materialised views the admin console reads | `refresh_analytics_views()` |

`purge-idempotency-keys` goes with the `idempotency_keys` table (§14.4).

Pruning tokens that **FCM reports dead** is not on this list: that happens inline
in the fan-out (§12.3), the only place that learns about an `UNREGISTERED`
response.

### 13.1 Why pg_cron and not the API service

- **No dependency on a running process.** The API service can be serverless or
  scaled to zero and maintenance still runs.
- **Each job runs once** however many service instances exist; no distributed
  lock.
- The purge functions are `security definer`, so the jobs need no service-role
  connection.

The cost: `pg_cron` gives no Sentry context and no metrics — history is
`cron.job_run_details` and `raise log` output only. Every function logs its row
counts, and monitoring (§16) alerts on a job that has not succeeded within twice
its interval. A purge that silently stops is invisible until storage grows.

**Do not add a scheduler to the API service.** `refresh-analytics` uses
`REFRESH MATERIALIZED VIEW CONCURRENTLY`, and two concurrent refreshes of one view
fail noisily. If a job ever needs application code — an external API call, say —
move *that one* job to a queue with retries and visibility.

### 13.2 The 90-day tombstone window

Comfortably longer than any realistic offline period. Shortening it risks
resurrecting deleted events on a device that was away longer than the window;
lengthening it costs storage for no benefit.

`purge_tombstones` is **chunked and idempotent**: a *procedure* that commits
between batches of 5 000, so a large purge does not hold row locks for the whole
statement, which is why it is scheduled with `call`. Confirm on the first
`supabase db reset` that pg_cron executes a transaction-controlling procedure; if
it will not, fall back to a non-committing loop and accept the longer locks.
