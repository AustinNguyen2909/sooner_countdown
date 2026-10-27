# Technical & Integration Design: local persistence

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 5. Local Persistence

**Drift** over SQLite, with schema migrations checked into version control and a migration test for every version step.

### 5.1 Query patterns

The list screen is the hot path. It must render 200+ events at 60fps.

- The countdown value is **never stored** — it is derived. Storing it guarantees staleness at midnight.
- The list query returns events ordered by a computed `next_occurrence_utc`, materialised into an indexed column and recomputed on write and at each local midnight rollover (§7.5).
- Tag filters use a covering index on `event_tags(tag_id, event_id)`.

### 5.2 Write path

Every mutation is a single transaction that:

1. Writes the event row, setting `updated_at = now()`
2. Recomputes `next_occurrence_utc`
3. Enqueues a sync operation in the outbox (§6.2)
4. Reschedules affected notifications (§8.3)
5. Rewrites the widget payload (§9.2)

Steps 4 and 5 are debounced by 300ms so a rapid sequence of edits produces one reschedule, not ten.
