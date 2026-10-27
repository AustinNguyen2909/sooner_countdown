# [MB_014] Localisation and accessibility

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-LOC-01 … FR-LOC-09, NFR-09, NFR-10 (`docs/requirements.md`)
**Design:** `technical-design.md` §17
**Depends on:** [MB_001-init](../MB_001-init/README.md)

## Scope

Six locales with ICU plurals, locale formatting, screen-reader phrases, font scaling and contrast.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_014-01 | No hard-coded user-facing strings in views | `! grep -rnE "Text\('[A-Z]" app/lib/features` | `not_started` | Fails today: strings are hard-coded |
| MB_014-02 | ES, PT-BR, DE, FR, JA translations exist | `ls app/lib/l10n/app_{es,pt_BR,de,fr,ja}.arb` | `not_started` | Only `app_en.arb` |
| MB_014-03 | Countdowns read as phrases; no overflow at 1.4× length or max font scale | `cd app && flutter test test/golden` | `not_started` | — |
| MB_014-04 | Text meets WCAG AA contrast against every event colour | `cd app && flutter test test/app/theme_contrast_test.dart` | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
