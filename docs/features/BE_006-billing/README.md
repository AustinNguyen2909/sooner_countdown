# [BE_006] RevenueCat webhook

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 6 not_started
**Requirements:** FR-MON-01, FR-MON-02, FR-MON-05, FR-MON-06, FR-MON-09 (`docs/requirements.md`)
**Design:** `backend-design.md` §9 · `technical-design.md` §13.1
**Depends on:** [BE_005-api-service](../BE_005-api-service/README.md), [BE_002-database](../BE_002-database/README.md)

## Scope

`POST /v1/webhooks/revenuecat` keeps `subscriptions` in step with the stores, which is what `has_premium()` and every premium RLS policy read.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_006-01 | RevenueCat has the three products and the `premium` entitlement | manual: RevenueCat dashboard | `not_started` | — |
| BE_006-02 | The webhook rejects a wrong secret with 401 before parsing | Service test | `not_started` | — |
| BE_006-03 | Duplicate and out-of-order events do not change newer state | Service test | `not_started` | — |
| BE_006-04 | A purchase event makes `has_premium(uid)` true | Service test against local stack | `not_started` | — |
| BE_006-05 | A sandbox purchase on staging unlocks sync | manual: TestFlight sandbox purchase, then a synced edit | `not_started` | — |
| BE_006-06 | Webhook processing failures raise an alert | manual: forced failure appears in Sentry | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)
- Requirements: in the shared epic at [MB_007-paywall/requirements.md](../MB_007-paywall/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
