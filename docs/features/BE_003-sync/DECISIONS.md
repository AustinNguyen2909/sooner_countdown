# BE_003-sync: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | No sync endpoints; the client pulls and upserts via PostgREST | The Dart merge is already written and tested; one implementation instead of two | `GET/POST /v1/sync/events` (`backend-design.md` §6) | 2026-10-27 |
| 2 | **Optimistic `updated_at` check** guards concurrent writes | Keeps the merge in Dart only, which is the point of the hybrid | `sync_upsert_events(jsonb)` RPC: removes the retry loop but duplicates the merge in PL/pgSQL | 2026-10-27 |
| 3 | Tags do not sync in v1 | `backend-design.md` §6.6 / §21 #9: needs its own merge rule for `(owner_id, name)` | Copying the events protocol | 2026-10-27 |
