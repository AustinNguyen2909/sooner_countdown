# Features

One folder per feature, named `<PLATFORM>_<NNN>-<name>`: `BE` backend (Postgres + the thin API
service), `MB` mobile (Flutter app), `WEB` Next.js surfaces. **The number is the order to do them
in** within a platform; `_001` is always that platform's initialization. A product feature that
spans platforms has one folder per platform, linked through **Depends on**. Row IDs are
`<PLATFORM>_<NNN>-<row>`, e.g. `MB_005-03`.

Each folder holds:

| File | Holds |
|---|---|
| `README.md` | Tags, requirement IDs, design references, scope, and the **Work breakdown** table: the feature list |
| `PROGRESS.md` | Commit, verification result, done / in progress / known issues / next steps |
| `DECISIONS.md` | Each non-obvious choice: what, why, what was rejected |
| `requirements.md`, `technical-design.md`, `backend-design.md` | The feature's sections of the long docs. `§` numbers are the source doc's; `docs/<source>.md` is the index from `§` to file |

## Work breakdown rows

Each row is one session-sized behavior: `ID | Behavior | Verification | State | Evidence / notes`.
States are `not_started`, `active`, `testing`, `blocked` (notes name the blocker) and `passing`.
A row reaches `testing` when its verification command ran green, with commit and result in
Evidence; the user moves it to `passing` after checking it. `/feature-implement` drives this.
code that exists without a passing check stays `not_started` and says so in notes. Status tallies
here and in each README are derived from the rows. Rules: `CLAUDE.local.md` §6.

## Order across platforms

Numbers order work within a platform. Across platforms, start in this sequence; later steps
depend on earlier ones:

1. [BE_001-init](BE_001-init/README.md), then [MB_001-init](MB_001-init/README.md) — nothing else can be verified until the hosted dev project has the schema and the app points at it. There is no local stack (`docs/DECISIONS.md` #7): rows that say "local stack" or `supabase test db` mean the linked dev project (`--linked`).
2. [BE_002-database](BE_002-database/README.md) → [BE_003-sync](BE_003-sync/README.md) → [MB_005-sync](MB_005-sync/README.md) — the schema has never run, and client sync can drop events today.
3. [BE_004-feedback](BE_004-feedback/README.md) → [MB_006-feedback](MB_006-feedback/README.md) — fails at runtime today, needs only database triggers.
4. [BE_005-api-service](BE_005-api-service/README.md) → [BE_006-billing](BE_006-billing/README.md) → [MB_007-paywall](MB_007-paywall/README.md) — paying users cannot sync until the webhook exists.
5. [BE_007-sharing](BE_007-sharing/README.md), [BE_008-push](BE_008-push/README.md), [WEB_001-init](WEB_001-init/README.md), [WEB_002-share-page](WEB_002-share-page/README.md) → [MB_008-sharing](MB_008-sharing/README.md) — fails at runtime today.
6. The remaining mobile features in number order; [BE_009-account-data](BE_009-account-data/README.md) before [MB_009-auth-account](MB_009-auth-account/README.md); [WEB_003-admin-console](WEB_003-admin-console/README.md) once feedback tickets flow.

`MB_002`–`MB_004` are mostly built and can run in parallel with steps 2–5.

**ClickUp mirror:** list `countdown_app` (Team Space, workspace `1100380000004374`) holds one
parent task per folder (`[<PLATFORM>_<NNN>]-<name>: <title>`) and one subtask per row
(`[<row id>] <behavior>`), tagged `backend` / `mobile` / `web`, plus `blocked`. These READMEs stay
the source of truth; when a row changes state, update its subtask (`passing` → `complete`).

## Templates

New feature: copy any folder, take the next number on its platform (or renumber if it must come
earlier), then reset its table, progress and decisions. Keep the headings: session clock-in reads
them (`CLAUDE.local.md` §5).

## Index

### Backend (`BE_`)

| # | Feature | Status | Release |
|---|---|---|---|
| BE_001 | [BE_001-init](BE_001-init/README.md) — Backend initialization | 0 passing · 0 active · 4 testing · 0 blocked · 6 not_started | 1.0 |
| BE_002 | [BE_002-database](BE_002-database/README.md) — Schema, RLS and database jobs | 0 passing · 0 active · 0 testing · 2 blocked · 6 not_started | 1.0 |
| BE_003 | [BE_003-sync](BE_003-sync/README.md) — Sync on Postgres | 0 passing · 0 active · 0 testing · 2 blocked · 5 not_started | 1.0 |
| BE_004 | [BE_004-feedback](BE_004-feedback/README.md) — Feedback ingest | 0 passing · 0 active · 0 testing · 2 blocked · 3 not_started | 1.0 |
| BE_005 | [BE_005-api-service](BE_005-api-service/README.md) — Thin API service | 1 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| BE_006 | [BE_006-billing](BE_006-billing/README.md) — RevenueCat webhook | 0 passing · 0 active · 0 testing · 0 blocked · 6 not_started | 1.0 |
| BE_007 | [BE_007-sharing](BE_007-sharing/README.md) — Share create and join | 0 passing · 0 active · 0 testing · 0 blocked · 7 not_started | 1.0 |
| BE_008 | [BE_008-push](BE_008-push/README.md) — Push fan-out | 0 passing · 0 active · 0 testing · 1 blocked · 5 not_started | 1.0 |
| BE_009 | [BE_009-account-data](BE_009-account-data/README.md) — Account deletion and data export | 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |

### Mobile (`MB_`)

| # | Feature | Status | Release |
|---|---|---|---|
| MB_001 | [MB_001-init](MB_001-init/README.md) — Mobile initialization | 2 passing · 0 active · 0 testing · 1 blocked · 6 not_started | 1.0 |
| MB_002 | [MB_002-countdown-time](MB_002-countdown-time/README.md) — Countdown and time semantics | 1 passing · 0 active · 0 testing · 0 blocked · 3 not_started | 1.0 |
| MB_003 | [MB_003-events](MB_003-events/README.md) — Event management | 1 passing · 0 active · 0 testing · 0 blocked · 7 not_started | 1.0 |
| MB_004 | [MB_004-notifications](MB_004-notifications/README.md) — Notifications and reminders | 1 passing · 0 active · 0 testing · 1 blocked · 3 not_started | 1.0 |
| MB_005 | [MB_005-sync](MB_005-sync/README.md) — Client sync | 2 passing · 0 active · 0 testing · 0 blocked · 7 not_started | 1.0 |
| MB_006 | [MB_006-feedback](MB_006-feedback/README.md) — Feedback, doctor and review prompt | 0 passing · 0 active · 0 testing · 0 blocked · 7 not_started | 1.0 |
| MB_007 | [MB_007-paywall](MB_007-paywall/README.md) — Paywall and entitlement | 0 passing · 0 active · 0 testing · 1 blocked · 3 not_started | 1.0 |
| MB_008 | [MB_008-sharing](MB_008-sharing/README.md) — Shared countdowns | 1 passing · 0 active · 0 testing · 1 blocked · 5 not_started | 1.0 |
| MB_009 | [MB_009-auth-account](MB_009-auth-account/README.md) — Sign-in, account and data rights | 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| MB_010 | [MB_010-widgets](MB_010-widgets/README.md) — Home screen widgets and Wear OS tile | 1 passing · 0 active · 0 testing · 0 blocked · 5 not_started | 1.0 |
| MB_011 | [MB_011-live-activity](MB_011-live-activity/README.md) — Live countdown | 1 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| MB_012 | [MB_012-organisation](MB_012-organisation/README.md) — Tags, filter, sort and search | 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| MB_013 | [MB_013-settings](MB_013-settings/README.md) — Settings | 0 passing · 0 active · 0 testing · 0 blocked · 5 not_started | 1.0 |
| MB_014 | [MB_014-localisation](MB_014-localisation/README.md) — Localisation and accessibility | 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| MB_015 | [MB_015-ads](MB_015-ads/README.md) — Advertising (free tier) | 1 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| MB_016 | [MB_016-onboarding](MB_016-onboarding/README.md) — Onboarding and templates | 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started | 1.0 |
| MB_017 | [MB_017-calendar-import](MB_017-calendar-import/README.md) — Calendar auto-import | 0 passing · 0 active · 0 testing · 0 blocked · 3 not_started | 1.1 |

### Web (`WEB_`)

| # | Feature | Status | Release |
|---|---|---|---|
| WEB_001 | [WEB_001-init](WEB_001-init/README.md) — Web initialization | 0 passing · 0 active · 0 testing · 0 blocked · 5 not_started | 1.0 |
| WEB_002 | [WEB_002-share-page](WEB_002-share-page/README.md) — Public share page and link hosting | 0 passing · 0 active · 0 testing · 0 blocked · 3 not_started | 1.0 |
| WEB_003 | [WEB_003-admin-console](WEB_003-admin-console/README.md) — Admin console | 0 passing · 0 active · 0 testing · 0 blocked · 5 not_started | 1.0 |
