# [BE_001] Backend initialization

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 1 blocked · 9 not_started
**Requirements:** — (enables every backend feature)
**Design:** `backend-design.md` §17, §19 · `docs/dev/commands.md` · `supabase/migrations/README.md`
**Depends on:** —

## Scope

Everything needed before backend work starts: tools installed, the local Supabase stack running with the schema applied, hosted staging and prod projects, auth providers, secrets, and an API service skeleton that boots. Ends when a new developer can run the backend locally from the README.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_001-01 | Supabase CLI and Docker are installed | `supabase --version && docker info` | `not_started` | Supabase CLI missing on this machine (2026-10-27); Docker present |
| BE_001-02 | Local stack starts | `supabase start && supabase status` | `not_started` | — |
| BE_001-03 | Every migration applies to a fresh database | `supabase db reset` | `blocked` | Blocked: Supabase CLI not installed; migrations never run |
| BE_001-04 | Root `.env` cannot be committed; `.env.example` lists every variable with no values | `git check-ignore -q .env && test -f .env.example` | `not_started` | Root `.env` exists and is NOT gitignored (2026-10-27) |
| BE_001-05 | Hosted staging and prod projects exist, are linked, and have `pg_cron` enabled | `supabase link --project-ref <staging> && supabase migration list` | `not_started` | — |
| BE_001-06 | Auth: anonymous sign-in on; Apple, Google and magic-link providers configured | manual: Supabase dashboard → Authentication → Providers | `not_started` | — |
| BE_001-07 | Secrets for API, RevenueCat, Firebase and Sentry live in the platform secret store, per environment | manual: secret store lists each variable of `backend-design.md` §17 | `not_started` | — |
| BE_001-08 | API language is decided | `! grep -q 'Open:\*\* API language' docs/DECISIONS.md` | `not_started` | — |
| BE_001-09 | Service boots with validated env and exits non-zero when a variable is missing | `curl -fsS localhost:3000/health`; start with `SENTRY_DSN` unset → exit ≠ 0 | `not_started` | — |
| BE_001-10 | Readiness reports the database reachable | `curl -fsS localhost:3000/health/ready` | `not_started` | — |

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
