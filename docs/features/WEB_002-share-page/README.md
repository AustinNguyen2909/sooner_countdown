# [WEB_002] Public share page and link hosting

**Tags:** `web (Next.js)` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 3 not_started
**Requirements:** FR-SHR-03, FR-SHR-04 (`docs/requirements.md`)
**Design:** `technical-design.md` §12.1–12.2 · `backend-design.md` §10.1
**Depends on:** [BE_007-sharing](../BE_007-sharing/README.md)

## Scope

`https://sooner.app/c/<code>` renders the countdown server-side with an install prompt, and the domain serves the files that make the same URL open the app.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| WEB_002-01 | A public function returns only display fields for a live code | `supabase test db` | `not_started` | — |
| WEB_002-02 | `/c/<code>` renders the countdown and an install prompt | `curl -fsS localhost:3001/c/ABC234 \| grep -q install` | `not_started` | — |
| WEB_002-03 | AASA and `assetlinks.json` are served correctly | `curl -fsSI https://sooner.app/.well-known/apple-app-site-association \| grep -qi application/json` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- Requirements: in the shared epic at [MB_008-sharing/requirements.md](../MB_008-sharing/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
