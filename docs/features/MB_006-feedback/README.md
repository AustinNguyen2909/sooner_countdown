# [MB_006] Feedback, doctor and review prompt

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 7 not_started
**Requirements:** FR-FBK-01 … FR-FBK-14 (`docs/requirements.md`)
**Design:** `technical-design.md` §14 · `app/lib/features/feedback/`
**Depends on:** [BE_004-feedback](../BE_004-feedback/README.md)

## Scope

Categorised reports with PII-free diagnostics shown before sending, a doctor flow first, and a satisfaction-gated review prompt.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_006-01 | Form with categories shows the exact diagnostics payload before sending | `cd app && flutter test test/features/feedback/feedback_form_test.dart` | `not_started` | Code exists: `feedback_form_view.dart`; no test |
| MB_006-02 | Doctor checks permissions, battery optimisation and payload freshness, and fires a test notification | `cd app && flutter test test/features/feedback/doctor_service_test.dart` | `not_started` | Code exists: `doctor_service.dart`; no test |
| MB_006-03 | Review prompt: once per 120 days, after ≥3 sessions and ≥1 event | `cd app && flutter test test/features/feedback/review_prompt_service_test.dart` | `not_started` | Code exists: `review_prompt_service.dart`; no test |
| MB_006-04 | Submit inserts directly with a client-generated id; a retry is a no-op | Integration test against local stack | `not_started` | Calls a nonexistent Edge Function today; depends on BE_004-03..05 |
| MB_006-05 | Doctor deep-links to MIUI, One UI, EMUI and ColorOS settings | `cd app && flutter test test/features/feedback/doctor_service_test.dart` | `not_started` | Not found in code |
| MB_006-06 | Shake-to-report; attach and annotate a screenshot | manual: device | `not_started` | — |
| MB_006-07 | Diagnostics include `clock_skew_seconds` | `cd app && flutter test test/features/feedback/diagnostics_collector_test.dart` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
