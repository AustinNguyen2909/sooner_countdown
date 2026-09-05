# Sooner — countdown app

Cross-platform countdown/event tracker. Offline-first Flutter client, Supabase
backend, Next.js admin console (not yet started).

**Read `docs/technical-design.md` before changing anything in `app/`.** It is
the authority on client architecture, and every section reference in the Dart
code (`§7.2`, `§9.2`, …) points into it. `docs/requirements.md` holds the
`FR-*`/`NFR-*` requirement IDs; `docs/business-analysis.md` holds product scope
and monetization.

**For backend work, read `docs/backend-design.md` instead.** It is a
self-contained spec for a NestJS API server and **supersedes**
`technical-design.md` §11.2 (RLS as the enforcement point), §11.3 (Deno Edge
Functions) and §6.3–6.4 (the sync protocol as direct Postgres access). Where the
two disagree about the backend, the backend document wins. Section references in
the two documents are numbered independently — do not read a `§` in one as
pointing into the other. `technical-design.md` now carries this supersession
note at its own head and annotates the three affected sections in place, so
reading either document alone is safe.

## Repository layout

| Path | Contents | Status |
|---|---|---|
| `app/` | Flutter client (Dart) | Everything except the native widget targets |
| `supabase/migrations/` | Postgres schema + RLS + `pg_cron` jobs | Written, **never executed** — see its README |
| `docs/` | Design, requirements, business analysis, backend design | Authoritative |
| `ideas/` | Reference screenshots of the app being cloned | Input only |
| `.github/workflows/app-ci.yml` | Flutter CI | — |

Not yet started: the NestJS API server (`docs/backend-design.md` specifies it),
the Next.js admin console, the Next.js public share pages.

**Backend direction has changed.** The client currently writes directly to
Supabase Postgres. Per `docs/backend-design.md`, a NestJS service takes over
every write and the sync delta-pull; Supabase keeps Auth, Storage and Realtime.
That document's §20 lists the resulting client changes — chiefly rewriting
`EventRemoteService` and repointing the share and feedback services. Until that
work happens, the client's Supabase write path is what ships.

## Commands

Everything below runs from `app/`.

```bash
flutter pub get
dart run build_runner build        # freezed + json_serializable + drift — REQUIRED after model edits
flutter gen-l10n                   # AppLocalizations from lib/l10n/*.arb
cp config/dev.example.json config/dev.json   # then fill in Supabase values

flutter analyze --fatal-infos      # CI gate — must be clean
flutter test                       # CI gate
dart format lib test               # CI gate (--set-exit-if-changed)

flutter run   --dart-define-from-file=config/dev.json
flutter build apk --debug --target-platform=android-arm64 --dart-define-from-file=config/dev.json
```

`Env.assertConfigured()` throws at startup if `dev.json` is unfilled. That is
deliberate — a clear error beats a mystery at the first network call.

**When running a build, do not pipe through `tail`** — the pipeline's exit code
masks Gradle's, and a failure will look like a success.

## Architecture

**Feature-first, not layer-first**, with Riverpod for DI and state
(`docs/technical-design.md` §3.1–3.2). Each feature owns its `data/`,
`domain/` and `presentation/`; `core/` holds only what genuinely crosses
features.

```
lib/
├── app/          bootstrap · providers (the DI graph) · router · session · theme
├── core/
│   ├── time/     clock · countdown · recurrence · working days · ticker · rollover
│   ├── sync/     outbox · conflict merge · cursor · engine
│   ├── notifications/  window · planner · scheduler · service
│   ├── bridge/   widget payload · widget bridge · live activity
│   ├── ads/      consent (UMP→ATT→SDK) · placement policy
│   ├── data/     Drift schema
│   └── env/  result/
├── features/     events · sharing · paywall · feedback · settings
└── l10n/         ARB files, six locales
```

Note for agents: the `flutter-apply-architecture-best-practices` skill
prescribes MVVM with `ChangeNotifier` and a layer-first `lib/data|domain|ui`
split. **This project deliberately does not follow that** — the docs mandate
Riverpod and feature-first, and the docs win. The shared principles (strict
layer separation, repositories over services, constructor injection, no logic
in views) still apply.

## Rules that are not stylistic

Break one of these and you ship a bug that is invisible in testing and
user-visible on a home screen.

- **Nothing calls `DateTime.now()`.** All time reads go through `Clock` (§3.3).
  Tests inject `FakeClock` — see `test/core/time/clock_fixture.dart`. A test
  that reads the real clock passes in CI and fails across the date line.
- **All-day events are floating; timed events are absolute** (§4.3). The
  `events_time_shape` DB constraint refuses to represent the wrong shape.
  Exactly one of `local_date` / (`instant_utc` + `time_zone`) is populated.
- **`kind`, `local_date`, `instant_utc` and `time_zone` merge as one unit**, not
  four independent fields (`atomicEventFieldGroups` in `conflict_merge.dart`;
  `backend-design.md` §7.3). Merging them separately mixes an all-day date with
  a timed instant, which the DB constraint rejects — so the outbox retries a row
  that can never be stored, forever. Adding a column to
  `mergeableEventFields` that is coupled to another column reintroduces this.
- **Countdowns count calendar days, never elapsed 24-hour periods** (§7.2).
  `target.difference(now).inDays` is wrong twice over.
- **The widget payload carries absolute targets, never a precomputed count**
  (§9.2). A cached `days_left` freezes on the home screen until the app next
  runs. Guarded by `event_repository_test.dart`.
- **Native modules contain no business logic** (§2.2) — they read the payload
  and render it.
- **The network is never on the critical path** for reading or writing an event
  (§2.2). Realtime and silent push accelerate convergence; the foreground pull
  is the correctness guarantee (§12.4).
- **No ad in, interrupting, or following the create/edit/save flow** (§13.2).
  Release-blocking, not a tuning parameter. `surfaceForLocation()` in
  `app/router.dart` derives this from the route so a new editor route cannot
  forget to opt out.
- **Consent order is UMP → ATT → SDK init** (§13.2). Any other order is a
  policy violation.
- **Entitlement is enforced in Postgres RLS** (§11.2). Client checks
  (`EntitlementRepository.allows`) are UI affordances only.
- **`zonedSchedule` with explicit `TZDateTime`**, never `schedule` with a raw
  `DateTime` (§8.1) — it does not survive DST.
- **Never concatenate translated strings** (§17). ICU plurals and placeholders
  throughout.

## Testing

`core/time` and `core/sync` are pure functions with high bug cost; §19 targets
100% there. Current suite is 103 tests. When touching time or merge logic, add
to the edge-case tables in `recurrence_test.dart` and `conflict_merge_test.dart`
rather than only fixing the symptom.

## Known constraints

- **`permission_handler` pinned to `^12`.** v13 pulls
  `permission_handler_android` 14, which needs `compileSdk 37`; the installed
  platform registers as `android-37.0`, which AGP cannot resolve. Unwind the pin
  once a properly-named `android-37` exists.
- **Core library desugaring is required** (`android/app/build.gradle.kts`) by
  `flutter_local_notifications`. Do not remove it as unused.
- **Riverpod codegen is not used.** `riverpod_generator`/`riverpod_lint` will
  not resolve against `flutter_riverpod` 3.4.3 + `uuid` 4.x. Providers are
  hand-written.
- **JSON is snake_case project-wide** (`build.yaml`), matching the widget
  payload (§9.2) and the Postgres columns. `Recurrence` opts out because §7.3
  specifies camelCase for the recurrence jsonb. This is deliberate and settled:
  `backend-design.md` §5.4 documents it as the API's one wire-format
  inconsistency, and §21 #3 recommends leaving it — the blob passes through the
  backend opaquely, so normalising it would mean migrating stored data for a
  cosmetic gain.
- **Join codes use a 31-symbol alphabet** (~887M combinations) — no `0`/`O`, no
  `1`/`I`/`L`. Settled and applied across all three sources: the
  `shares.join_code` constraint is `^[A-HJKMNP-Z2-9]{6}$`, `JoinCode.alphabet`
  matches it literally (guarded by `join_code_test.dart`), and codes are minted
  by the API with a CSPRNG — `generate_join_code()` was removed because it used
  `random()`. See `backend-design.md` §10.2.1. `technical-design.md` §12.3's
  "~1 billion" and its 32-symbol alphabet are stale.
- **`widgetsInstalled` in diagnostics reports 0** — only native code knows, and
  the native targets do not exist yet. This means the §20 "widget installed but
  stale" OEM early-warning signal is not live.

## Unimplemented

The four native widget targets (§9, §18.2): iOS SwiftUI widget extension, Live
Activity extension views, Android Glance provider, Wear OS tile. The Dart side
of all four is done — payload contract, bridge, coordinator. What remains is
Swift and Kotlin.

FCM transport (§6.6) needs credentials rather than code — a Firebase project.

**Sharing and feedback are wired to endpoints that will never exist.**
`ShareRemoteService` and `FeedbackRemoteService` invoke the `create-share`,
`join-share` and `submit-feedback` Edge Functions. Those are not undeployed —
they are cancelled: `backend-design.md` §11.3 replaces all three with API
endpoints (`POST /v1/shares`, `/v1/shares/join`, `/v1/feedback`), and
`technical-design.md` §11.3 carries the migration map. So both features need a
client change, not a deployment. Until then they compile and fail at runtime.
