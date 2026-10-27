# BE_005-api-service: progress

**Last updated:** 2026-10-27
**Commit:** 6a92a1f (initial commit; working tree has uncommitted changes)
**Verification:** each row's command in README → BE_005-01 passing (6a92a1f + working tree, 2026-10-27)

## Done
- Stale NestJS references removed from `CLAUDE.md`, `docs/dev/`, `technical-design` and the migrations README (2026-10-27)
- `backend-design.md` rewritten for the thin hybrid (v2.0, 2026-10-27)

## In progress
- —

## Known issues
- `.github/workflows/backend-ci.yml` targets a nonexistent `backend/` and also triggers on `supabase/migrations/**`, so a migration change runs a job that cannot pass

## Next steps
- Decide the language
- Scaffold health + auth guard and deploy to staging
