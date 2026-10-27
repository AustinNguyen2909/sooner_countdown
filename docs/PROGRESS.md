# Project progress

**Last updated:** 2026-10-27
**Commit:** d6b7556 (working tree has uncommitted changes)
**Verification:** `cd app && flutter test` → 103 passed · migrations applied to the hosted dev project `sooner-countdown-dev` (2026-10-27) · no backend service in the tree

## Active Features

All 29 features are listed in order in [`features/README.md`](features/README.md) → "Order across platforms". Start here:

1. [BE_001-init](features/BE_001-init/README.md): install the Supabase CLI, link the hosted dev project (no local stack: [DECISIONS](DECISIONS.md) #7), push the migrations, gitignore the root `.env`.
2. [MB_001-init](features/MB_001-init/README.md): point `config/dev.json` at the hosted dev project and build both platforms.
3. [BE_002-database](features/BE_002-database/README.md) → [BE_003-sync](features/BE_003-sync/README.md) → [MB_005-sync](features/MB_005-sync/README.md): RLS tests, hybrid triggers, and the timestamp-only cursor that can drop events.
4. [BE_004-feedback](features/BE_004-feedback/README.md) → [MB_006-feedback](features/MB_006-feedback/README.md), then sharing: both fail at runtime today.

## Known issues
- `.github/workflows/backend-ci.yml` targets a nonexistent `backend/` and triggers on migration changes ([BE_005-api-service](features/BE_005-api-service/README.md)).
- The schema changes the hybrid needs are specified but not written (`supabase/migrations/README.md` → "Pending for the thin hybrid").
- `should_send_share_push()` can send duplicate pushes under concurrency ([BE_008-push](features/BE_008-push/README.md)).

## Next steps
- BE_001-01..04 in testing: CLI installed, linked to `sooner-countdown-dev`, migrations pushed, `.env.example` added. Next BE_001-05: staging and prod projects ([BE_001-init](features/BE_001-init/PROGRESS.md))
