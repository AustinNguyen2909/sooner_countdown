# [MB_009] Sign-in, account and data rights

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 0 blocked · 4 not_started
**Requirements:** FR-SYN-02, FR-SYN-04, FR-SYN-05, FR-SYN-09, FR-SYN-10, FR-SET-08 (`docs/requirements.md`)
**Design:** `technical-design.md` §11.1, §16 · `app/lib/app/bootstrap.dart`
**Depends on:** [BE_009-account-data](../BE_009-account-data/README.md)

## Scope

Anonymous session on first launch; Apple / Google / magic-link upgrade that keeps the user id; JSON export; account deletion.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_009-01 | First launch gets an anonymous session | manual: fresh install, then `select is_anonymous from auth.users` → true | `not_started` | Code exists: `bootstrap.dart:62` |
| MB_009-02 | Apple, Google and magic-link sign-in link to the existing uid | manual: link on device; uid unchanged | `not_started` | — |
| MB_009-03 | Export all local data as JSON | `cd app && flutter test test/features/settings/export_test.dart` | `not_started` | — |
| MB_009-04 | Delete account wipes server and local data | Integration test against local stack | `not_started` | Depends on BE_009-01 |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [technical-design.md](technical-design.md) — Client and integration design
- Requirements: in the shared epic at [MB_005-sync/requirements.md](../MB_005-sync/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
