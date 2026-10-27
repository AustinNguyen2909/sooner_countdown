# WEB_003-admin-console: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | Read Postgres directly with staff sign-in and the `is_staff()` policies | Consistent with the hybrid; the policies already exist (`backend-design.md` §21 #5) | Reading through the API service (needs a staff authorization path it does not have) | 2026-10-27 |
