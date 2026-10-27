# BE_002-database: progress

**Last updated:** 2026-10-27
**Commit:** 6a92a1f (initial commit; working tree has uncommitted changes)
**Verification:** each row's command in README → none passing yet (2026-10-27)

## Done
- All migrations authored and statically reviewed

## In progress
- —

## Known issues
- RLS is now the authorization boundary, so an untested policy is an unverified security control
- Never executed against a live Postgres — expect failures on the first `db reset`
- `emoji` single-grapheme rule cannot be expressed in SQL; it stays a client rule

## Next steps
- Run `supabase db push` against the dev project and fix migrations in place until they first reach a hosted project
- Write the RLS test suite before any client points at a hosted project
