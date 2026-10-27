# Technical & Integration Design: resolved decisions

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 21. Resolved Technical Decisions

| # | Question | Decision | Specified in |
|---|---|---|---|
| 1 | Push-triggered sync | **Add push.** FCM for both platforms, silent content-free wake signal, foreground pull remains the correctness guarantee | §6.6 |
| 2 | Holiday calendars | **Build our own, later phase.** Weekday-only counting in v1; versioned dataset synced to clients when built | §7.4 |
| 3 | Calendar auto-import | **Ship it, with automatic ongoing import.** `device_calendar` on iOS, native platform channel on Android | §22 |
| 4 | Analytics ceiling | **Supabase-native for now**, with four concrete migration triggers agreed in advance | §15.2 |
| 5 | Wear OS scope | **Tile only in v1.** Complications in a later phase | §9.6 |
| 6 | Shared events on widgets | **Yes, included and flagged.** Absolute targets mean no refresh is needed for correctness; push accelerates edit propagation | §9.7, §12.4 |

| 7 | Backend topology | **Thin hybrid** (2026-10-27): the client reads and writes Postgres directly under RLS; a small API service owns the billing webhook, share create/join, push fan-out and account deletion. Replaces the v1.1 decision that a NestJS API owned every write | `backend-design.md` §2, `docs/DECISIONS.md` #1 |
| 8 | Where the conflict merge runs | **Client-side, only** (2026-10-27), guarded by a conditional update on `updated_at` so two devices cannot interleave. Replaces the v1.1 server-side merge | §6.4, `backend-design.md` §6.4, §7.1 |

### Newly open

- **Holiday dataset scope** — which countries in the first cut, and who owns annual curation? (Blocking only for the later phase that builds it.)
- **Tag sync** — tags and tag assignments are local-only, so a premium user's tags do not follow them between devices. Closing it needs a merge rule for the `(owner_id, name)` uniqueness collision two offline devices can create (`backend-design.md` §6.6, open question 9).

*Resolved since v1.1, in `backend-design.md`: the delta-pull cursor is an opaque
composite rather than a bare `updated_at` (§6.3); the join-code alphabet is 31
symbols, not 32 (§12.3); the free-tier tag cap is a client rule, since free users
never write to `tags` (§4.2).*

*Resolved since v1.1: calendar import conflict policy — **orphan, do not delete** (§22.5), confirmed.*
