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

There is no local stack (`docs/DECISIONS.md` #7). Every command runs against
the hosted dev project the CLI is linked to. Always pass `--linked`: the CLI's
next major version makes `db push` target a local database by default.

```bash
supabase login                                 # once per machine
supabase link --project-ref akugjrirodvnxzlpxcui   # sooner-countdown-dev; once per clone
supabase db push --linked                      # applies migrations the project lacks
supabase migration list --linked               # local vs remote versions
supabase db lint --linked                      # catches search_path and RLS issues
supabase test db --linked                      # RLS suite (pgTAP) — not written yet
```

Migrations are not re-runnable from scratch on a hosted project. Fix a broken
migration with a new one, or reset the **dev** project from the dashboard —
never `db reset --linked` against staging or prod.

### API service

Not scaffolded; the language (TypeScript or Go) is open
(`docs/DECISIONS.md` #3). Whatever it is, its config must refuse to boot on a
missing variable, for the same reason `Env.assertConfigured()` does
(`backend-design.md` §17).

**When running a build, do not pipe through `tail`** — the pipeline's exit code
masks Gradle's, and a failure will look like a success.
