# BE_007-sharing: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | Create and join live in the service | CSPRNG code minting and the enumeration rate limit are clearer in app code | `security definer` RPCs (viable, kept as fallback) | 2026-10-27 |
| 2 | Revoke, members, reactions go direct | Existing policies already express them | API endpoints for each | 2026-10-27 |
| 3 | Sharing is one-way: owner edits, members view and react | `backend-design.md` §10.4 | Collaborative editing (FR-SHR-11, deferred) | 2026-10-27 |
| 4 | Member removal is a soft delete on `share_members` | Deleting the row destroys the evidence the revocation query needs (`backend-design.md` §10.4.1, §21 #8) | Emitting the removal only as a push, which is best-effort | 2026-10-27 |
| 5 | Share create returns the existing live share for the event | Makes a retried create safe without idempotency keys | A unique constraint on `shares.event_id` (would block re-sharing after a revoke) | 2026-10-27 |
