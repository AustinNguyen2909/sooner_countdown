# Rules that are not stylistic

Break one of these and you ship a bug that is invisible in testing and
user-visible on a home screen.

- **Nothing calls `DateTime.now()`.** All time reads go through `Clock` (§3.3).
  Tests inject `FakeClock` — see `test/core/time/clock_fixture.dart`. A test
  that reads the real clock passes in CI and fails across the date line.
- **All-day events are floating; timed events are absolute** (§4.3). The
  `events_time_shape` DB constraint refuses to represent the wrong shape.
  Exactly one of `local_date` / (`instant_utc` + `time_zone`) is populated.
- **`kind`, `local_date`, `instant_utc` and `time_zone` merge as one unit**, not
  four independent fields (`atomicEventFieldGroups` in `conflict_merge.dart`;
  `backend-design.md` §7.3). Merging them separately mixes an all-day date with
  a timed instant, which the DB constraint rejects — so the outbox retries a row
  that can never be stored, forever. Adding a column to
  `mergeableEventFields` that is coupled to another column reintroduces this.
- **Countdowns count calendar days, never elapsed 24-hour periods** (§7.2).
  `target.difference(now).inDays` is wrong twice over.
- **The widget payload carries absolute targets, never a precomputed count**
  (§9.2). A cached `days_left` freezes on the home screen until the app next
  runs. Guarded by `event_repository_test.dart`.
- **Native modules contain no business logic** (§2.2) — they read the payload
  and render it.
- **The network is never on the critical path** for reading or writing an event
  (§2.2). Realtime and silent push accelerate convergence; the foreground pull
  is the correctness guarantee (§12.4).
- **No ad in, interrupting, or following the create/edit/save flow** (§13.2).
  Release-blocking, not a tuning parameter. `surfaceForLocation()` in
  `app/router.dart` derives this from the route so a new editor route cannot
  forget to opt out.
- **Consent order is UMP → ATT → SDK init** (§13.2). Any other order is a
  policy violation.
- **Entitlement is enforced in Postgres RLS** (§11.2). Client checks
  (`EntitlementRepository.allows`) are UI affordances only.
- **`zonedSchedule` with explicit `TZDateTime`**, never `schedule` with a raw
  `DateTime` (§8.1) — it does not survive DST.
- **Never concatenate translated strings** (§17). ICU plurals and placeholders
  throughout.

## Testing

`core/time` and `core/sync` are pure functions with high bug cost; §19 targets
100% there. Current suite is 103 tests. When touching time or merge logic, add
to the edge-case tables in `recurrence_test.dart` and `conflict_merge_test.dart`
rather than only fixing the symptom.
