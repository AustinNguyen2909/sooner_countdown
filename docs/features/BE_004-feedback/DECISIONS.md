# BE_004-feedback: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | No `/v1/feedback` endpoint; direct insert | Policies already scope inserts and uploads to the caller | API endpoint with signed upload URLs | 2026-10-27 |
| 2 | Client generates the ticket id | Feedback is the one write that is not naturally idempotent; a client id makes a retry a no-op | Server-assigned id (retries would duplicate tickets) | 2026-10-27 |
