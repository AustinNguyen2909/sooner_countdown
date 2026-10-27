# [MB_013] Settings

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 5 not_started
**Requirements:** FR-SET-01 … FR-SET-08 (`docs/requirements.md`)
**Design:** `technical-design.md` · `app/lib/features/settings/`
**Depends on:** [MB_001-init](../MB_001-init/README.md)

## Scope

Premium, restore, reminder coverage, sync status, doctor, feedback and join entry points, plus preferences.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_013-01 | Premium, restore, reminders, doctor, feedback, join and sync tiles | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | Code exists: `settings_view.dart`; no test |
| MB_013-02 | Theme: system / light / dark | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | — |
| MB_013-03 | Default workweek (premium) and default reminders | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | — |
| MB_013-04 | Consent can be re-presented (FR-SET-07) | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | — |
| MB_013-05 | Export and delete entry points | `cd app && flutter test test/features/settings/settings_view_test.dart` | `not_started` | Depends on MB_009-auth-account |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
