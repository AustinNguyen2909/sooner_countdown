# [WEB_003] Admin console

**Tags:** `web (Next.js)` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 5 not_started
**Requirements:** FR-ADM-01 … FR-ADM-10 (`docs/requirements.md`)
**Design:** `technical-design.md` §15 · `backend-design.md` §21 #5
**Depends on:** [BE_002-database](../BE_002-database/README.md), [BE_004-feedback](../BE_004-feedback/README.md)

## Scope

Staff-only console: feedback inbox, activation funnel, retention, revenue and quality views.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| WEB_003-01 | Only staff can sign in; no service-role key reaches the browser | E2E test + bundle grep for the service key | `not_started` | — |
| WEB_003-02 | Inbox filters tickets and shows diagnostics and screenshot inline | E2E test | `not_started` | — |
| WEB_003-03 | Ticket status workflow and email reply work | E2E test | `not_started` | — |
| WEB_003-04 | Funnel, retention, revenue and quality-by-version views render from the materialised views | E2E test against seeded data | `not_started` | — |
| WEB_003-05 | The client writes `analytics_events` | `supabase test db` + a client unit test | `not_started` | Nothing writes it today |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
