# [MB_008] Shared countdowns

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 1 passing · 0 active · 0 testing · 1 blocked · 5 not_started
**Requirements:** FR-SHR-01 … FR-SHR-10 (`docs/requirements.md`)
**Design:** `technical-design.md` §12 · `app/lib/features/sharing/`
**Depends on:** [BE_007-sharing](../BE_007-sharing/README.md), [BE_008-push](../BE_008-push/README.md), [WEB_002-share-page](../WEB_002-share-page/README.md)

## Scope

Create, join, react to and revoke shares; receive owner changes via Realtime, push and the foreground pull.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_008-01 | Join codes use the 31-symbol alphabet and match the DB constraint | `cd app && flutter test test/features/sharing/join_code_test.dart` | `passing` | 6a92a1f + working tree, 2026-10-27: 10 tests passed |
| MB_008-02 | `/c/<code>` and `/join` open the join screen prefilled | `cd app && flutter test test/app/router_test.dart` | `not_started` | Code exists: `router.dart`, `join_share_view.dart` |
| MB_008-03 | Create and join call the API; 409 on join counts as success | Integration test against local stack | `blocked` | Blocked: BE_007-01..04 |
| MB_008-04 | A share link opens the app on iOS and Android | manual: tap link on device | `not_started` | Associated domains / intent filter not verified |
| MB_008-05 | Share image sized for Stories and WhatsApp (FR-SHR-08) | `cd app && flutter test test/features/sharing/share_image_test.dart` | `not_started` | — |
| MB_008-06 | Owners revoke; members see members and react | `cd app && flutter test test/features/sharing/share_repository_test.dart` | `not_started` | Code exists: `share_remote_service.dart`; no UI |
| MB_008-07 | Premium devices register their push token | Integration test against local stack | `not_started` | Depends on BE_008-02 |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [requirements.md](requirements.md) — Requirements: FR tables and acceptance criteria
- [technical-design.md](technical-design.md) — Client and integration design

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
