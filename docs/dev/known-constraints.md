# Known constraints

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
  `backend-design.md` §5.4 documents it as the one wire-format
  inconsistency in the schema, and §21 #3 closes it: leave it — the blob passes
  through the backend opaquely, so normalising it would mean migrating stored data for a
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
