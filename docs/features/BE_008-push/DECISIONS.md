# BE_008-push: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | Trigger fan-out from a Database Webhook into the service | Client writes no longer pass through the API. Sharing is one-way, so the actor is always `owner_id` | In-request fan-out (`backend-design.md` §12.3.1), Edge Function | 2026-10-27 |
| 2 | Payload carries no event content | `backend-design.md` §12.4 | Rich pushes | 2026-10-27 |
