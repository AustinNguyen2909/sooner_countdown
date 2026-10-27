# [MB_007] Paywall and entitlement

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 1 blocked · 3 not_started
**Requirements:** FR-MON-01 … FR-MON-09, FR-SET-06 (`docs/requirements.md`)
**Design:** `technical-design.md` §13.1 · `app/lib/features/paywall/`
**Depends on:** [BE_006-billing](../BE_006-billing/README.md)

## Scope

RevenueCat purchase and restore; paywall rendered from the remote offering; entitlement cached for offline use.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_007-01 | Purchase, restore and offering-driven paywall work in sandbox | manual: sandbox purchase and restore | `blocked` | Blocked: BE_006-01 (products not configured) |
| MB_007-02 | RevenueCat app user id equals the Supabase uid | manual: webhook `app_user_id` matches `auth.users.id` | `not_started` | Code exists: `entitlement_service.dart` |
| MB_007-03 | Annual is selected by default (FR-MON-03) | `cd app && flutter test test/features/paywall/paywall_view_test.dart` | `not_started` | Not verified |
| MB_007-04 | Losing entitlement makes premium features read-only, never deletes data | `cd app && flutter test test/features/paywall/entitlement_repository_test.dart` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design
- AC-MON-09, AC-MON-11, AC-MON-13 and AC-MON-16 are in [MB_015-ads/requirements.md](../MB_015-ads/requirements.md) (one acceptance-criteria block covers both)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
