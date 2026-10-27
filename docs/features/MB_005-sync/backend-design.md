# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 20. Client-Side Work This Requires

The hybrid keeps the client's existing transport, so this is a list of fixes
rather than a rewrite.

| Client area | Change |
|---|---|
| `EventRemoteService` | **Composite cursor:** filter `(updated_at, id) > cursor`, order by both (§6.3.1). Writes use the optimistic check of §6.4 |
| `SyncCursorStore` | Store the `(updated_at, id)` pair instead of a `DateTime` |
| `SyncEngine` | Add the revocation query as step 3 of every cycle (§6.2, §10.4.1); delete those events locally and rewrite the widget payload |
| Outbox | Treat `23514`, `23502` and RLS refusals as permanent: park, surface in sync status and diagnostics (§7.3, §14.3). Retry `23505` by re-merging |
| Conflict merge | **Unchanged**, and now the only implementation. Keep `conflict_merge_test.dart` as the specification's executable form |
| `ShareRemoteService` | `createShare`/`joinShare` call `POST /v1/shares` and `/v1/shares/join` instead of the never-deployed Edge Functions. Revoke, members and reactions already use direct queries |
| `FeedbackRemoteService` | Insert into `feedback_tickets` directly with a client-generated id, instead of invoking `submit-feedback`. Screenshot upload is already direct |
| Device tokens | Upsert into `device_tokens` when sync is enabled (§12.2) |
| Diagnostics | Add `clock_skew_seconds` (§7.4) |
| Account | Call `POST /v1/account/delete`, then wipe local data |
| Realtime, Auth, local database, countdown arithmetic, notifications, widgets | **No change** |
