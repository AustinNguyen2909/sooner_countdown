# Backend Design: testing

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 18. Testing Strategy

| Layer | Coverage |
|---|---|
| **RLS and schema** | Every policy, against a real Postgres with the migrations applied (pgTAP or SQL scripts in `supabase/migrations/tests/`). **The most important suite in the backend** — it is the authorization layer |
| **Triggers and constraints** | Every rule in §14.6, plus §6.5 and §7.4 |
| **Client merge** | `conflict_merge_test.dart`, 100% target on `core/sync` |
| **Convergence** | Two client instances against the local Supabase stack: edit the same event offline, sync both, both converge to the same row |
| **API service** | Each endpoint against the local stack. Unit tests for code generation, webhook verification and coalescing |

Cases that must have explicit tests, because each is a real bug someone will
otherwise ship:

- RLS is enabled on every table in `public`.
- User A cannot select, insert, update or delete user B's rows, in every table.
- An anonymous user and a free user cannot write `events` or `tags`.
- A share member can read the shared event and cannot update it.
- A member of a revoked share no longer sees the event, still sees the `shares`
  row, and the §10.4.1 query returns the event id.
- A title edit on device A and a colour edit on device B both survive.
- A tombstone from device A beats a later edit from device B, and a client
  cannot clear `deleted_at`.
- A `recurrence` change is taken whole, never merged sub-field.
- **An all-day→timed conversion on device A merged against a `local_date` edit
  on device B yields a storable row** — asserted against a real Postgres so the
  constraint participates.
- Two devices writing the same row concurrently: the optimistic check rejects
  one, it re-merges, and neither edit is lost.
- A delta pull spanning a page boundary with identical `updated_at` values
  returns every row exactly once. Construct it from one bulk upsert of
  `limit + 1` events.
- An all-day event with `instant_utc` set is a `23514`.
- A `time_zone` of `"Not/AZone"` is rejected.
- An event without an `id` is rejected; no row is minted.
- `working_days_only: true` with `workweek: 0` is rejected.
- A `reminders` entry with an unknown `kind` is rejected, and the accepted set
  matches the client's `Reminder` union exactly.
- A `field_versions` value a year in the future is clamped.
- A feedback ticket with another user's attachment path is rejected; unknown
  diagnostics keys are stripped; the sixth ticket in an hour is rejected.
- Every code the join-code generator mints satisfies the `join_code` constraint
  and the alphabet has no `L`; a property test over a few thousand codes also
  catches modulo bias.
- The eleventh join attempt in an hour is a 429, across two service instances.
- A retried share create returns the same share.
- A RevenueCat webhook arriving out of order does not overwrite newer state.
- Two concurrent share-changed webhooks send one push (§12.3).
- Deleting an account removes every row in every user-owned table.

CI runs the RLS suite and the service tests on every pull request. Migrations
apply to staging automatically and to prod behind a manual approval.
