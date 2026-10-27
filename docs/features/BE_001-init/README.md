# [BE_001] Backend initialization

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 4 testing · 0 blocked · 6 not_started
**Requirements:** — (enables every backend feature)
**Design:** `backend-design.md` §17, §19 · `docs/dev/commands.md` · `supabase/migrations/README.md`
**Depends on:** —

## Scope

Everything needed before backend work starts: tools installed, a hosted dev Supabase project linked with the schema applied (no local stack: `docs/DECISIONS.md` #7), hosted staging and prod projects, auth providers, secrets, and an API service skeleton that boots. Ends when a new developer can link the dev project and run the API service from the README.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_001-01 | Supabase CLI and Docker are installed | `supabase --version && docker info` | `testing` | working tree, 2026-10-27: `supabase --version && docker info` → exit 0 (CLI 2.122.0 via `brew install supabase/tap/supabase`; Docker 29.4.3) |
| BE_001-02 | CLI is linked to the hosted dev Supabase project | `supabase link --project-ref <dev-ref> && supabase migration list --linked` | `testing` | working tree, 2026-10-27: `supabase link --project-ref akugjrirodvnxzlpxcui && supabase migration list --linked` → exit 0 (project "Sooner: Countdown App", since renamed `sooner-countdown-dev`, Postgres 17.11; 10 local, 0 remote). Replaces "Local stack starts" (`docs/DECISIONS.md` #7) |
| BE_001-03 | Every migration applies to the fresh dev project | `supabase db push --linked && supabase migration list --linked` (every local version also remote) | `testing` | working tree, 2026-10-27: `supabase db push --yes && supabase migration list --linked` → exit 0; all 10 applied to `sooner-countdown-dev`, local = remote. `pg_cron` created by `…090800` itself |
| BE_001-04 | Root `.env` cannot be committed; `.env.example` lists every variable with no values | `git check-ignore -q .env && test -f .env.example` | `testing` | working tree, 2026-10-27: `git check-ignore -q .env && test -f .env.example` → exit 0. `.env` ignored by the root `.gitignore` (user-added); `.env.example` has the 15 §17 variables plus `click_up_api`, all empty, and is not itself ignored |
| BE_001-05 | Hosted staging and prod projects exist, are linked, and have `pg_cron` enabled | `supabase link --project-ref <staging> && supabase migration list` | `not_started` | Dev is its own project, `sooner-countdown-dev`; staging and prod are separate (free plan: 2 active projects per organisation) |
| BE_001-06 | Auth: anonymous sign-in on; Apple, Google and magic-link providers configured | manual: Supabase dashboard → Authentication → Providers | `not_started` | — |
| BE_001-07 | Secrets for API, RevenueCat, Firebase and Sentry live in the platform secret store, per environment | manual: secret store lists each variable of `backend-design.md` §17 | `not_started` | — |
| BE_001-08 | API language is decided | `! grep -q 'Open:\*\* API language' docs/DECISIONS.md` | `not_started` | — |
| BE_001-09 | Service boots with validated env and exits non-zero when a variable is missing | `curl -fsS localhost:3000/health`; start with `SENTRY_DSN` unset → exit ≠ 0 | `not_started` | — |
| BE_001-10 | Readiness reports the database reachable | `curl -fsS localhost:3000/health/ready` | `not_started` | — |

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
