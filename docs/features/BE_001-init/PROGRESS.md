# BE_001-init: progress

**Last updated:** 2026-10-27
**Commit:** d6b7556 (working tree has uncommitted changes)
**Verification (2026-10-27):** BE_001-01 `supabase --version && docker info` → exit 0 · BE_001-02 `supabase link --project-ref akugjrirodvnxzlpxcui && supabase migration list --linked` → exit 0 · BE_001-03 `supabase db push --yes && supabase migration list --linked` → exit 0, 10/10 remote · BE_001-04 `git check-ignore -q .env && test -f .env.example` → exit 0

## Done
- BE_001-01 (testing): Supabase CLI 2.122.0 installed via Homebrew tap; Docker 29.4.3 running
- Local stack dropped (`docs/DECISIONS.md` #7). Before removal, `supabase start` ran and applied all 10 migrations cleanly. Removed with `supabase stop --no-backup` (containers, volumes, network), every `public.ecr.aws/supabase/*` image (~8.6 GB), and `supabase/.branches`, `.temp`, `snippets`. Kept `supabase/config.toml` + `.gitignore`: `link` and `db push` read them
- BE_001-02 (testing): CLI linked to `akugjrirodvnxzlpxcui`, renamed by the user to `sooner-countdown-dev` (ap-northeast-1, Postgres 17.11). This is the dev project
- BE_001-03 (testing): all 10 migrations pushed to `sooner-countdown-dev` without a fix; `pg_cron` created by `…090800` itself. Docs now say `supabase db push --linked`
- BE_001-04 (testing): `.env.example` added; root `.env` ignored by the user's root `.gitignore`

## In progress
- —

## Known issues
- `supabase/.temp/linked-project.json` still caches the old project name; harmless, refreshed on the next `supabase link`

## Next steps
- BE_001-05: create the hosted staging and prod projects (separate from dev), link each, `supabase migration list`
- BE_001-06 (manual): Authentication → Providers on `sooner-countdown-dev`: anonymous on; Apple, Google, magic link
- BE_001-08: decide the API language (`docs/DECISIONS.md` #3); BE_001-09/-10 need it
