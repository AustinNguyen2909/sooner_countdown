# Sooner — Flutter app

Implements the client described in [`../docs/technical-design.md`](../docs/technical-design.md).
Read §3 (client architecture) and §7 (time and recurrence) before changing anything in `lib/core/time/`.

## Running

```bash
flutter pub get
dart run build_runner build          # freezed, json_serializable, drift
flutter gen-l10n                     # AppLocalizations from lib/l10n/*.arb
cp config/dev.example.json config/dev.json   # then fill in your Supabase values
flutter run --dart-define-from-file=config/dev.json
```

`Env.assertConfigured()` fails at startup rather than at the first network call,
so an unfilled `dev.json` gives you a clear error instead of a mystery later.

## Layout

Feature-first, not layer-first (§3.1). Each feature owns its data, domain and
presentation; `core/` holds only what genuinely crosses features.

```
lib/
├── app/            bootstrap, DI graph, theme, root widget
├── core/
│   ├── time/       clock, countdown arithmetic, recurrence, working days, ticker
│   ├── sync/       outbox drain and conflict merge          (§6)
│   ├── bridge/     widget payload contract and native channel wrappers (§9)
│   ├── notifications/  the 60-slot scheduling window        (§8.3)
│   ├── ads/        UMP → ATT → SDK init, in that order      (§13.2)
│   ├── data/       Drift schema and migrations
│   ├── env/        flavour configuration
│   └── result/     Result type used at layer boundaries
├── features/       events · sharing · paywall · feedback · settings
└── l10n/           ARB files, six launch locales            (§17)
```

## The rules that are not stylistic

These are the ones that produce user-visible, hard-to-reproduce bugs when broken.

- **Nothing calls `DateTime.now()`.** All time reads go through `Clock` (§3.3).
  Time-dependent tests inject `FakeClock`; a test that reads the real system
  clock passes in CI and fails in production somewhere across the date line.
- **All-day events are floating, timed events are absolute** (§4.3). Storing
  Christmas as `2026-12-25T00:00:00Z` puts it on the wrong day for half the
  world.
- **Countdowns are counted in calendar days, never elapsed 24-hour periods**
  (§7.2). The naive `target.difference(now).inDays` is wrong twice over.
- **The widget payload carries absolute targets, never a precomputed count**
  (§9.2). A cached `days_left` freezes on the home screen until the app next
  runs. `event_repository_test.dart` guards this.
- **Native modules contain no business logic** (§2.2). They read the payload and
  render it.
- **The network is never on the critical path** for reading or writing an event
  (§2.2). Sync and push accelerate convergence; they are never relied on for
  correctness.
- **No ad appears in, interrupts, or follows the create/edit/save flow**
  (§13.2). This is a release blocker, not a tuning parameter.

## Codegen

`freezed` + `json_serializable` for domain models and the widget payload,
`drift_dev` for the database. `build.yaml` sets project-wide `snake_case` JSON
so the payload and the Supabase columns match their specs literally; `Recurrence`
opts out because §7.3 specifies camelCase keys for the recurrence jsonb.

## What is implemented

- **Events** — full CRUD, list, detail, editor, recurrence, working days, tags
- **Sync** (§6) — outbox with exponential backoff, delta pull with a per-device
  cursor, field-level conflict merge, Realtime for shared events only
- **Notifications** (§8) — the 60-slot scheduling window with a sentinel that
  advances it, `zonedSchedule` throughout, honest reporting in Settings
- **Live Activity** (§10) — ActivityKit on iOS, chronometer notification on
  Android, T-8h window
- **Monetization** (§13) — RevenueCat entitlement, remote offerings, restore;
  ads behind UMP → ATT → SDK ordering with the placement policy of §13.2
- **Sharing** (§12) — create and join by code, revoke, reactions, universal-link
  route
- **Feedback** (§14) — PII-free diagnostics, the doctor flow, review prompt

## Not yet implemented

**The four native widget targets** (§9, §18.2) — the SwiftUI widget extension,
the Live Activity extension's SwiftUI views, the Android Glance provider, and the
Wear OS tile. The Dart side of all four is done: the payload contract, the
bridge, and the coordinator. What remains is Swift and Kotlin.

Two smaller seams, both requiring credentials we do not have yet:

- **FCM transport** (§6.6). The push-triggered pull is implemented as far as the
  wake handler; binding it to `firebase_messaging` needs a Firebase project and
  a `google-services.json`. Correctness does not depend on it — the foreground
  pull is the guarantee (§12.4).
- **Share and feedback endpoints** (§11.3). The client calls `create-share`,
  `join-share` and `submit-feedback` Edge Functions, which will never exist.
  Under the thin hybrid (`docs/backend-design.md` v2.0) share create and join
  move to the API service's `POST /v1/shares` and `/v1/shares/join`, and
  feedback becomes a direct insert into `feedback_tickets`. Both features fail
  at runtime until repointed (`docs/features/MB_008-sharing`, `MB_006-feedback`).
