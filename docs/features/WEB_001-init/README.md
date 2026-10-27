# [WEB_001] Web initialization

**Tags:** `web (Next.js)` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 5 not_started
**Requirements:** — (enables every web feature)
**Design:** `technical-design.md` §2.1, §12.2, §15
**Depends on:** [BE_001-init](../BE_001-init/README.md)

## Scope

Everything needed before web work starts: the Next.js workspace for the public share pages and the admin console, environment config against Supabase, local dev, hosting with the `sooner.app` domain, and CI.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| WEB_001-01 | Next.js workspace builds | `cd web && npm ci && npm run build` | `not_started` | No `web/` directory yet |
| WEB_001-02 | Env validated at build: Supabase URL and anon key; service-role key only in server env | `cd web && npm run build` fails with a variable missing | `not_started` | — |
| WEB_001-03 | Local dev serves against the local Supabase stack | `curl -fsS localhost:3001` | `not_started` | — |
| WEB_001-04 | Staging and prod hosting with the `sooner.app` domain | `curl -fsSI https://sooner.app` | `not_started` | — |
| WEB_001-05 | CI builds and lints the web workspace | CI run on a PR touching `web/` | `not_started` | — |

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
