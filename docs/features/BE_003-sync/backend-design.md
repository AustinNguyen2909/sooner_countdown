# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 6. Sync

Sync runs between the client and Postgres through PostgREST. There is no sync
endpoint in the API service.

### 6.1 Design constraints

- Sync is a **paid feature**. Free users run purely local; the premium check is
  `has_premium()` in the `events` insert and update policies.
- A user may edit the same event on two devices while **both are offline**. We
  need deterministic convergence, not correctness by luck.
- Full-table transfer is unacceptable. A user with 500 events on mobile data
  must transfer only what changed.
- The client retries indefinitely and cannot tell whether a failed request
  landed, so every write is idempotent.

### 6.2 The client's model, restated

Each client keeps a local queue of pending mutations (the outbox) and a
**per-device cursor** — the `(updated_at, id)` pair of the last row it pulled. A
sync cycle is:

1. Drain the outbox → upserts and tombstones (§6.4, §6.5)
2. Pull everything after the cursor → `select` on `events` (§6.3)
3. Pull revocations → `select` on `shares` (§10.4.1)
4. Store the cursor

The client runs this on app foreground, after a push wake, and from a background
refresh task. **The foreground pass is the correctness guarantee**; the other two
are accelerations (§12.5).

### 6.3 Delta pull

```http
GET /rest/v1/events
    ?or=(updated_at.gt.2026-08-31T09:12:44.000Z,and(updated_at.eq.2026-08-31T09:12:44.000Z,id.gt.018f5b3c-…))
    &order=updated_at.asc,id.asc
    &limit=500
Authorization: Bearer <supabase jwt>
apikey: <anon key>
```

The client builds this with `supabase_flutter`'s query builder. RLS limits the
result to rows the caller owns (`events_owner_select`) or can see as a share
member (`events_shared_select`), so the query carries no `owner_id` filter of
its own.

Rules:

- Ordered by `(updated_at, id)` ascending — see §6.3.1. The client resumes from
  the last row it received.
- **Tombstones are included.** A row with `deleted_at` set is how a deletion
  reaches a device that was offline when it happened. Omitting them would leave
  deleted events resurrected forever on a second device.
- A page shorter than `limit` means the pull is complete.
- Rows the caller sees as a *share member* are read-only on the client; RLS has
  no member write path (§10.4).
- **Lost access is not visible in this query.** When a share is revoked,
  `events_shared_select` stops matching, so the event simply stops appearing —
  indistinguishable from "unchanged". Step 3 of §6.2 exists for that (§10.4.1).

The cursor is no longer opaque: v1.1 had the server issue it, and with no server
in the path the client owns it. It must still be the composite pair, never a
bare timestamp.

#### 6.3.1 The page boundary is where rows get lost silently

A cursor that is only a timestamp loses rows. Filter `updated_at > :cursor_t`
and two rows sharing a millisecond can straddle a page boundary: the first page
ends on one of them, the next page starts after that timestamp, and the second
row is never sent to that device again. Nothing errors. The device is simply
missing an event permanently, and only a full resync would recover it.

Millisecond collisions are the normal case: `set_updated_at()` stamps rows from
`now()`, which is *transaction*-scoped in Postgres, so a bulk upsert in one
request gives every row the same `updated_at`.

Keyset-paginate on the composite, which is what the `or=` filter of §6.3
expresses:

```sql
select * from public.events
 where (updated_at, id) > (:cursor_t, :cursor_id)
 order by updated_at, id
 limit :limit
```

`events_owner_updated_idx` is `(owner_id, updated_at, id)` so this stays an
index scan; the same applies to `tags_owner_updated_idx` and
`event_tags_owner_updated_idx` if §6.6 is ever implemented.

> **Known bug:** the client's `EventRemoteService` filters `updated_at > cursor`
> only. Tracked in `features/MB_005-sync`.

### 6.4 Writes

The client upserts rows by id:

```http
POST /rest/v1/events?on_conflict=id
Prefer: resolution=merge-duplicates
```

Because ids are client-generated, an upsert retried after a lost response
rewrites the same row with the same content: idempotent without an idempotency
key.

**The merge runs on the client** (§7.1): before writing a row that already
exists remotely, the client merges its local edit with the latest remote copy
field by field. That leaves a race: two devices read the same remote row, each
merges, and the second write silently discards the first device's merge.

**Guard it with an optimistic check** (recommended; `features/BE_003-sync` records
the decision):

1. The client reads the remote row and remembers its `updated_at`.
2. It writes with `update … where id = :id and updated_at = :seen` (PostgREST:
   `PATCH /rest/v1/events?id=eq.…&updated_at=eq.…`, `Prefer: return=representation`).
3. Zero rows returned means someone else wrote in between: re-read, re-merge,
   retry. A new row (no remote copy) is an `insert`, and a unique violation on
   `id` sends it down the same path.

The alternative is a `sync_upsert_events(jsonb)` function that locks the row
and merges in PL/pgSQL. It removes the retry loop but duplicates the merge in a
second language, which is exactly what v1.1 paid for and the hybrid exists to
avoid.

Constraints, all enforced by the database:

- `owner_id` must equal `auth.uid()` (`events_owner_insert`/`_update` with
  check). A row naming another owner is refused by RLS.
- A free user's write is refused by `has_premium()` in the same policies.
- `id` is required (§5.2.1).
- Each row succeeds or fails on its own when the client writes one row per
  request; the outbox drains row by row so one unstorable row never blocks the
  rest.

### 6.5 Tombstones

Soft delete only. There is no delete policy on `events`, and no hard-delete path
outside the scheduled purge (§13).

The client sets `deleted_at` through an ordinary update. A trigger then:

- **stamps `deleted_at` with `now()`** when it goes from null to non-null —
  the 90-day purge counts from it, and a client clock cannot be trusted with
  retention;
- **refuses to clear it** once set (deletion wins, §7.3) by keeping the old
  value;
- records the client's submitted value in `field_versions.deleted_at`, so the
  deletion still has an ordering marker for the merge.

Deleting an already-deleted event is therefore a no-op that succeeds.

### 6.6 What sync deliberately does not cover in v1

Only `events` sync. Three tables that look like they should be in scope are not:

| Table | Status | Consequence |
|---|---|---|
| `tags`, `event_tags` | **Not synced.** The client is events-only (`SyncEngine` filters on a single `event` entity type) and its merge keeps `tag_ids` from the local row | A premium user's tags and tag assignments **do not propagate between their devices**. Tags are effectively local-only |
| `analytics_events` | **Nothing writes it.** The `analytics_insert_own` policy permits direct inserts, which is the intended path when a client starts emitting events | The admin console funnel (FR-ADM-05) is empty until it does |
| `calendar_import_rules` | Out of scope, v1.1 feature | — |

Closing the tags gap follows the same shape as §6.3–6.5. Two things make it more
than a copy: `event_tags` has a composite primary key `(event_id, tag_id)`, and
`tags` is unique on `(owner_id, name)`, so two devices creating "Work" offline
collide. That needs its own merge rule — most likely keeping the lower-id row and
rewriting the loser's `event_tags` — and its own design (§21 #9).

---

## 7. Conflict Resolution

### 7.1 Where the merge happens, and why

**The client performs the merge**, in `app/lib/core/sync/conflict_merge.dart`,
and the database stamps the timestamps it is not allowed to choose. v1.1 moved
the merge into the API so that one implementation ran inside a transaction; the
hybrid moves it back, because the Dart implementation already exists, is
covered by the project's most extensive test table, and keeping a second copy in
another language in step was the larger risk. The optimistic check of §6.4
supplies what the transaction did: no two devices interleave a merge.

The rules below are the specification. `conflict_merge_test.dart` is its
executable form.

### 7.2 The algorithm

**Last-write-wins at field granularity, using the per-field versions in
`field_versions`.**

Whole-row LWW would let a title edit on a phone silently discard a colour change
on a tablet. Field-level merge avoids the most common and most annoying class of
loss. Each mutable field carries an entry in `field_versions`; on merge, each
field independently takes the value with the later version.

**Not every field is independent.** Two groups merge as units, because merging
their members separately can synthesise a value neither device ever held
(`mergeableEventFields` and `atomicEventFieldGroups` in the client):

| Merged independently | Merged as one unit |
|---|---|
| `title`, `emoji`, `colour`, `notes`, `display_format`, `working_days_only`, `workweek`, `reminders`, `is_pinned` | `time_shape` = `kind`, `local_date`, `instant_utc`, `time_zone` · `recurrence` |

For an independent field, compare the two `field_versions[field]` values,
falling back to the row's `updated_at` when a field has no recorded version.

For an atomic group, take the **newest version among the group's members** on
each side, compare those two, and copy every member of the group from the
winning side — including the members that are null there. Never mix.

**Ties go to the remote row.** The database stamps `updated_at` on every write,
so an exact tie means both sides describe the same stored write.

### 7.3 Three deliberate exclusions

**Deletion always wins over an edit.** If either side has a tombstone, the
result is deleted — regardless of timestamps. The client drops its pending edit
instead of retrying it, and the trigger of §6.5 refuses to clear a tombstone
even if a client tries.

**The time shape merges as one field, never four.** `kind`, `local_date`,
`instant_utc` and `time_zone` are coupled by `events_time_shape` (§5.1), so
merging them independently produces rows Postgres refuses to store.

The failure is concrete. Device A converts an event from all-day to timed at T2,
bumping `kind`, `instant_utc` and `time_zone`. Device B, still believing the
event is all-day, edits `local_date` at T3. Field-wise merge takes `kind=timed`
and `instant_utc` from A and `local_date` from B, so all three are non-null, the
constraint rejects the row, and the outbox retries the same unstorable row
forever.

So the outbox must treat **`23514 check_violation`, `23502 not_null_violation`
and `42501` (RLS refused) as permanent**: park the operation, surface it in sync
status, and attach it to the next feedback report — never retry it. A row that
trips the time-shape constraint after a merge is a merge bug, and that is how it
becomes visible.

**`recurrence` merges whole, not sub-field.** Merging individual recurrence
sub-fields can produce a rule that neither device specified — a `yearly`
frequency with a `byWeekday` from a `weekly` rule is not a rule anyone chose.

Identity and ownership are never merged: `id`, `created_at` and `owner_id` are
assigned once, and `share_id` is set by the share flow (§10).

### 7.4 Clock skew

**`updated_at` is stamped by the database** for every row that reaches it. The
client's own value is used only while a row is local-only and unsynced. A device
with a wildly wrong clock can still misorder its own edits; it cannot poison
another device's `updated_at`.

`field_versions` values, however, are written by the client and compared by
other clients, so both directions of skew need handling.

**Future-dated versions are clamped, by trigger.** On insert and update, any
`field_versions` value more than 24 hours ahead of `now()` is replaced with
`now()`. Clamp rather than reject: the client cannot fix its clock in response
to an error, so rejecting turns a wrong clock into a permanent sync failure.
Accepting the value as sent is the one thing that must not happen — a version a
year in the future wins every merge for that field forever.

**Past-dated versions are not clamped**, because a stale-but-legitimate offline
edit looks identical to a skewed one. A device whose clock is a year slow loses
every comparison and its edits vanish silently. With no service in the write
path, detection moves to the client: compare the device clock with the
`updated_at` of its own just-written rows, and record the difference as
`clock_skew_seconds` in the feedback diagnostics (§11.3) and in Sentry when it
exceeds 24 hours.
