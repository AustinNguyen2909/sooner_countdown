# BE_007-sharing: progress

**Last updated:** 2026-10-27
**Commit:** 6a92a1f (initial commit; working tree has uncommitted changes)
**Verification:** each row's command in README → none passing yet (2026-10-27)

## Done
- —

## In progress
- —

## Known issues
- `shares.event_id` is not unique, so a non-idempotent create endpoint would duplicate shares on retry
- Client calls `create-share`/`join-share` Edge Functions that will never exist

## Next steps
- Implement both endpoints, then repoint the client (`MB_008-sharing`)
