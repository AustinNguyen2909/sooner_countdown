# [MB_016] Onboarding and templates

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-ONB-01 … FR-ONB-06 (`docs/requirements.md`)
**Design:** `business-analysis.md` §5.1
**Depends on:** [MB_003-events](../MB_003-events/README.md), [MB_014-localisation](../MB_014-localisation/README.md)

## Scope

Skippable first-run flow ending with a created countdown; localised template packs; widget prompt after the second event.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_016-01 | First run ends with a created countdown; skippable at every step | `cd app && flutter test test/features/onboarding/onboarding_flow_test.dart` | `not_started` | — |
| MB_016-02 | Template packs per locale | `cd app && flutter test test/features/onboarding/templates_test.dart` | `not_started` | — |
| MB_016-03 | Widget prompt after the second event | `cd app && flutter test test/features/onboarding/widget_prompt_test.dart` | `not_started` | — |
| MB_016-04 | No paywall during onboarding | `cd app && flutter test test/features/onboarding/onboarding_flow_test.dart` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
