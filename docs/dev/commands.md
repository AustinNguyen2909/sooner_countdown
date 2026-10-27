# Commands

The Flutter commands run from `app/`; the database commands run from the
repository root.

### Flutter client (`app/`)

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

### Database (repository root)

```bash
supabase start                     # local stack in Docker
supabase db reset                  # applies every migration from scratch
supabase db lint                   # catches search_path and RLS issues
supabase test db                   # RLS suite (pgTAP) — not written yet
```

The migrations have never been executed; expect the first `db reset` to fail
(`supabase/migrations/README.md`).

### API service

Not scaffolded; the language (TypeScript or Go) is open
(`docs/DECISIONS.md` #3). Whatever it is, its config must refuse to boot on a
missing variable, for the same reason `Env.assertConfigured()` does
(`backend-design.md` §17).

**When running a build, do not pipe through `tail`** — the pipeline's exit code
masks Gradle's, and a failure will look like a success.
