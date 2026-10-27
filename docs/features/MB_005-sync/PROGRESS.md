# MB_005-sync: progress

**Last updated:** 2026-10-27
**Commit:** 6a92a1f (initial commit; working tree has uncommitted changes)
**Verification:** each row's command in README → MB_005-01, MB_005-02 passing (6a92a1f + working tree, 2026-10-27)

## Done
- Sync core with `conflict_merge_test.dart`, `sync_status_test.dart`

## In progress
- —

## Known issues
- The outbox retries every failure indefinitely, including rows the database refuses permanently
- Timestamp-only cursor loses rows when a batch shares one `updated_at` (`backend-design.md` §6.3.1)

## Next steps
- Fix the cursor and add a page-boundary test
