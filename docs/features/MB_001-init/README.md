# [MB_001] Mobile initialization

**Tags:** `mobile` · **Release:** 1.0 · **Status:** 2 passing · 0 active · 0 testing · 1 blocked · 6 not_started
**Requirements:** — (enables every mobile feature)
**Design:** `technical-design.md` §18 · `docs/dev/commands.md` · `app/config/README.md`
**Depends on:** [BE_001-init](../BE_001-init/README.md)

## Scope

Everything needed before app work starts: Flutter toolchain, dependencies and code generation, flavour config files pointing at a running Supabase, debug builds on both platforms, third-party keys, signing and CI. Ends when a new developer can run the app against the local backend.

## Work breakdown

| ID | Behavior | Verification | State | Evidence / notes |
|---|---|---|---|---|
| MB_001-01 | Flutter toolchain satisfies the pubspec SDK constraint | `flutter --version && flutter doctor` | `passing` | 6a92a1f + working tree, 2026-10-27: Flutter 3.47.2 stable |
| MB_001-02 | Dependencies resolve, analysis is clean and the suite passes | `cd app && flutter pub get && flutter analyze --fatal-infos && flutter test` | `passing` | 6a92a1f + working tree, 2026-10-27: analyze clean, 103 tests passed |
| MB_001-03 | Code generation and l10n are reproducible | `cd app && dart run build_runner build --delete-conflicting-outputs && flutter gen-l10n && git diff --exit-code` | `not_started` | — |
| MB_001-04 | `config/dev.json` points at the hosted dev Supabase project; the app starts without `Env.assertConfigured` failing | `cd app && flutter run --dart-define-from-file=config/dev.json` | `not_started` | dev/staging/prod.json exist but Supabase, RevenueCat and Sentry values are empty |
| MB_001-05 | Android debug build | `cd app && flutter build apk --debug --target-platform=android-arm64 --dart-define-from-file=config/dev.json` (no `tail`) | `not_started` | — |
| MB_001-06 | iOS debug build | `cd app && flutter build ios --debug --no-codesign --dart-define-from-file=config/dev.json` | `not_started` | — |
| MB_001-07 | Firebase config files (`google-services.json`, `GoogleService-Info.plist`), RevenueCat and AdMob ids per flavour | manual: each flavour builds with real keys | `blocked` | Blocked: no Firebase project |
| MB_001-08 | Release signing: Android keystore and iOS team/provisioning | `cd app && flutter build appbundle --release` and an archived iOS build | `not_started` | — |
| MB_001-09 | CI (`app-ci.yml`) is green on a pull request | CI run on a PR touching `app/` | `not_started` | Never observed |

State lives in [PROGRESS.md](PROGRESS.md); choices in [DECISIONS.md](DECISIONS.md).
