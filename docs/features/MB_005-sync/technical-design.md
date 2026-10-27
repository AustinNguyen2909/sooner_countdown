# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27 and updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. The backend side is `backend-design.md` §6, §7 and §12.

## 6. Sync Protocol

### 6.1 Design constraints

- Sync is a **premium feature**. Free users run purely local.
- The user may edit on two devices while both are offline. We need deterministic convergence, not correctness-by-luck.
- Full-table sync is unacceptable — a user with 500 events on mobile data should transfer only what changed.

### 6.2 Outbox pattern

Every local mutation appends to a `sync_outbox` table: `(id, entity_type, entity_id, op, payload, attempts, created_at)`.

The client talks to Postgres directly through PostgREST (`backend-design.md` §6). Retries are safe without an idempotency key because every write is idempotent by construction: upserts are keyed on the client-generated event id, and tombstones are set-once by a database trigger (`backend-design.md` §14.4). A client that retries indefinitely cannot tell "request lost" from "response lost", and with these writes it does not need to.

A background worker drains the outbox whenever connectivity is available and the user holds the `premium` entitlement. **Transient** failures (network, 5xx, 503) back off exponentially (2s → 4s → … → 5min cap, honouring `Retry-After`) and are retried indefinitely; they are never silently dropped. After 10 consecutive failures the sync status surfaces in Settings with a "Report a problem" affordance that prefills a feedback ticket (§14).

**Permanent** failures are parked, not retried: `23514` check violation, `23502` not-null violation, and an RLS refusal. Retrying a row the database has refused can never succeed, and an endless retry hides the bug that produced the row. A parked operation stays in the outbox, shows in sync status, and is attached to the next feedback report (`backend-design.md` §7.3, §14.3).

### 6.3 Pull

The pull is a PostgREST query on `events`, keyset-paginated on `(updated_at, id)`:

```
GET /rest/v1/events?or=(updated_at.gt.<t>,and(updated_at.eq.<t>,id.gt.<id>))&order=updated_at.asc,id.asc&limit=500
```

**The cursor is the `(updated_at, id)` pair of the last row received**, stored per device by `SyncCursorStore`. It is emphatically *not* "the highest `updated_at` observed", which was this document's original design and is unsafe: a bulk write stamps every row in the transaction from the same `now()`, so identical timestamps are the normal case, and a timestamp-only cursor drops rows that straddle a page boundary with no error anywhere (`backend-design.md` §6.3.1).

> **Known bug:** `EventRemoteService` still filters `updated_at > cursor` and
> `SyncCursorStore` holds a `DateTime`. Tracked in this folder's README.

RLS decides which rows come back — the caller's own events, plus events shared with them — so the query carries no owner filter.

Tombstones (`deleted_at IS NOT NULL`) are included in the delta so deletions propagate; they are purged server-side after 90 days, which is comfortably longer than any realistic offline window.

**Shared events that the user has lost access to need a second query.** A revoked share stops matching the member's read policy, so the event simply disappears from the delta — indistinguishable from "unchanged". Each sync cycle therefore also selects `shares` the user is a member of with `revoked_at` later than the last check, deletes those events locally and rewrites the widget payload. Skipping it leaves a dead countdown on a home screen forever (`backend-design.md` §10.4.1).

**Only events sync.** Tags and tag assignments are local-only in v1 even for premium users — `backend-design.md` §6.6 records why and what closing it needs.

### 6.4 Conflict resolution

> **The merge happens on the client, and only there** (`backend-design.md`
> §7.1). Before writing a row that exists remotely, the client merges its local
> edit with the latest remote copy, then writes with a conditional update on the
> `updated_at` it read. Zero rows updated means another device wrote in
> between: re-read, re-merge, retry (`backend-design.md` §6.4). The rules below
> are the specification; `conflict_merge_test.dart` is its executable form.

**Last-write-wins on `updated_at`, at field granularity for scalar fields.**

Whole-row LWW would let a title edit on phone silently discard a colour change on tablet. Field-level merge avoids the most common and most annoying class of loss. Each mutable field carries a `_updated_at` entry in a `field_versions` jsonb column; on merge, each field independently takes the value with the later timestamp.

**Ties go to the remote row.** The database stamps `updated_at` on every write, so an exact tie means both sides describe the same stored write and the remote copy is canonical.

Three cases are deliberately excluded from independent field-level merge:

- **Deletion always wins over edit.** A user who deleted an event on one device does not want it resurrected by a stale edit on another. When the remote row is a tombstone, the client drops its pending edit rather than retrying it; a database trigger also refuses to clear `deleted_at` once set.
- **The time shape merges as one unit, never four.** `kind`, `local_date`, `instant_utc` and `time_zone` are coupled by the `events_time_shape` constraint (§4.3). Merging them independently takes `kind` from one device and `local_date` from the other, producing a row Postgres refuses outright. The newest version among the four decides, and all four come from the winning side, nulls included. If the constraint ever fires after a merge, that is a merge bug, and parking it (§6.2) is what makes it visible.
- **`recurrence` merges whole.** Merging individual recurrence sub-fields can produce a rule that neither device ever specified.

In the client this is the split between `mergeableEventFields` and
`atomicEventFieldGroups` in `core/sync/conflict_merge.dart`. A field that is
coupled to another field belongs in a group; adding it to the independent set
reintroduces the bug above.

Clock skew is bounded by the database stamping `updated_at` with its own `now()` on every write; the client value is used only while the row is local-only. Client-supplied `field_versions` are therefore *relative markers, not trusted times*: a trigger clamps values more than 24 hours in the future. Versions far in the past are not clamped, since a stale offline edit and a slow clock are indistinguishable; instead the client compares its clock with the `updated_at` of rows it just wrote and reports the difference as `clock_skew_seconds` in diagnostics (`backend-design.md` §7.4).

### 6.5 Realtime

Supabase Realtime is used **only for shared events** (§12), where a second user's change should appear within seconds. Personal sync uses polling on foreground plus a push-triggered pull, which is dramatically cheaper than holding a websocket open for a workload that changes a few times a day.

### 6.6 Push-triggered sync

Realtime only reaches a foregrounded app. To propagate a shared-event change to a device whose app is backgrounded or terminated — which is the normal case — we need a push.

**Transport: FCM for both platforms.** Firebase delivers to APNs on iOS via an uploaded `.p8` auth key, so this is one integration rather than two. Direct APNs would save a dependency but doubles the server-side send path for no benefit.

#### Token registry

```sql
create table public.device_tokens (
  user_id     uuid not null references auth.users on delete cascade,
  token       text primary key,
  platform    text not null check (platform in ('ios','android')),
  app_version text not null,
  updated_at  timestamptz not null default now()
);
```

The client upserts its own token directly. RLS: owner-only, and premium-only on write. Tokens are registered **only for users with sync enabled** — free users have nothing to sync and are never sent a push. Stale tokens are pruned when FCM returns `UNREGISTERED`.

#### Send path

A Supabase Database Webhook on `events` updates with a non-null `share_id` calls the API service, which coalesces, selects member tokens excluding the owner's devices, and sends (`backend-design.md` §12.3). The webhook is asynchronous, so a failing push never blocks the owner's write. Sharing is one-way, so the owner is always the actor. Exactly one webhook may exist; a second would send every member two wake-ups per change.

```mermaid
sequenceDiagram
    participant O as Owner device
    participant PG as Postgres
    participant API as API service
    participant FCM as FCM / APNs
    participant M as Member device

    O->>PG: upsert shared event (PostgREST, RLS)
    PG-->>API: Database Webhook: share-changed
    API->>PG: should_send_share_push, select member tokens (exclude owner)
    API->>FCM: silent data message {type, share_id}
    FCM->>M: wake background handler
    M->>PG: delta pull (PostgREST, RLS)
    M->>M: write Drift, rewrite widget payload, reload timelines
```

#### Payload

```json
{ "type": "share_changed", "share_id": "018f...", "v": 1 }
```

**The push carries no content.** No title, no date, no member name. It is a wake signal; the device pulls the actual data over an authenticated channel. This keeps event content out of Google's and Apple's infrastructure and means the payload needs no privacy review.

#### Platform behaviour, and its limits

| | iOS | Android |
|---|---|---|
| Type | `content-available: 1`, `apns-push-type: background`, `apns-priority: 5` | Data-only message, normal priority |
| Handler | Background isolate | `@pragma('vm:entry-point')` background handler |
| Delivery | **Best-effort, throttled** — roughly 2–3/hour, suppressed in Low Power Mode and when the user force-quit the app | Delayed by Doze; OEM power managers may drop entirely (§9.5) |

**Silent push is not a guarantee on either platform, and the design must not assume it.** It is an optimisation that makes shared events feel live. Correctness still comes from the foreground pull on app resume, which runs unconditionally. Anyone who treats background push as reliable delivery will ship a bug that reproduces only on someone else's phone.

Sends are coalesced: at most one push per share per 60 seconds, so an owner editing a title character by character does not fan out fifty wake-ups. `share_push_ledger` and `should_send_share_push()` implement this; the function's read-then-write race must be fixed first (`backend-design.md` §12.3).
