# BE_002-database: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | RLS is the enforcement point for client reads/writes | Thin-hybrid direction: the client talks to PostgREST directly | Every write through an API (`backend-design.md` §2.1) | 2026-10-27 |
| 2 | Migrations may be edited in place until first deploy | None has ever executed, so there is no state to migrate | Stacking fix-up migrations on unexecuted ones | 2026-10-27 |
| 3 | `pg_cron` owns all scheduled work | Carried over from `backend-design.md` §13.1; still valid | An in-process scheduler | 2026-10-27 |
| 4 | Remove `idempotency_keys` and its purge job | Every write is idempotent by construction (`backend-design.md` §14.4); nothing would use the table | Keeping it unused | 2026-10-27 |
| 5 | Drop the id defaults on `events` and `tags` | With direct client writes nothing stands in front of the default; a minted id creates an unreconcilable duplicate (`backend-design.md` §5.2.1) | Keeping the default for admin tooling | 2026-10-27 |
