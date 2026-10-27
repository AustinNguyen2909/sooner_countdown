# [BE_008] Push fan-out

**Tags:** `backend` · **Release:** 1.0 · **Status:** 0 passing · 0 active · 0 testing · 1 blocked · 5 not_started
**Requirements:** FR-SHR-09 (`docs/requirements.md`)
**Design:** `backend-design.md` §12 · `technical-design.md` §6.6
**Depends on:** [BE_005-api-service](../BE_005-api-service/README.md), [BE_002-database](../BE_002-database/README.md)

## Scope

Wake share members' devices when the owner changes a shared event. Content-free silent push; the foreground pull remains the correctness guarantee.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| BE_008-01 | A Firebase project and APNs key deliver a test push to a device | manual: Firebase console test message reaches iOS and Android | `blocked` | Blocked: no Firebase project |
| BE_008-02 | Only a premium user can register a device token | `supabase test db` | `not_started` | — |
| BE_008-03 | Concurrent `should_send_share_push()` calls return true once | `supabase test db` | `not_started` | Current function races |
| BE_008-04 | The webhook receiver verifies its secret and pushes to members, excluding the owner | Service test | `not_started` | — |
| BE_008-05 | Tokens FCM reports `UNREGISTERED` are deleted | Service test | `not_started` | — |
| BE_008-06 | Exactly one Database Webhook exists on `events`, pointing at the service | manual: Dashboard → Database → Webhooks | `not_started` | — |

## Documents

Moved here verbatim from the long docs; `§` numbers are the source doc's.

- [backend-design.md](backend-design.md) — Backend design (thin hybrid, v2.0)
- Requirements: in the shared epic at [MB_008-sharing/requirements.md](../MB_008-sharing/requirements.md)

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
