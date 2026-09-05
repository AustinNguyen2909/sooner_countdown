# Sooner — Backend Design (NestJS)

**Version:** 1.1
**Date:** 2026-09-04
**Status:** Draft for engineering review
**Changes in 1.1** (a review of v1.0; every finding either applied or recorded
as an open question)**:** the time shape merges atomically (§7.2–7.3); RLS identity
mechanism and three connection tiers (§8.4); revocation returns
`removed_event_ids` (§6.3, §10.4); the shared-event database webhook is
decommissioned in favour of in-service fan-out (§12.3.1); **`pg_cron` is
confirmed as the owner of all scheduled work and this service ships no
scheduler** (§13.1); join codes settled at 31 symbols (§10.2.1); idempotency
keys given a table and a protocol (§14.4.1–14.4.2); the delta-pull cursor is an
opaque composite (§6.3.1); sync scope stated explicitly, tags excluded (§6.6);
clock skew handled in both directions (§7.4); the free-tier tag cap documented
as a client rule (§5.7); validation added for `emoji`, `reminders`,
`workweek`/`working_days_only` and client-supplied ids (§5.2.1, §14.6).

**Migrations applied in this revision.** The existing SQL had never been
executed, so these went in as in-place edits rather than as a migration on top:
the `shares.join_code` constraint tightened to `^[A-HJKMNP-Z2-9]{6}$` and
`generate_join_code()` removed (§10.2.1); `purge_tombstones` rewritten as a
chunked, committing procedure (§13.2); and a new
`20260904090000_idempotency.sql` adding `idempotency_keys`,
`purge_idempotency_keys()` and its schedule (§14.4.1). None of it has run
against a live Postgres yet — see §19.3.
**Scope:** The NestJS API server, its contract with the Flutter client, and its
relationship to the Postgres database and third-party services.

This document is self-contained. It restates everything a backend engineer
needs, including the parts of the product's data model and time semantics that
constrain the API. You do not need to read the client design documents to
implement this service.

---

## 1. Purpose and Audience

Sooner is a cross-platform countdown and event-tracker app. Users create events
("Vacation, 19 July"), see how long until they happen, get reminders, put them
on home-screen widgets, and — on the paid tier — sync across devices and share
countdowns with other people.

This document specifies the **NestJS backend** that serves that client. It is
written for the engineers building the service and for the client engineers who
have to call it.

**What this document covers:** service boundaries, project structure, the API
contract, authentication, authorization, the synchronisation protocol, conflict
resolution, billing integration, push fan-out, scheduled work, and the
initialization checklist for standing the project up.

**What it does not cover:** the Flutter client's internal architecture, native
widget implementation, or UI design.

### 1.1 The one thing to understand before reading further

**The client works offline and is the source of truth for its own device.** Its
local SQLite database is authoritative for the user's own data; this backend is
a synchronisation and sharing layer. Every core feature — creating events,
viewing countdowns, notifications, widgets — must keep working with this service
permanently unreachable.

This is not a resilience nicety. A countdown app that shows a spinner where a
number should be has failed at its only job. It shapes almost every decision
below: the API is a reconciliation endpoint, not a system of record the client
reads through.

---

## 2. System Overview

### 2.1 What each component owns

| Component | Owns | Technology |
|---|---|---|
| **NestJS API** | Every write. The sync delta-pull. Sharing, billing reconciliation, feedback ingest, push fan-out | TypeScript / Node |
| **Postgres** | Persistence. Schema and constraints. Row-level security as a second line of defence. Scheduled maintenance, via `pg_cron` (§13) | Postgres (Supabase-hosted) |
| **Supabase Auth** | Identity. Issues the JWTs this service verifies | Supabase |
| **Supabase Realtime** | Read-only change notification to foregrounded clients | Supabase |
| **Supabase Storage** | Feedback screenshot blobs, reached through signed URLs this service mints | Supabase |
| **Flutter client** | All UI, all business logic, local persistence, countdown arithmetic | Dart |

Supabase is retained for identity, storage and change-notification because
replacing those adds risk without adding capability. **What changes is the write
path:** the client no longer writes to Postgres directly. Every mutation goes
through this service.

### 2.2 Request topology

```mermaid
graph TB
    subgraph Device["User Device"]
        FA["Flutter App"]
        DB[("Local SQLite<br/>source of truth for this device")]
    end

    subgraph Backend["NestJS API"]
        AUTHG["Auth guard<br/>(JWT verify)"]
        ENTG["Entitlement guard"]
        SYNC["Sync module"]
        SHARE["Sharing module"]
        BILL["Billing module"]
        FBK["Feedback module"]
        PUSH["Push module"]
    end

    subgraph Managed["Managed services"]
        PG[("Postgres<br/>+ RLS<br/>+ pg_cron jobs")]
        AU["Supabase Auth"]
        RT["Supabase Realtime"]
        ST["Supabase Storage"]
    end

    subgraph Third["Third-party"]
        RC["RevenueCat"]
        FCM["FCM → APNs"]
    end

    FA -->|"read + write"| AUTHG
    AUTHG --> ENTG
    ENTG --> SYNC & SHARE & FBK
    FA -->|"sign in"| AU
    FA -.->|"subscribe, read-only"| RT
    RT -.-> PG

    SYNC --> PG
    SHARE --> PG
    BILL --> PG
    FBK --> PG
    FBK --> ST
    RC -->|webhook| BILL
    SHARE --> PUSH
    PUSH --> FCM
    FCM -.->|"silent wake"| FA
```

### 2.3 Non-negotiable architectural rules

These exist because breaking them produces bugs that are invisible in testing
and highly visible to users.

1. **The server never computes a countdown.** Not the number of days, not the
   next occurrence of a recurring event, not a formatted string. It stores
   absolute dates and instants; the client derives everything. §5 explains why
   this is a correctness requirement rather than a division of labour.
2. **The server never blocks a local write.** The client queues mutations and
   drains the queue opportunistically. A 500 from this service must never lose
   data or surface as a failure to save.
3. **Every write is idempotent.** The client retries indefinitely with
   exponential backoff and cannot always tell whether a request landed.
4. **Entitlement is verified here, not trusted from the client.** Anything that
   costs money — sync, sharing, push — checks entitlement server-side.
5. **Row-level security stays enabled.** The client no longer writes through it,
   but it remains as defence-in-depth against a bug in this service and against
   direct access with a leaked user token.
6. **No event content leaves this service in a push payload.** Pushes are
   content-free wake signals. §12 explains.

---

## 3. Technology Decisions

| Concern | Choice | Rationale |
|---|---|---|
| Framework | NestJS 11.x | Module boundaries, DI, guards and interceptors map cleanly onto the auth/entitlement layering this service needs |
| Runtime | Node 22 LTS | |
| HTTP adapter | Fastify | Meaningfully faster than Express for a JSON-only API, and NestJS supports it first-class |
| Language | TypeScript, `strict: true` | |
| Database access | **Kysely** + `kysely-codegen` | Typed SQL without owning the schema — see §3.1 |
| Migrations | Hand-written SQL, applied by the Supabase CLI | The schema already exists as reviewed SQL with non-trivial RLS policies and triggers. An ORM's migration generator cannot express those and would fight them |
| Validation | Zod, via `nestjs-zod` | One schema definition produces the DTO, the runtime validator and the OpenAPI fragment |
| Scheduling | **None — `pg_cron` in Postgres** | The five maintenance jobs are already SQL and already scheduled. An in-process scheduler would duplicate them and would tie maintenance to the deployment target (§13.1) |
| Push | `firebase-admin` | FCM delivers to APNs on iOS via an uploaded auth key, so this is one integration rather than two |
| Logging | `nestjs-pino` | Structured JSON, request-scoped correlation ids |
| Errors | `@sentry/nestjs` | |
| Tests | Jest + Testcontainers | §19 |

Pin exact versions at initialization; the majors above are the intent.

### 3.1 Why a query builder and not an ORM

The database schema is authored as SQL and includes row-level security
policies, `security definer` functions, check constraints that encode domain
invariants, and triggers. An ORM that owns the schema will either fail to
represent those or silently drift from them.

Kysely gives fully typed queries — the types are *generated from the live
database* rather than declared in TypeScript — while leaving the schema in SQL
where it belongs. The typing direction matters: if a migration adds a column,
regenerating types is what makes the compiler tell you where to handle it.

TypeORM with `synchronize: false` or Prisma with `db pull` would also work.
Kysely is the recommendation because it does not maintain a parallel model of
the schema that can disagree with reality.

---

## 4. Project Structure

Feature modules, with shared concerns in `common/`. Each module owns its
controller, service, DTOs and repository; nothing reaches into another module's
internals.

```text
src/
├── main.ts                     # bootstrap, Fastify adapter, global pipes
├── app.module.ts
├── config/
│   ├── configuration.ts        # typed, validated env (§18)
│   └── config.schema.ts
├── common/
│   ├── auth/
│   │   ├── jwt.guard.ts        # verifies the Supabase-issued JWT
│   │   ├── entitlement.guard.ts
│   │   ├── current-user.decorator.ts
│   │   └── premium.decorator.ts
│   ├── db/
│   │   ├── database.module.ts  # Kysely instance, pooling
│   │   └── schema.d.ts         # generated — do not hand-edit
│   ├── errors/
│   │   ├── problem.filter.ts   # RFC 9457 error responses (§14.3)
│   │   └── domain-error.ts
│   ├── idempotency/
│   └── interceptors/
│       └── logging.interceptor.ts
└── modules/
    ├── sync/                   # §6 — the delta-pull and batch write
    ├── events/                 # single-event reads
    ├── tags/
    ├── shares/                 # §10
    ├── billing/                # §9 — RevenueCat webhook, entitlement
    ├── feedback/               # §11
    ├── push/                   # §12 — token registry, FCM fan-out
    ├── devices/
```

Test files sit beside their subjects (`*.spec.ts`); end-to-end tests live in
`test/`.

---

## 5. Data Model

### 5.1 The critical modelling decision: floating versus absolute time

This is the most consequential rule in the schema, and getting it wrong
produces the bug class that destroys ratings in this product category. It
constrains the API, so it belongs here rather than in a client document.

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
representation is populated per row, enforced by a check constraint. The API
must reject a payload that violates it with a 422 rather than passing it to
Postgres and returning a 500.

### 5.2 `events`

| Column | Type | Notes |
|---|---|---|
| `id` | `uuid` | **Client-generated, UUID v7.** Time-ordered, which keeps index locality on sync. The server never mints event ids — the column's `default uuid_generate_v7()` is vestigial and must never be relied on (§5.2.1) |
| `owner_id` | `uuid` | From the JWT, never from the request body |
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
| `updated_at` | `timestamptz` | **Server-stamped.** §7.4 |
| `deleted_at` | `timestamptz` | Soft-delete tombstone, nullable |

#### 5.2.1 Never let the database default an id

`events.id` and `tags.id` carry `default public.uuid_generate_v7()`, which
predates this service and exists for rows created by admin tooling. **The API
must always send an explicit id**, and treat a missing one as a 422 rather than
letting the default fill it in.

A defaulted id produces a row the client can never reconcile: the client has a
local row under its own id, the server has a second row under a different one,
and the delta pull hands the client a duplicate event it will happily insert. The
user sees the same countdown twice, on every device, permanently. Requiring `id`
in the Zod schema (§14.6) is what prevents this; the default is not the guard.

Note also that `uuid_generate_v7()` in the migrations is the widely-circulated
community implementation, flagged in the migrations README as unverified against
RFC 9562. Another reason not to depend on it.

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

This column exists only as a sort key. It is computed and sent by the client,
and this service stores it verbatim.

That looks like misplaced responsibility until you see why: "the next occurrence
of this recurring event" depends on the *device's current local calendar*. A
yearly event on 29 February resolves to 28 February in a non-leap year; a
monthly event on the 31st resolves to the 30th in April; a recurring all-day
event rolls over at the device's local midnight, which the server does not know
and which changes when the user travels.

If the server computed this, two devices in different timezones would disagree
with the server and with each other. Storing what the client computed keeps one
authority for calendar arithmetic.

**Consequence for the API:** never validate or recompute this field. Accept it,
store it, return it.

### 5.4 `recurrence`

A constrained subset of RFC 5545 RRULE, stored as jsonb:

```json
{ "freq": "yearly", "interval": 1, "byMonthDay": 25, "byMonth": 12 }
```

Supported: `daily`, `weekly`, `monthly`, `yearly`, each with an `interval`, plus
`byMonth`, `byMonthDay` and a single `byWeekday`. Deliberately unsupported:
`BYSETPOS`, `COUNT`, `UNTIL`, multi-value `BYDAY`.

**Note the key casing.** These keys are camelCase, unlike every other JSON
payload in this API, which is snake_case. That is a wire-format inconsistency
inherited from the client's stored representation; the recurrence blob is
written and read by the client and passes through this service opaquely. §21
tracks whether to normalise it.

The server validates the blob's shape and rejects unknown `freq` values. It does
not expand the rule.

### 5.5 Working days

`working_days_only` with the `workweek` bitmask means the client counts only
days whose weekday bit is set. **Public holidays are not subtracted** — holiday
calendars are per-country, per-region, and need annual maintenance. The client
labels this "working days" rather than "business days" for exactly that reason.
No server involvement beyond storing the two fields.

### 5.6 Supporting tables

| Table | Key columns | Notes |
|---|---|---|
| `profiles` | `id` | One row per auth user |
| `tags` | `id`, `owner_id`, `name`, `colour` | Unique on `(owner_id, name)`. Free tier capped at 3 — but **not by the server**; see §5.7 |
| `event_tags` | `(event_id, tag_id)`, `owner_id` | Carries `updated_at`/`deleted_at` so a removed assignment can propagate to an offline device |
| `shares` | `id`, `event_id`, `owner_id`, `join_code`, `revoked_at` | §10 |
| `share_members` | `(share_id, user_id)`, `display_name`, `reaction` | |
| `subscriptions` | `user_id`, `entitlement`, `is_active`, `expires_at` | Mirror of RevenueCat state. §9 |
| `device_tokens` | `token`, `user_id`, `platform`, `app_version` | §12 |
| `feedback_tickets` | `id`, `user_id`, `category`, `message`, `diagnostics` | §11 |
| `analytics_events` | `id`, `user_id`, `name`, `properties` | Write-only from the device |
| `calendar_import_rules` | `id`, `owner_id`, `calendar_id`, `title_filter` | A later release |

All tombstoned rows (`deleted_at is not null`) are retained for **90 days** so
deletions reach a device that has been offline, then purged (§13).

### 5.7 The free-tier tag cap is a client rule, not a server one

The schema contains an `enforce_tag_limit()` trigger that caps free users at
three tags, and it can never fire. `tags_owner_write` requires
`has_premium()`, so a free user cannot insert a row into `tags` at all — the
trigger's free-tier branch is unreachable by construction.

That is not a bug in the policy. It follows from sync being premium: **a free
user's tags never reach this database**, so the server cannot be the enforcement
point for a limit on data it never sees. The cap is enforced by the client
against its local database, and it is an ordinary product limit rather than a
security boundary — the worst case if a client ignores it is that a free user has
more local tags than the paywall intends, which costs nothing and syncs nowhere.

The trigger stays as latent defence: if entitlement rules ever change so that
free users do sync, the cap holds on day one instead of being remembered. Its
comment in the migration says so, and this section is the reason **not** to
"fix" the trigger by relaxing the RLS policy that makes it unreachable.

---

## 6. The Sync API

This is the core of the service. Everything else is comparatively conventional.

### 6.1 Design constraints

- Sync is a **paid feature**. Free users run purely local and never call these
  endpoints.
- A user may edit the same event on two devices while **both are offline**. We
  need deterministic convergence, not correctness by luck.
- Full-table transfer is unacceptable. A user with 500 events on mobile data
  must transfer only what changed.
- The client retries indefinitely and cannot tell whether a failed request
  landed, so every write is idempotent.

### 6.2 The client's model, restated

Each client keeps a local queue of pending mutations and a **per-device cursor**
— an opaque string it received from this service (§6.3.1), not a timestamp it
computed. A sync cycle is:

1. Drain the local queue → `POST /v1/sync/events`
2. Pull everything after the cursor → `GET /v1/sync/events?cursor=…`
3. Store the cursor from the response

The client runs this on app foreground, after a push wake, and from a background
refresh task. **The foreground pass is the correctness guarantee**; the other two
are accelerations (§12.4).

### 6.3 `GET /v1/sync/events` — delta pull

```http
GET /v1/sync/events?cursor=eyJ0IjoiMjAyNi0wOC0zMVQwOToxMjo0NC4wMDBaIiwiaSI6IjAxOGY1YjNjLi4uIn0&limit=500
Authorization: Bearer <supabase jwt>
```

| Parameter | Type | Notes |
|---|---|---|
| `cursor` | Opaque string, from a previous response | Omit for a first full sync |
| `limit` | int, 1–500, default 500 | |

**The cursor is opaque and composite.** It is a base64url-encoded
`{ "t": <updated_at>, "i": <id> }`, and the client's only contract is to send
back whatever it last received. Keeping it opaque is what allows §6.3.1 to be
fixed without a v2, so **do not accept a bare timestamp** — a client that
constructs its own cursor freezes the format forever. Reject a malformed or
undecodable cursor with 400 rather than silently treating it as absent, which
would trigger a full resync on every call.

```json
{
  "events": [
    {
      "id": "018f5b3c-...",
      "title": "Vacation",
      "emoji": "✈️",
      "colour": 4280391411,
      "kind": "allDay",
      "local_date": "2026-07-19",
      "instant_utc": null,
      "time_zone": null,
      "recurrence": null,
      "display_format": "monthsDays",
      "working_days_only": false,
      "workweek": 31,
      "reminders": [{ "kind": "oneDayBefore" }],
      "is_pinned": true,
      "next_occurrence_utc": "2026-07-19T00:00:00.000Z",
      "share_id": null,
      "field_versions": { "title": "2026-08-30T11:02:00.000Z" },
      "created_at": "2026-06-01T08:00:00.000Z",
      "updated_at": "2026-08-31T09:12:44.000Z",
      "deleted_at": null
    }
  ],
  "removed_event_ids": [],
  "cursor": "2026-08-31T09:12:44.000Z",
  "has_more": false
}
```

Rules:

- Ordered by `(updated_at, id)` ascending — see §6.3.1. The client resumes from
  `cursor`.
- **Tombstones are included.** A row with `deleted_at` set is how a deletion
  reaches a device that was offline when it happened. Omitting them would leave
  deleted events resurrected forever on a second device.
- `has_more` true means call again with the returned `cursor`.
- Rows the caller can see as a *share member* are returned read-only; §10.4.
- **`removed_event_ids` carries events the caller has lost access to** — a share
  revoked, or their membership removed — since the cursor. These cannot arrive as
  ordinary rows or tombstones, because RLS stops returning them the moment
  access ends; without this field the client keeps a dead event on a widget
  forever. §10.4 specifies how the list is built. Always present, usually empty,
  and empty for a caller who is only ever an owner.

#### 6.3.1 The page boundary is where rows get lost silently

A cursor that is only a timestamp loses rows. Filter `updated_at > :cursor_t` and
two rows sharing a millisecond can straddle a page boundary: the first page ends
on one of them, the next page starts after that timestamp, and the second row is
never sent to that device again. Nothing errors. The device is simply missing an
event permanently, and only a full resync would recover it.

Millisecond collisions are not exotic here — a batch upsert of §6.4 writes up to
100 rows in one transaction, and `set_updated_at()` stamps them all from the
same `now()`, which is *transaction*-scoped in Postgres. **Every batch of more
than one event produces a group of rows with identical `updated_at`.** So this
is the normal case, not an edge case.

Keyset-paginate on the composite instead:

```sql
select * from public.events
 where owner_id = (select auth.uid())
   and (updated_at, id) > (:cursor_t, :cursor_id)
 order by updated_at, id
 limit :limit
```

The response `cursor` carries the `(updated_at, id)` of the **last row in the
page**, not the maximum timestamp. Extend `events_owner_updated_idx` to
`(owner_id, updated_at, id)` so this stays an index-only scan; the same applies
to `tags_owner_updated_idx` and `event_tags_owner_updated_idx` if §6.6 is ever
implemented.

Note the interaction with §7.4: because the server stamps `updated_at`, a client
that reads its own write back through the delta will see a timestamp it did not
choose. That is intended, and it is why the cursor must come from the response
rather than from the client's own clock.

### 6.4 `POST /v1/sync/events` — batch upsert

```http
POST /v1/sync/events
Authorization: Bearer <supabase jwt>
Idempotency-Key: 018f5b40-...
Content-Type: application/json

{
  "events": [
    {
      "id": "018f5b3c-...",
      "title": "Tokyo",
      "kind": "allDay",
      "local_date": "2026-07-19",
      "next_occurrence_utc": "2026-07-19T00:00:00.000Z",
      "field_versions": {
        "title": "2026-08-31T14:20:00.000Z",
        "colour": "2026-08-20T10:00:00.000Z"
      },
      "deleted_at": null
    }
  ]
}
```

Response:

```json
{
  "results": [
    {
      "id": "018f5b3c-...",
      "outcome": "merged",
      "event": { "...": "the row as it now stands" }
    }
  ]
}
```

`outcome` is one of `applied`, `merged`, `rejected_deleted`, or `unchanged`. When
it is `merged`, the server resolved a conflict and the returned `event` is
authoritative — **the client must write it back to local storage**, because its
own version was not what won.

Constraints:

- At most 100 events per request.
- `owner_id` is taken from the JWT. A body that names a different owner is a 403,
  not a silent overwrite.
- `id` must be a well-formed UUID. The server does not mint ids.
- Partial success is normal: one rejected event does not fail the batch. Each
  entry gets its own result.

### 6.5 `POST /v1/sync/events/:id/delete` — tombstone

Soft delete only. There is no `DELETE` verb on events anywhere in this API, and
no hard-delete path outside the scheduled purge (§13).

```json
{ "deleted_at": "2026-08-31T14:30:00.000Z" }
```

Idempotent: deleting an already-deleted event returns 200 with the existing
tombstone.

**The client's `deleted_at` is recorded but is not what the server stores.** This
looks like an exception to §7.4 and is not: `deleted_at` is written with the
server's `now()`, exactly like `updated_at`, because it is the value the 90-day
purge of §13 counts from and a client clock cannot be trusted with retention. The
submitted value is used only as the deletion's *ordering* marker — it enters
`field_versions` under `deleted_at`, so a delete and a concurrent edit resolve by
§7.3 (deletion wins regardless), and a device with a skewed clock cannot shorten
another device's retention window. Log the two values when they differ by more
than an hour; that is the same clock-skew signal as §7.4.

### 6.6 What sync deliberately does not cover in v1

Only `events` sync. Three tables that look like they should be in scope are not,
and each absence has a user-visible consequence worth stating rather than
discovering:

| Table | Status | Consequence |
|---|---|---|
| `tags`, `event_tags` | **No endpoints.** The client is events-only today (`SyncEngine` filters on a single `event` entity type), and its merge explicitly keeps `tag_ids` from the local row | A premium user's tags and tag assignments **do not propagate between their devices**, even though both tables carry `updated_at`/`deleted_at` for exactly that purpose (§5.6). Tags are effectively local-only |
| `analytics_events` | **No ingest endpoint.** The client writes no analytics today; the table's insert policy exists for a future client | No behaviour change. If a client ever starts emitting events, it needs an endpoint here — it must not be given direct Postgres access to get one |
| `calendar_import_rules` | Out of scope, v1.1 feature | — |

Closing the tags gap is a `/v1/sync/tags` and `/v1/sync/event-tags` pair
following the same shape as §6.3 and §6.4 — the delta-pull and keyset cursor
generalise unchanged. Two things make it more than a copy-paste, and are the
reason it is not in v1:

- `event_tags` has a composite primary key `(event_id, tag_id)`, so its upsert
  and its tombstones key on the pair, not on a single id.
- `tags` has a uniqueness constraint on `(owner_id, name)`. Two devices creating
  "Work" offline produce two ids for one name, and the second upsert violates the
  constraint. That needs a merge rule of its own — most likely keeping the
  lower-id row and rewriting the loser's `event_tags` references — which is a
  different problem from the field-level merge of §7 and deserves its own design
  before it is built.

---

## 7. Conflict Resolution

### 7.1 Where the merge happens, and why it moved

**The server performs the merge.** This is a change from a purely client-side
design, and it is a deliberate improvement now that every write passes through
one place: there is a single implementation, it runs inside a transaction, and
two clients cannot interleave into an inconsistent result.

The client retains its own merge implementation as defence-in-depth for the case
where it must reconcile a delta-pull against unsent local edits. The two must
agree. **They are specified by the same rules below** — if you change one,
change both, and keep both test suites in step.

### 7.2 The algorithm

**Last-write-wins on `updated_at`, at field granularity for scalar fields.**

Whole-row LWW would let a title edit on a phone silently discard a colour change
on a tablet. Field-level merge avoids the most common and most annoying class of
loss. Each mutable field carries an entry in `field_versions`; on merge, each
field independently takes the value with the later timestamp.

**Not every field is independent, though.** Three groups merge as units, because
merging their members separately can synthesise a value neither device ever
held:

```ts
// Merged independently, one field at a time.
const MERGEABLE_FIELDS = [
  'title', 'emoji', 'colour', 'notes', 'display_format',
  'working_days_only', 'workweek', 'reminders', 'is_pinned',
] as const;

// Merged as single atomic units — all-or-nothing from one side. §7.3.
const ATOMIC_FIELD_GROUPS = {
  time_shape: ['kind', 'local_date', 'instant_utc', 'time_zone'],
  recurrence: ['recurrence'],
} as const;
```

For each independent field, compare the incoming `field_versions[field]` against
the stored one, falling back to the row's `updated_at` when a field has no
recorded version (which happens for rows written before field versions existed).

For an atomic group, take the **newest version among the group's members** on
each side, compare those two, and copy every member of the group from the
winning side — including the members that are null there. Never mix.

**Ties go to the stored row.** The server stamps `updated_at` on everything that
reaches it, so an exact tie means both sides describe the same server write and
the stored copy is canonical.

### 7.3 Three deliberate exclusions

**Deletion always wins over an edit.** A user who deleted an event on one device
does not want it resurrected by a stale edit from another. If either side has a
tombstone, the result is deleted — regardless of timestamps. The incoming
request gets `outcome: "rejected_deleted"` so the client can drop its pending
edit rather than retry forever.

**The time shape merges as one field, never four.** `kind`, `local_date`,
`instant_utc` and `time_zone` are coupled by the `events_time_shape` constraint
of §5.1, so merging them independently produces rows Postgres refuses to store.

The failure is concrete. Device A converts an event from all-day to timed at
T2, bumping `kind`, `instant_utc` and `time_zone`. Device B, still believing the
event is all-day, edits `local_date` at T3. Field-wise merge takes `kind=timed`
and `instant_utc` from A and `local_date` from B, so all three are non-null, the
check constraint rejects the row, and the endpoint returns 500 to a client that
will retry the same unstorable payload forever. **The §14.6 validation does not
catch this** — the invalid row is synthesised by the merge, not submitted, so it
never passes through a request schema.

Treat the four as the `time_shape` atomic group of §7.2: newest version among
the four on each side decides, and all four are copied from the winner. A merge
result must still be validated against the time-shape invariant before the write
— if it ever fails, that is a bug in the merge, not a client error, and it
belongs in the logs as a 500 rather than being reported to the client as a 422.

**`recurrence` merges whole, not sub-field.** Merging individual recurrence
sub-fields can produce a rule that neither device ever specified — a `yearly`
frequency with a `byWeekday` from a `weekly` rule is not a rule anyone chose. The
blob is taken entirely from whichever side has the later `recurrence` version.

Identity and ownership are never merged: `id`, `created_at` and `owner_id` are
assigned once, and `share_id` is server-authoritative.

### 7.4 Clock skew

**`updated_at` is stamped by the server** — `now()` at the moment the row is
written — for any row that reaches this service. The client's own value is used
only while a row is local-only and unsynced.

This bounds skew to whatever the client's *relative* field ordering says, which
is the only thing it can be trusted about. A device with a wildly wrong clock can
still misorder its own edits; it cannot poison another device's.

Because of this, `field_versions` values submitted by a client are **relative
markers, not trusted times**, and both directions of skew need handling.

**Future-dated versions are clamped, not rejected.** A value more than 24 hours
ahead of `now()` becomes `now()`. Clamp rather than 4xx: the client cannot fix
its own clock in response to an error, so rejecting the batch turns a wrong clock
into a permanent sync failure, while clamping keeps the device converging.
Accepting the value as sent is the one thing that must not happen — a version a
year in the future wins every merge for that field forever, and the user's other
device silently stops being able to edit it.

**Past-dated versions are the quieter bug, and are not clamped.** A device whose
clock is a year slow loses every field comparison against the stored row, so its
edits vanish with no error on either side — the user retypes a title, sees it
revert after the next sync, and has no way to understand why. This cannot be
fixed by clamping (a stale-but-legitimate offline edit looks identical to a
skewed one), so it is handled by making it visible:

- Compare the client's newest submitted version against the request's arrival
  time on every batch, and emit the difference as a metric (§16).
- When a whole batch loses every field to the stored row *and* its versions are
  more than 24 hours behind, log it at warn with the user and device. That
  pattern is a skewed clock rather than a genuine conflict; nothing else produces
  it.

Both directions counted together give the "clock skew" signal in §16. Neither is
a client-facing error.

---

## 8. Authentication and Authorization

### 8.1 Identity comes from Supabase Auth

This service issues no tokens. It verifies the JWT that Supabase Auth issued to
the client.

**Anonymous sign-in on first launch.** Free users never see a signup wall — the
client obtains an anonymous session immediately, which gives every device a
stable user id for feedback tickets and analytics without collecting anything.
Anonymous users are ordinary authenticated principals here; they simply hold no
entitlement.

Upgrade paths (Apple, Google, email magic link) are offered only when the user
reaches for a feature that needs an account. **Linking preserves the user id**,
so tickets and local data carry over and this service needs no migration logic.

### 8.2 Token verification

Verify with the project's JWKS endpoint (asymmetric ES256/RS256), caching the
key set and refreshing on unknown `kid`:

```
https://<project>.supabase.co/auth/v1/.well-known/jwks.json
```

Projects still on the legacy symmetric secret verify HS256 against
`SUPABASE_JWT_SECRET`. **Support the asymmetric path as primary.** Confirm which
your project issues before writing the guard, and prefer migrating to
asymmetric — it means this service never holds a signing secret.

Verify, in order: signature, `exp`, `aud` (`authenticated`), and issuer. Extract
`sub` as the user id and `is_anonymous` as a claim. Reject anything else with 401
and no detail.

```ts
@Injectable()
export class JwtGuard implements CanActivate {
  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const token = extractBearer(request.headers.authorization);
    if (!token) throw new UnauthorizedException();

    const claims = await this.verifier.verify(token);
    request.user = { id: claims.sub, isAnonymous: claims.is_anonymous === true };
    return true;
  }
}
```

Applied globally; opt out per-route with a `@Public()` decorator. **Default-deny
is the point** — a new controller is protected before anyone remembers to think
about it. The only public routes are the health check and the RevenueCat webhook,
which authenticates by signature instead (§9.2).

### 8.3 Entitlement

A single entitlement identifier, `premium`, granted by any of three products
(monthly, annual, lifetime). Enforced with a guard:

```ts
@Post('events')
@Premium()
async upsert(@CurrentUser() user: AuthUser, @Body() body: UpsertEventsDto) { … }
```

`EntitlementGuard` reads the `subscriptions` table and treats a row as active
when `is_active` is true and `expires_at` is either null (lifetime) or in the
future. Cache per user for 60 seconds; the webhook invalidates on change.

**This is the enforcement point.** The client also gates its UI on entitlement
read from the billing SDK's cache — that is an affordance, so the paywall appears
instantly and works offline. It is not a security boundary and must never be
treated as one.

Premium-gated: the sync endpoints, share creation, and device-token
registration. Deliberately **not** gated: feedback (§11), which is available to
every user including anonymous ones and is never paywalled.

### 8.4 Row-level security as defence-in-depth

RLS stays enabled on every table. **User requests are served on a connection
that is *subject* to it**, with the caller's identity passed through, rather
than on the service role.

That costs a little ergonomics and buys a great deal: a missing `WHERE owner_id`
in a query becomes an empty result instead of a cross-tenant data leak.

#### 8.4.1 How the caller's identity reaches Postgres

Every policy in the schema is written as `(select auth.uid()) = owner_id`, and
`auth.uid()` reads `request.jwt.claims` from the session. Under transaction-mode
pooling a session-level `SET` does not survive, so identity must be established
**inside each transaction**, and every query must therefore run in one:

```ts
await db.transaction().execute(async (trx) => {
  await sql`select set_config('request.jwt.claims', ${JSON.stringify(claims)}, true)`.execute(trx);
  await sql`set local role authenticated`.execute(trx);
  // …the actual queries…
});
```

Both statements are transaction-local (`true`, and `set local`), so a pooled
connection cannot leak one caller's identity to the next. Two details bite if
missed:

- **The role must literally be `authenticated`.** `has_premium(uuid)` and
  `is_staff()` are `security definer` with `grant execute … to authenticated`
  only, so a bespoke role gets a permission error from inside a policy — which
  surfaces as an opaque failure, not an obvious one.
- **Claims must be the full JWT claim set**, not just `sub`. `auth.uid()` reads
  `->>'sub'` and `auth.role()` reads `->>'role'`; the staff-flag guard in
  `profiles` depends on the latter.

This resolves the mechanism half of §21 #2. What remains open there is only
whether to use the Supabase pooler or a per-request connection — the code above
works under either.

#### 8.4.2 Three connection tiers

RLS-subject access is not sufficient for every write this service performs. The
existing policies were authored for a client-direct plus Edge Function
topology, and several tables deliberately have no policy for the operations §9
to §12 require. Three configured connections, and nothing else:

| Tier | Role | Used by | May touch |
|---|---|---|---|
| **User** | `authenticated`, claims per transaction (§8.4.1) | Every authenticated request path | `events`, `tags`, `event_tags`, `shares`, `share_members` (own row), `feedback_tickets`, `device_tokens`, `profiles` |
| **Elevated** | Service role | The four operations below, and nothing more | `subscriptions`, `share_members` (insert on join), `share_push_ledger`, Storage signed URLs |
| **Jobs** | Service role, separate pool | §13 only. Never handles a user request | Everything |

The four elevated operations, each with the reason no user-tier path exists:

| Operation | Why elevated |
|---|---|
| §9.2 webhook writes `subscriptions` | The table has no write policy by design, and a webhook has no caller identity to pass |
| §10.3 `POST /v1/shares/join` inserts `share_members` | `share_members` has **no INSERT policy** — joining was the rate-limited Edge Function's job, and is now this endpoint's |
| §12.3 push coalescing writes `share_push_ledger` | Service-role-only table, no policies |
| §11.4 minting a signed upload URL | Requires the service-role key |

Each of these is a place where a missing predicate becomes a cross-tenant leak,
so each must carry its own explicit ownership check in application code — the
join endpoint verifies the code resolves to a live share before inserting, the
webhook keys on `revenuecat_app_user_id`, the signed URL is scoped to the
caller's own folder. **Keep the elevated path to these four.** Adding a fifth
should be a reviewed decision, not a convenience; §15 says to grep for it.

---

## 9. Billing and Entitlement Reconciliation

### 9.1 The products

| Product | Store identifier | Type |
|---|---|---|
| Monthly | `sooner_premium_monthly` | Auto-renewing |
| Annual | `sooner_premium_annual` | Auto-renewing, 7-day trial |
| Lifetime | `sooner_premium_lifetime` | Non-consuming |

All three grant the same `premium` entitlement. The distinction matters for
revenue reporting, not for access control — write authorization checks against
the entitlement, never against a product id.

### 9.2 `POST /v1/webhooks/revenuecat`

The webhook is **the source of truth** for the `subscriptions` table. The client
reads entitlement from the billing SDK's local cache for UI gating; that cache
is never trusted here.

Verification, before parsing anything:

1. Compare the `Authorization` header against the configured shared secret using
   a **constant-time comparison**.
2. Reject unverified payloads with 401 and log the attempt with source IP.
3. Only then parse the body.

Idempotency: RevenueCat retries, and events can arrive out of order. Store the
event id and ignore duplicates. Compare the event's timestamp against the stored
row's `updated_at` and **ignore anything older** — a delayed `RENEWAL` must not
overwrite a later `CANCELLATION`.

Map to `subscriptions`: `is_active`, `will_renew`, `is_trial`, `product_id`,
`store`, `purchased_at`, `expires_at` (null for lifetime), `unsubscribed_at`, and
`revenuecat_app_user_id`.

The client calls the billing SDK's `logIn(userId)` with its Supabase user id at
session start, which is what makes the app user id in the webhook match a row
here. **Without that, entitlement cannot be reconciled at all** — if you see
webhooks arriving with unrecognised app user ids, that call is missing or running
too late.

Return 200 quickly. Do the work synchronously only while it stays fast; move to a
queue if it does not.

---

## 10. Sharing

### 10.1 The flow

```mermaid
sequenceDiagram
    participant A as Owner
    participant API as NestJS
    participant PG as Postgres
    participant W as Web page
    participant B as Joiner

    A->>API: POST /v1/shares { event_id }
    API->>API: verify premium
    API->>PG: insert shares(join_code)
    API-->>A: { join_code, url }
    A->>B: share link (iMessage / WhatsApp / Stories)
    B->>W: opens https://sooner.app/c/ABC234
    alt app installed
        W-->>B: universal link → app opens
        B->>API: POST /v1/shares/join { join_code }
        API->>PG: insert share_members
        API-->>B: share + event
    else app not installed
        W-->>B: server-rendered countdown + install CTA
    end
```

The web fallback is not a consolation prize: it renders the countdown
server-side, which makes shared links indexable and turns every share into a
landing page.

### 10.2 Join codes

Six characters from a 31-symbol unambiguous alphabet:

```
ABCDEFGHJKMNPQRSTUVWXYZ23456789
```

No `0`/`O`, no `1`/`I`/`L` — these codes get read aloud, typed from screenshots
and transcribed out of group chats. That gives **~887 million** combinations
(31⁶ = 887,503,681).

#### 10.2.1 Three sources disagreed; this is the resolution

Do not re-derive this. Before v1.1 the alphabet was specified three different
ways, and two of them were wrong:

| Source | Alphabet | Combinations |
|---|---|---|
| This document, before v1.1 | 32 symbols — but the printed string contained `L`, contradicting its own "no `1`/`I`/`L`" | ~1.07bn |
| `generate_join_code()` in the migration | 31 symbols, no `L` | ~887M |
| `shares.join_code` check constraint | `^[A-HJ-NP-Z2-9]{6}$` — the `J-N` range admits `L` | ~1.07bn |

**31 symbols wins**, because it is the one that matches the stated rationale:
`L` is misread as `1` in exactly the situations these codes are used in. The
difference in space size is immaterial — see the rate-limiting note below — so
consistency is the only thing worth optimising for here.

Two consequences, both of which need a follow-up migration (the existing ones
have never been executed, so this is an in-place edit rather than a schema
change):

- **Tighten the check constraint to `^[A-HJKMNP-Z2-9]{6}$`.** As written it
  accepts a code this service will never mint, which means a hand-typed or
  hand-inserted `L` code can exist, be joinable, and be unreproducible.
- **Drop `public.generate_join_code()`.** Code generation moves into this
  service, so the SQL helper becomes dead code — and it is dangerous dead code,
  because it uses `random()`, which is not a CSPRNG. Leaving a
  guessable-code generator in the schema for a future caller to find is worse
  than having none. Update its column comment, which still documents the old
  count.

#### 10.2.2 Generating a code

Use a **CSPRNG**, and take care not to reintroduce bias: 256 is not a multiple
of 31, so `randomBytes(6).map(b => alphabet[b % 31])` skews toward the first
ten symbols. `crypto.randomInt` does the rejection sampling for you:

```ts
const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';  // 31 symbols, §10.2.1

const joinCode = () =>
  Array.from({ length: 6 }, () => ALPHABET[randomInt(ALPHABET.length)]).join('');
```

Retry on unique-violation; three collisions in a row means something is wrong
with the generator, so log it rather than looping.

**Entropy is not the defence.** Rate limiting is. `POST /v1/shares/join` is
capped at **10 attempts per user per hour**; without that cap, a
hundreds-of-millions-wide code space is enumerable by a determined attacker and
the choice of alphabet buys nothing. Note that this limit currently has no
database backstop — it was the rate-limited `join-share` Edge Function's job,
and `share_members` has no INSERT policy to enforce it against (§8.4.2) — so
the limiter in this service is the only thing standing in front of enumeration.
Give it a shared store, not per-instance memory (§14.5).

### 10.3 Endpoints

| Method | Path | Notes |
|---|---|---|
| `POST` | `/v1/shares` | Premium. Body `{ event_id }`. Returns the code and the share URL |
| `POST` | `/v1/shares/join` | Rate-limited. Body `{ join_code }` |
| `POST` | `/v1/shares/:id/revoke` | Owner only. Sets `revoked_at` |
| `GET` | `/v1/shares/:id/members` | Members may see each other |
| `PUT` | `/v1/shares/:id/reaction` | Body `{ reaction }`. A single emoji |

Error semantics for `join`, all of which the client renders as distinct
messages:

| Status | Meaning |
|---|---|
| 404 | No share for that code |
| 410 | The owner revoked it |
| 409 | Already a member |
| 429 | Rate limit reached |

### 10.4 Permissions

**Sharing is one-way.** The owner edits; members view and react. Collaborative
editing introduces a merge problem across untrusted parties for no proven
demand.

The consequence for §6 is worth stating explicitly: a share member's delta pull
returns the shared event **read-only**, and any write a member submits for an
event they do not own is a 403. There is no conflict to resolve on this path —
it is strictly owner-to-member replication. Member reactions write to
`share_members`, never to the event, and are last-write-wins per member.

#### 10.4.1 Revocation must be pushed, not inferred from absence

Revoking sets `revoked_at`. The next member pull must **stop returning the event**
*and* tell the member it is gone, so the client deletes it locally rather than
leaving an orphan on a widget forever.

The second half does not happen by itself, and this is the trap: the
`events_shared_select` policy requires `s.revoked_at is null`, so the instant a
share is revoked the event simply **stops appearing in the member's delta**. A
row that vanishes from a delta pull is indistinguishable from a row that did not
change. The member's client keeps the event, keeps counting down to it, and keeps
it on a home-screen widget indefinitely — the exact failure the paragraph above
is trying to prevent.

So the delta pull returns removals explicitly, in the `removed_event_ids` field
of §6.3. Building it takes a second query on the member's path, and it must read
`shares`, not `events` — `events_shared_select` is exactly the policy that has
stopped matching, whereas `shares_member_select` carries no `revoked_at`
predicate, so a member can still see the share row and its `event_id` after
revocation. That is what keeps this on the ordinary user tier of §8.4.2 rather
than requiring elevated access:

```sql
select s.event_id
from public.shares s
join public.share_members m on m.share_id = s.id
where m.user_id = (select auth.uid())
  and s.revoked_at is not null
  and s.revoked_at > :cursor_t
```

That the member retains visibility of a revoked `shares` row is load-bearing
here, not incidental — the migration comments it as "so the client can detect
revocation (§12.4)". Do not add a `revoked_at is null` filter to that policy
without replacing this mechanism.

Rules for it:

- Filtering on `revoked_at > :cursor_t` keeps the list bounded, so a member who has
  joined and lost many shares over time does not carry them in every response.
- A member removed from a share (their `share_members` row deleted) needs the
  same treatment. Deleting the row destroys the evidence needed to notify them,
  so **removal is a revocation of that member's access recorded before the row
  goes away** — either soft-delete `share_members` with a `deleted_at`, or emit
  the removal at the time of the action and let the push of §12 carry it. Settle
  this before implementing `POST /v1/shares/:id/revoke`; it is the one place
  where the current schema cannot express what the client needs.
- An owner's own events never appear here. Owners delete via §6.5 tombstones,
  which the ordinary delta already carries.

`removed_event_ids` is advisory-safe: a client that receives an id it does not
have simply ignores it, so a duplicate or late removal costs nothing.

### 10.5 Change propagation

Three independent paths, in descending order of speed and reliability:

| Path | Latency | Reliability |
|---|---|---|
| Realtime subscription | Seconds | Foregrounded app only |
| Silent push → background pull (§12) | Seconds to minutes | Best-effort |
| Foreground pull on resume | Next app open | **Unconditional — the guarantee** |

Realtime reaches the client directly from Postgres replication; this service is
not in that path and needs no code for it. It works because writes land in
Postgres regardless of who performs them.

---

## 11. Feedback and Diagnostics

### 11.1 Why this is engineering, not support

Two of the product's highest-severity risks — silent widget and notification
failure on Android OEM devices, and ad experience dragging the store rating down
— are both **invisible without user reports**. A feedback path with auto-attached
diagnostics converts "it doesn't work" into a debuggable ticket, and it is the
only instrument available for the OEM problem.

Treat this module as a telemetry pipeline with a text field attached, not as a
contact form.

### 11.2 `POST /v1/feedback`

Available to every user including anonymous sessions. **Never paywalled.**

```json
{
  "category": "widget_not_updating",
  "message": "free text, max 4000 chars",
  "email": "optional, user-supplied",
  "attachment_path": "feedback-attachments/…",
  "diagnostics": {
    "app_version": "1.0.3", "build": "412",
    "platform": "android", "os_version": "14",
    "device_model": "Xiaomi 23127PN0CG", "manufacturer": "Xiaomi",
    "locale": "es-ES", "time_zone": "Europe/Madrid",
    "notification_permission": "granted",
    "exact_alarm_permission": "denied",
    "battery_optimisation_exempt": false,
    "widgets_installed": 2,
    "event_count": 47,
    "premium": true,
    "last_sync_at": "2026-08-31T08:44:00Z",
    "last_sync_error": "timeout"
  }
}
```

Categories: `bug`, `widget_not_updating`, `notification_missed`, `billing`,
`feature_request`, `other`.

### 11.3 The diagnostics payload contains no PII

Counts, versions, permission states and error codes only. No event titles, no
notes, no tag names, no advertising identifier, no email unless the user typed
one. **The client shows the exact payload to the user before submission** — if we
would be uncomfortable showing it, it does not belong in there.

The database cannot validate the absence of PII. This is enforced by client
construction and by code review. **Adding a field to this object needs a second
pair of eyes**, and a free-text field other than `message` needs a reason.

Server-side, strip anything not in the known key set rather than storing unknown
keys — a client bug that starts attaching titles should not silently fill the
database with them.

### 11.4 Rate limiting and attachments

Rate-limit per user (a handful per hour). A user hitting the limit is usually a
retry loop, not abuse, so return 429 with a `Retry-After` and let the client back
off.

Screenshots go to Supabase Storage in a private bucket. **This service mints a
short-lived signed upload URL**; the client uploads directly and then submits the
returned path with the ticket. Cap at 2 MB and auto-delete 180 days after ticket
resolution (the `purge-resolved-attachments` job of §13).

Verify the submitted path belongs to the caller before accepting it on a ticket.
Concretely, the first path segment must equal the caller's user id, matching the
`feedback_attachment_insert` storage policy:

```ts
if (path.split('/')[0] !== user.id) throw new ForbiddenException();
```

Without that check a user can attach *someone else's* screenshot to their own
ticket by guessing a path, and staff reading the admin console would see it
attributed to the wrong reporter. The bucket's own policies stop them reading it
directly; they do not stop them referencing it.

---

## 12. Push Notifications

### 12.1 Purpose

Realtime only reaches a foregrounded app. To propagate a shared-event change to a
device whose app is backgrounded or terminated — **which is the normal case** —
we need a push.

### 12.2 Token registry

`POST /v1/devices/token` with `{ token, platform, app_version }`, owner-scoped,
upserted on the token as primary key.

Registered **only for users with sync enabled.** Free users have nothing to sync
and are never sent a push. Prune tokens when FCM reports `UNREGISTERED`.

### 12.3 Fan-out

Triggered by a write to a shared event in §6.4, in the same request but after
the transaction commits.

1. Select member device tokens for the share, **excluding the actor's own
   devices** — nobody needs a push telling them what they just did.
2. Send a content-free data message.
3. Prune tokens FCM rejects.

Coalesce: **at most one push per share per 60 seconds**, tracked in a small
ledger table. An owner editing a title character by character must not fan out
fifty wake-ups. Reuse the existing `share_push_ledger` table and its
`should_send_share_push(share_id)` function rather than adding a second ledger —
it already does the check-and-claim in one statement, which is what makes
coalescing correct under concurrency. It is a service-role-only table, so this
call runs on the elevated tier (§8.4.2).

#### 12.3.1 The database webhook must be decommissioned first

`supabase/migrations/…090400_device_tokens.sql` provisions a Supabase Database
Webhook on `public.events` → the `notify-share-members` Edge Function, which is
how fan-out worked when the client wrote to Postgres directly. **That path and
this one both fire on the same write.** Leaving both enabled sends every member
two wake-ups per change and runs two independent 60-second coalescing windows
against the same ledger, so neither window is respected.

In-service fan-out is the one that survives, because it is the only one that
knows who the actor was and can exclude their devices. Concretely, before
shipping §12: disable the Database Webhook in the Supabase dashboard (it is
dashboard configuration, not migration state, so `db reset` will not remove it),
and remove the `notify-share-members` Edge Function from deployment. Keep
`share_push_ledger` and `should_send_share_push()`; they are still used, now by
this service.

### 12.4 The payload carries no content

```json
{ "type": "share_changed", "share_id": "018f5b3c-...", "v": 1 }
```

No title, no date, no member name. It is a wake signal; the device pulls the
actual data over an authenticated channel. This keeps event content out of
Google's and Apple's infrastructure and means the payload needs no privacy
review.

### 12.5 Silent push is not a guarantee, and the design must not assume it

| | iOS | Android |
|---|---|---|
| Type | `content-available: 1`, `apns-push-type: background`, priority 5 | Data-only, normal priority |
| Delivery | **Best-effort, throttled** — roughly 2–3/hour, suppressed in Low Power Mode and after a force-quit | Delayed by Doze; OEM power managers may drop it entirely |

It is an optimisation that makes shared events feel live. **Correctness comes
from the client's unconditional foreground pull.** Anyone who treats background
push as reliable delivery will ship a bug that reproduces only on someone else's
phone.

Practically, for this service: never make a state transition that only completes
if a push is received, and never report success to a user on the basis of a push
having been sent.

---

## 13. Scheduled Jobs

**Scheduling lives in Postgres, via `pg_cron`. This service has no scheduler.**
Five jobs, all of them SQL, already installed by
`supabase/migrations/…090800_maintenance.sql` and `…20260904090000_idempotency.sql`.

| Job | Schedule | Purpose | Implementation |
|---|---|---|---|
| `purge-tombstones` | Daily 03:00 | Hard-delete rows with `deleted_at` older than 90 days | `call purge_tombstones()` |
| `purge-stale-tokens` | Weekly | Remove device tokens unseen for 180 days | `purge_stale_device_tokens()` |
| `purge-resolved-attachments` | Weekly | Delete feedback screenshots 180 days after ticket resolution (§11.4) | `purge_resolved_attachments()` |
| `refresh-analytics` | Hourly | Refresh the materialised views the admin dashboards read | `refresh_analytics_views()` |
| `purge-idempotency-keys` | Daily 03:15 | Delete `idempotency_keys` rows older than 24 hours (§14.4.1) | `purge_idempotency_keys()` |

Pruning tokens that **FCM actively reports dead** is not on this list: that
happens inline in the fan-out of §12.3, which is the only place that learns
about an `UNREGISTERED` response. The weekly job is the separate, slower sweep
for tokens that simply went quiet.

### 13.1 Why pg_cron rather than `@nestjs/schedule`

The schedules already exist and work. Adopting `@nestjs/schedule` as well
would mean **every job running twice** on overlapping schedules — harmless for
the idempotent purges, but `refresh-analytics` uses `REFRESH MATERIALIZED VIEW
CONCURRENTLY`, and two concurrent refreshes of one view means a noisy failure
every hour.

What this decision buys:

- No dependency on the deployment target running a persistent process, which
  keeps §21 #6 from being able to break the maintenance path. A serverless
  target is now a viable answer to that question.
- No distributed lock needed before a second API instance exists — `pg_cron`
  runs each job once, in the database, however many API instances there are.
  That removes the §21 #7 prerequisite entirely.
- The purge functions are `security definer`, so the jobs need no service-role
  connection from the API. The **jobs tier of §8.4.2 is consequently unused**;
  keep the second `DATABASE_URL_ADMIN` connection configured anyway, because
  §9.2, §10.3, §11.4 and §12.3 still need the elevated tier.

What it costs, and the mitigation: `pg_cron` gives you no Sentry context and no
metrics — job history is `cron.job_run_details` and `raise log` output only.
Every function therefore logs its row counts (`purge_tombstones` logs events
and tags separately), and the observability of §16 should include an alert on a
job that has not succeeded within twice its interval. A purge that silently
stops is invisible until storage grows.

**Do not add `@nestjs/schedule`.** If a job ever genuinely needs application
code — an external API call, say — that is the signal to move *that one* job to
a queue with retries and visibility (BullMQ), not to stand up a second
scheduler beside this one.

### 13.2 The 90-day tombstone window

Comfortably longer than any realistic offline period. Shortening it risks
resurrecting deleted events on a device that was away longer than the window;
lengthening it costs storage for no benefit.

`purge_tombstones` is **chunked and idempotent** — a single unbounded `DELETE`
across a large table holds row locks for the whole statement. It is written as
a *procedure* so it can `commit` between batches of 5 000, which is why it is
scheduled with `call` rather than `select`. Confirm on the first
`supabase db reset` that pg_cron executes a transaction-controlling procedure
cleanly; if it will not, fall back to a non-committing loop and accept the
longer locks.

**When to graduate to a real queue:** not for these jobs. Reach for BullMQ if
webhook processing (§9.2) or push fan-out (§12.3) ever needs retries with
visibility — those are request-path work with external dependencies, which is a
different problem from periodic maintenance.

---

## 14. API Conventions

### 14.1 Versioning

URI-prefixed: `/v1/…`. The client ships in app stores and old versions run for
months, so **breaking a v1 contract is not an option** — add v2 alongside.

### 14.2 Casing

Request and response bodies are **snake_case**, matching the database columns and
the client's stored representation. The single exception is the `recurrence`
blob's internal keys (§5.4).

### 14.3 Errors

RFC 9457 problem details, via a global exception filter:

```json
{
  "type": "https://sooner.app/problems/entitlement-required",
  "title": "Premium entitlement required",
  "status": 403,
  "detail": "Sync requires an active premium entitlement.",
  "instance": "/v1/sync/events"
}
```

| Status | Used for |
|---|---|
| 400 | Malformed request |
| 401 | Missing or invalid token |
| 403 | Authenticated but not permitted, including entitlement failures |
| 404 | Not found, or not visible to this caller |
| 409 | Conflict — already a member, duplicate |
| 410 | Gone — revoked share |
| 422 | Semantically invalid, e.g. a time-shape violation (§5.1) |
| 429 | Rate limited. Always include `Retry-After` |
| 500 | An unexpected fault. Never a domain outcome — a constraint violation reaching the client as a 500 is a bug in validation (§14.6), and a merge producing an unstorable row is a bug in §7.3 |
| 503 | Dependency unavailable, e.g. Postgres unreachable. Include `Retry-After`; the client's backoff reads it |

`Retry-After` on 429 and 503 is not decoration: without it every client invents
its own backoff, and a thundering herd after an outage is what turns a brief
database blip into a sustained one.

**Never leak whether a resource exists** when the caller cannot see it. A share
code that belongs to someone else and a share code that does not exist both
return 404.

### 14.4 Idempotency

Mutating endpoints accept an `Idempotency-Key` header. Store key → response for
24 hours and replay on repeat. This is not optional decoration: the client
retries indefinitely on an unreliable network and cannot distinguish "request
lost" from "response lost".

#### 14.4.1 Where the keys live

**In Postgres, not in memory.** An in-process cache loses every key on deploy —
which is precisely when clients are retrying — and a second instance (§21 #7)
would replay nothing at all, silently reverting this section to decoration. The
table does not exist in the current migrations and must be added:

```sql
create table public.idempotency_keys (
  user_id      uuid        not null references auth.users(id) on delete cascade,
  key          text        not null check (char_length(key) between 8 and 255),
  endpoint     text        not null,
  fingerprint  text        not null,          -- sha256 of the canonical request body
  status       smallint,                      -- null while in flight
  response     jsonb,
  created_at   timestamptz not null default now(),
  primary key (user_id, key)
);

alter table public.idempotency_keys enable row level security;

create policy idempotency_owner_all on public.idempotency_keys
  for all using ((select auth.uid()) = user_id)
          with check ((select auth.uid()) = user_id);

create index idempotency_created_idx on public.idempotency_keys (created_at);
```

**The key is scoped per user**, hence the composite primary key. A global key
namespace would let one caller present another's key and be handed their
response — a cross-tenant leak through the retry path. Because the policy is
owner-scoped, this stays on the user tier of §8.4.2 and needs no elevated
access.

#### 14.4.2 The protocol

Insert first, and let the unique constraint be the lock:

1. `insert … on conflict do nothing` with `status` null. **No row inserted**
   means a request with this key already exists — go to 3.
2. Row inserted: run the handler, then write `status` and `response`.
3. Existing row: if `fingerprint` differs, the client has reused a key for a
   different body — that is a client bug, not a retry, so **422** and do not
   execute. If `status` is null the original is still in flight; return **409**
   with a `Retry-After` rather than running the work twice. Otherwise replay the
   stored status and body verbatim.

Three details that decide whether this actually works:

- **Do not store 5xx responses.** A retry after a server error must be allowed
  to succeed. Delete the row instead, so the key is reusable.
- **A §6.4 batch replays whole.** One key covers the request, not the events
  inside it, and partial success is normal there — so the replayed body is the
  entire original `results` array, including the entries that were `rejected_deleted`.
  A client that retries a batch and gets a subset back would re-queue events
  that already landed.
- **The fingerprint must be canonical.** Hash a normalised serialisation (sorted
  keys), or a retry that differs only in property order looks like key reuse and
  gets a 422 in the middle of a sync cycle.

Keys expire after 24 hours, purged by the job in §13 — the client's backoff
never stretches beyond that, and retaining them longer only widens the window
for a fingerprint mismatch on a key the client has long forgotten.

### 14.5 Rate limits

| Endpoint | Limit |
|---|---|
| `POST /v1/shares/join` | 10 / user / hour |
| `POST /v1/feedback` | 5 / user / hour |
| `POST /v1/sync/events` | 60 / user / minute |
| Everything else | 300 / user / minute |

**`@nestjs/throttler` stores counters in memory by default**, which makes every
limit here per-instance: two instances mean twice the stated limit, and a
restart resets every window. That is tolerable for the sync and catch-all rows,
which exist to protect this service. It is not tolerable for
`POST /v1/shares/join`, which is the sole defence against join-code enumeration
(§10.2.2) — that one needs a shared store, or a database-backed counter, before
a second instance exists (§21 #7).

Two limits also have database backstops that predate this service, and both
raise `check_violation` with a `hint`: `enforce_feedback_rate_limit()` (5/hour,
matching the table above) and `enforce_tag_limit()` (the free-tier tag cap).
**Map those to 429 and 403 respectively**; letting a Postgres constraint error
reach the client as a 500 is the same failure mode §5.1 warns about for time
shape.

### 14.6 Validation

One Zod schema per payload, producing the DTO type, the runtime validation and
the OpenAPI fragment:

```ts
export const upsertEventSchema = z.object({
  id: z.string().uuid(),
  title: z.string().min(1).max(120),
  kind: z.enum(['allDay', 'timed']),
  local_date: z.string().date().nullable().optional(),
  instant_utc: z.string().datetime({ offset: true }).nullable().optional(),
  time_zone: z.string().nullable().optional(),
  // …
}).superRefine((value, ctx) => {
  // The time-shape invariant of §5.1, checked here so a violation is a 422
  // rather than a Postgres constraint error surfacing as a 500.
  const allDay = value.kind === 'allDay';
  const shapeOk = allDay
    ? value.local_date != null && value.instant_utc == null && value.time_zone == null
    : value.instant_utc != null && value.time_zone != null && value.local_date == null;

  if (!shapeOk) {
    ctx.addIssue({
      code: z.ZodIssueCode.custom,
      message: allDay
        ? 'allDay events require local_date and must not carry an instant or zone'
        : 'timed events require instant_utc and time_zone and must not carry local_date',
    });
  }
});
```

Validate `time_zone` against the IANA database rather than accepting any string —
a typo here produces a countdown that is wrong by hours on the user's home
screen, and the client cannot detect it. `Intl.supportedValuesOf('timeZone')`
is sufficient and needs no dependency.

Four more fields need validation the database cannot provide:

| Field | Rule | Why the DB cannot do it |
|---|---|---|
| `emoji` | Exactly one grapheme cluster | The check constraint is `char_length(emoji) <= 8`, which counts *characters*, so an eight-character string of eight different emoji passes. Use `Intl.Segmenter` and count segments, not code units |
| `workweek` + `working_days_only` | Reject `working_days_only = true` with `workweek = 0` | The constraint allows `0`. A working-days countdown where no weekday counts has no next occurrence at all — the client either divides by zero or loops. See the check constraint added alongside this rule |
| `reminders` | Array of known offset shapes | It is `jsonb not null default '[]'` with no shape validation anywhere. The client parses it straight into notification scheduling, so a malformed entry is a crash on a background isolate, in code the user cannot see failing |
| `recurrence` | Known `freq`, `interval` ≥ 1, ranges on `byMonth`/`byMonthDay`/`byWeekday` | jsonb accepts anything (§5.4) |

```ts
export const reminderSchema = z.discriminatedUnion('kind', [
  z.object({ kind: z.literal('atTime') }),
  z.object({ kind: z.literal('oneDayBefore') }),
  z.object({ kind: z.literal('oneWeekBefore') }),
  z.object({ kind: z.literal('custom'), minutes_before: z.number().int().min(0).max(525600) }),
]);
```

Mirror the client's `Reminder` union here exactly, and treat a mismatch between
the two as a contract test failure (§18) rather than something to be lenient
about — leniency here means storing a reminder that no device can schedule.

---

## 15. Security

| Area | Control |
|---|---|
| Transport | TLS 1.2+ throughout. HSTS at the edge |
| Authentication | Supabase-issued JWT, verified against JWKS (§8.2). This service issues no tokens |
| Authorization | Guards in this service, with Postgres RLS as defence-in-depth (§8.4) |
| Secrets | Environment only, injected by the platform. Never committed, never logged. The service-role key reaches only the elevated and job connections of §8.4.2 |
| Webhook authenticity | Constant-time secret comparison before parsing (§9.2) |
| SQL injection | Parameterised queries only. Kysely makes this the default; raw SQL requires review |
| PII | Email only if volunteered. No contacts, no location, no advertising identifier. Diagnostics are counts and states (§11.3) |
| Logging | Never log tokens, JWTs, webhook bodies, event titles or notes. Log user ids, not emails |
| GDPR / CCPA | Account deletion cascades through foreign keys and Storage. Data export produces JSON |
| Dependency hygiene | `npm audit` in CI. Renovate for updates |

Two things worth calling out because they are easy to get wrong:

**Do not log request bodies by default.** A convenient global body-logging
interceptor will put event titles — which are personal, sometimes intensely so;
this product is used for pregnancies, sobriety and deployments — into your log
aggregator. Log method, path, status, duration, user id and correlation id.

**The service-role key bypasses RLS.** Every use is a place where a query bug
becomes a cross-tenant leak. It is confined to the four elevated operations
enumerated in §8.4.2 — grep for it in review, and treat any fifth use site as a
finding. The scheduled jobs of §13 need it not at all: they run inside Postgres
as `security definer` functions.

---

## 16. Observability

- **Structured logging** via `nestjs-pino`, JSON, one line per request, with a
  correlation id propagated from an inbound `X-Request-Id` or generated.
- **Errors** to Sentry, with user id as context and request body excluded.
- **Health** at `GET /health` (liveness, no dependencies) and
  `GET /health/ready` (readiness, checks the database).
- **Metrics** worth having from day one, because each maps to a user-visible
  failure:

| Metric | Why it matters |
|---|---|
| Sync write latency, p50/p95/p99 | The client debounces around this |
| Sync conflict rate, and merges per outcome | A spike means the merge rules are wrong |
| Rejected-deleted count | A spike means clients are retrying dead edits |
| Push fan-out success and `UNREGISTERED` rate | The early signal for a token-registry bug |
| Webhook processing failures | Directly equals users who paid and did not get access |
| Feedback tickets by app version | The quality signal for whether a release regressed |

That last one is the single most valuable dashboard this service produces. Wire
it early.

---

## 17. Environments and Configuration

| Environment | Purpose |
|---|---|
| `dev` | Local. Supabase CLI stack in Docker |
| `staging` | Hosted. Sandbox billing, TestFlight and Play internal builds point here |
| `prod` | Live |

Configuration is environment variables, validated at boot with Zod. **The
process refuses to start on a missing or malformed variable** rather than failing
at the first request — a clear crash on deploy beats a mystery at 3am.

```
NODE_ENV=production
PORT=3000

DATABASE_URL=postgres://…              # pooled, RLS-subject role
DATABASE_URL_ADMIN=postgres://…        # service role, elevated operations only (§8.4.2)

SUPABASE_URL=https://<project>.supabase.co
SUPABASE_JWKS_URL=https://<project>.supabase.co/auth/v1/.well-known/jwks.json
SUPABASE_SERVICE_ROLE_KEY=…            # Storage signed URLs, jobs
SUPABASE_STORAGE_BUCKET=feedback-attachments

REVENUECAT_WEBHOOK_SECRET=…

FIREBASE_PROJECT_ID=…
FIREBASE_CLIENT_EMAIL=…
FIREBASE_PRIVATE_KEY=…

SENTRY_DSN=…
SHARE_BASE_URL=https://sooner.app
LOG_LEVEL=info
```

Use a pooled connection (Supabase's pooler, or PgBouncer in transaction mode).
Note that transaction-mode pooling disallows session-level state — which is
relevant to how you pass the caller's identity for RLS, so settle that mechanism
before writing the database module.

---

## 18. Testing Strategy

| Layer | Coverage |
|---|---|
| **Unit** | The conflict merge, join-code generation and validation, entitlement evaluation, push coalescing. **Target 100% on the merge** — it is a pure function with high bug cost |
| **Integration** | Every endpoint against a real Postgres via Testcontainers, with the actual migrations applied. Mocks of the database will not catch a constraint violation, and the constraints are where the domain rules live |
| **Contract** | The delta-pull and batch-upsert shapes, asserted against fixtures shared with the client repository |
| **Convergence** | The scenario that matters: two clients edit the same event offline, both sync, both converge to the same row. This is the test that justifies §7 existing |

Cases that must have explicit tests, because each is a real bug someone will
otherwise ship:

- A title edit on device A and a colour edit on device B both survive.
- A tombstone from device A beats a later edit from device B.
- A `recurrence` change is taken whole, never merged sub-field.
- **An all-day→timed conversion on device A merged against a `local_date` edit
  on device B yields a storable row** — one shape, not three populated columns
  (§7.3). Assert against a real Postgres so the check constraint participates;
  this case passes trivially against a mock.
- A member whose share was revoked receives the event id in
  `removed_event_ids`, exactly once, and not on subsequent pulls (§10.4).
- An all-day event submitted with `instant_utc` is a 422, not a 500.
- A `time_zone` of `"Not/AZone"` is rejected.
- A replayed request with the same `Idempotency-Key` returns the first response
  and does not write twice — including across a process restart, which is what
  distinguishes the §14.4.1 table from an in-memory cache.
- The same key with a different body is a 422 and executes nothing; the same key
  with the same body reordered is a normal replay, not a 422 (§14.4.2).
- A key whose original request 5xx'd is reusable, and the retry succeeds.
- One user cannot replay another user's response by presenting their key.
- Every code `generate_join_code`'s replacement mints satisfies the tightened
  `join_code` constraint, and the alphabet contains no `L` (§10.2.1). A property
  test over a few thousand codes also catches the modulo-bias mistake.
- A webhook arriving out of order does not overwrite newer entitlement state.
- A share member's write to an event they do not own is a 403.
- A delta pull spanning a page boundary with identical `updated_at` values
  returns every row exactly once (§6.3.1). Construct it from a single batch
  upsert of `limit + 1` events, which is what produces the collision naturally.
- A cursor the client did not receive from a response is a 400, not a full
  resync.
- An event submitted without an `id` is a 422 — the database default never
  fires (§5.2.1).
- An `emoji` of eight distinct emoji is rejected; one multi-code-point emoji
  (a flag, a ZWJ family) is accepted.
- `working_days_only: true` with `workweek: 0` is a 422.
- A `reminders` entry with an unknown `kind` is a 422, and the accepted set
  matches the client's `Reminder` union exactly.
- A `field_versions` value a year in the future is clamped and the row does not
  win future merges; a batch whose versions are a year in the past logs the
  skew signal (§7.4).
- A feedback ticket referencing another user's attachment path is a 403.

CI runs lint, typecheck, unit and integration on every pull request. Migrations
apply to a scratch database in a gated job requiring manual approval for prod.

---

## 19. Project Initialization

The checklist to stand this up. Each step is verifiable before moving on.

### 19.1 Scaffold

```bash
npm i -g @nestjs/cli
nest new sooner-api --strict --package-manager npm
cd sooner-api

# Fastify adapter
npm i @nestjs/platform-fastify
npm un @nestjs/platform-express

# Core
npm i @nestjs/config zod nestjs-zod
npm i kysely pg
npm i jose                    # JWKS verification
npm i firebase-admin
npm i nestjs-pino pino-http
npm i @sentry/nestjs
npm i @nestjs/throttler

# Dev
npm i -D kysely-codegen @types/pg
npm i -D testcontainers @testcontainers/postgresql
npm i -D eslint-plugin-import
```

### 19.2 Order of work

Build in this order. Each stage is independently demonstrable, and each one's
correctness is checkable before the next depends on it.

1. **Config and boot.** Zod-validated env, Fastify adapter, `/health`. Verify the
   process refuses to start with a variable missing.
2. **Database module.** Kysely against the local Supabase stack. Run
   `kysely-codegen` and commit the generated types. Implement the three
   connection tiers and the per-transaction identity mechanism of §8.4 *now* —
   every query in the service is written against that shape, so retrofitting it
   is painful. Prove it with the two-users-one-connection test of §19.4.
3. **Auth guard.** JWKS verification, `@Public()` and `@CurrentUser()`. Test with
   a real token from the local stack, including an anonymous one.
4. **Entitlement guard** and the `subscriptions` read.
5. **Sync module.** The delta pull first (read-only, easy to verify), then the
   batch upsert, then the merge. Write the merge tests before the merge.
6. **Sharing.**
7. **Feedback.**
8. **Billing webhook.**
9. **Push fan-out.**
10. **Verify the `pg_cron` jobs** of §13 ran on the local stack
    (`select * from cron.job_run_details order by start_time desc`). There is
    no scheduler to build here — this step is a check, not an implementation.

Do not reorder 5 before 2–4. The sync endpoints are the ones where an
authorization mistake is most expensive.

### 19.3 Local stack

```bash
# From the repository root, not the API directory
supabase start
supabase db reset          # applies every migration from scratch
supabase db lint           # catches search_path and RLS issues
```

**The existing migrations have never been executed against a live Postgres.**
They have had a static review only. Expect to fix things on the first
`db reset`, and treat that as the first task of step 2 rather than a surprise.

### 19.4 Definition of done for initialization

- [ ] `npm run start:dev` boots against the local Supabase stack
- [ ] `/health/ready` reports the database reachable
- [ ] A request with no token is 401; with a valid token, 200
- [ ] A free-tier user calling a sync endpoint is 403
- [ ] Two sequential requests from different users on the same pooled
      connection each see only their own rows (§8.4.1 leaks nothing)
- [ ] All five `pg_cron` jobs appear in `cron.job_run_details` with a
      succeeded status after a day on the local stack, and the API ships no
      scheduler of its own (§13.1)
- [ ] The `notify-share-members` Database Webhook is disabled before §12 ships
      (§12.3.1)
- [ ] `kysely-codegen` output is committed and typechecks
- [ ] `supabase db reset` applies cleanly and `db lint` is quiet
- [ ] Integration tests run against Testcontainers in CI
- [ ] A convergence test passes: two offline edits, both survive

---

## 20. Client-Side Work This Requires

This decision moves the write path, so the Flutter client changes too. Naming it
here so it is planned rather than discovered.

| Client area | Change |
|---|---|
| `EventRemoteService` | Currently issues Postgres queries against the `events` table. **Must be rewritten** to call `/v1/sync/events` |
| `SyncEngine` | Delta-pull and push become HTTP calls. The outbox and backoff logic is unaffected. **The cursor changes**: it is now an opaque composite string from the response, not a timestamp the client tracks (§6.3.1), so `SyncCursorStore` stores what it was given rather than a `DateTime` |
| Idempotency | Every mutating call must send an `Idempotency-Key` (§14.4), stable across retries of the same outbox operation — the operation's own id is the natural choice. The client sends no such header today, so without this the retry protocol has nothing to key on |
| Outbox | Must handle `outcome: "merged"` by writing the returned row back to local storage, and `rejected_deleted` by dropping the pending operation instead of retrying it forever (§6.4) |
| Conflict merge | The server now merges authoritatively. The client's implementation becomes the local-only reconciliation path and defence-in-depth. **Keep it; keep it in step with §7.** The time-shape fix of §7.3 is already applied there — `conflict_merge.dart` splits `mergeableEventFields` from `atomicEventFieldGroups`, and the server's implementation should mirror that structure so the two stay comparable |
| Delta-pull handling | Must act on `removed_event_ids` (§6.3) by deleting those events locally and rewriting the widget payload. A client that ignores the field leaves revoked shared events on a home screen indefinitely |
| Share and feedback services | Currently invoke Edge Functions. Repoint at these endpoints. Shapes are close but not identical |
| Realtime subscription | **No change.** It reads Postgres replication directly and works regardless of who writes |
| Auth | **No change.** The client keeps using Supabase Auth; it just sends the token here too |
| Storage upload | Now goes through a signed URL minted by this service (§11.4) rather than a direct client upload |

The client's local database, offline behaviour, countdown arithmetic,
notification scheduling and widget payload are all untouched. That is the
intended blast radius: this changes how the client talks to the network, not
what it is.

---

## 21. Open Questions

| # | Question | Why it matters | Blocking |
|---|---|---|---|
| 1 | Does the Supabase project issue asymmetric (ES256) or legacy symmetric (HS256) JWTs? | Determines the auth guard's verification path. Asymmetric is preferred — this service then holds no signing secret | Step 3 of §19.2 |
| 2 | Supabase pooler or a per-request connection? | The mechanism is settled in §8.4.1 — transaction-local `set_config` plus `set local role`, which works under either. What remains is a capacity choice, not a correctness one | No |
| 3 | Should the `recurrence` blob's camelCase keys be normalised to snake_case? | It is the one wire-format inconsistency in the API (§5.4). Changing it is a client-coordinated migration of stored data, so it is cheap now and expensive later. **Recommendation: leave it.** The client's `Recurrence` already opts out of snake_case deliberately, the blob passes through this service opaquely, and a stored-data migration to fix a cosmetic inconsistency is a poor trade | Decide before v1 ships |
| 4 | ~~Are millisecond `updated_at` collisions frequent enough to need a composite cursor?~~ | **Closed.** They are the normal case, not an edge case: a batch upsert stamps every row in the transaction with the same `now()`. The composite keyset cursor of §6.3.1 is specified, not optional | Closed in v1.1 |
| 5 | Does the admin console read Postgres directly or through this API? | If through this API, it needs a staff-scoped authorization path that does not exist in this document. Note `is_staff()` and the staff RLS policies already exist for the direct-read option | Before admin console work |
| 6 | Where does this deploy? | No longer constrains §13, since `pg_cron` owns scheduling and needs no long-running process (§13.1). Still shapes connection pooling (#2) and whether a queue is available if §9.2 or §12.3 ever needs one | No |
| 7 | Is a second instance planned? | No longer blocked on a job lock (`pg_cron` runs each job once regardless of instance count, §13.1). What it does require: a shared store for the join-code rate limiter, which is the sole defence against enumeration (§10.2.2, §14.5) | Before scaling out |
| 8 | How is a member's *removal* from a share recorded, given deleting the `share_members` row destroys the evidence needed to notify them? | Without an answer the removed member keeps the event on a widget forever. §10.4 sketches two options: soft-delete `share_members`, or emit the removal at action time | Before `POST /v1/shares/:id/revoke` |
| 9 | Do tags and tag assignments ever need to sync? | §6.6 leaves them local-only, so a premium user's tags do not follow them between devices. Closing it needs a merge rule for the `(owner_id, name)` uniqueness collision, which is its own design | Before promising tag sync as a premium feature |

---

## 22. Glossary

| Term | Meaning |
|---|---|
| **Floating date** | A date with no timezone. "25 December" is the same day everywhere |
| **Absolute instant** | A specific point in universal time, rendered differently per zone |
| **Entitlement** | A granted capability (`premium`), decoupled from which product granted it |
| **Outbox** | The client's local queue of mutations pending upload |
| **Tombstone** | A soft-deleted row retained so the deletion can propagate to offline devices |
| **Delta pull** | Fetching only rows changed since a cursor, rather than a full table |
| **Cursor** | An opaque, server-issued position in the delta stream, stored per device. Composite over `(updated_at, id)`; never constructed by the client (§6.3.1) |
| **Field versions** | Per-field timestamps enabling field-granular conflict merge |
| **Silent push** | A content-free notification that wakes the client to pull data; never user-visible |
