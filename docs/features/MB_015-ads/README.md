# [MB_015] Advertising (free tier)

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-MON-10 … FR-MON-16 (`docs/requirements.md`)
**Design:** `technical-design.md` §13.2 · `app/lib/core/ads/`
**Depends on:** [MB_007-paywall](../MB_007-paywall/README.md)

## Scope

Native list ads, one interstitial per session and user-initiated rewarded video, within the placement policy.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_015-01 | Placement policy: list spacing, first screenful, editor opt-out, interstitial cap | `cd app && flutter test test/core/ads` | `passing` | 6a92a1f + working tree, 2026-10-27: 12 tests passed |
| MB_015-02 | Consent runs UMP → ATT → SDK init; SDK never initialised for premium | `cd app && flutter test test/core/ads/consent_service_test.dart` | `not_started` | Code exists: `consent_service.dart`, `ads_service.dart`; no test |
| MB_015-03 | Native ads render in the list per policy | `cd app && flutter test test/features/events/event_list_test.dart` | `not_started` | — |
| MB_015-04 | One interstitial on return to the list, never in the first session of the day | manual: free account, two sessions | `not_started` | — |
| MB_015-05 | Rewarded video unlocks a premium style temporarily | manual: free account | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
