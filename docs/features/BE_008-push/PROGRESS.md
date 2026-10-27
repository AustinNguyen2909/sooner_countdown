# BE_008-push: progress

**Last updated:** 2026-10-27
**Commit:** 6a92a1f (initial commit; working tree has uncommitted changes)
**Verification:** each row's command in README → none passing yet (2026-10-27)

## Done
- `device_tokens`, `share_push_ledger`, `should_send_share_push()` authored

## In progress
- —

## Known issues
- `should_send_share_push()` reads `last_sent_at` then upserts, so two concurrent webhooks can both send

## Next steps
- Create the Firebase project
- Build the webhook receiver
