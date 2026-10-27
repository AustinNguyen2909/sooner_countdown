# Sooner — countdown app

Cross-platform countdown/event tracker. Offline-first Flutter client; Supabase
for Postgres (reached directly by the client under RLS), auth, storage and
realtime; a thin API service for billing, share create/join, push and account
deletion (not yet started); Next.js admin console (not yet started).

**Read `docs/technical-design.md` before changing anything in `app/`.** It is
the authority on client architecture, and every section reference in the Dart
code (`§7.2`, `§9.2`, …) points into it. It is an index: each `§` maps to the
file that holds it, most of them in `docs/features/<slug>/`.
`docs/requirements.md` holds the `FR-*`/`NFR-*` requirement IDs;
`docs/business-analysis.md` holds product scope and monetization. Both are
indexes in the same way.

**For backend work, read `docs/backend-design.md` instead.** It is a
self-contained spec (v2.0, thin hybrid) for the schema, RLS, sync over
PostgREST and the API service. Where it and `technical-design.md` disagree
about the backend, the backend document wins. Section references in the two
documents are numbered independently — do not read a `§` in one as pointing
into the other.

**Per-feature work:** `docs/features/<slug>/` holds each feature's scope,
checklist, PROGRESS and DECISIONS, named `<PLATFORM>_<NNN>-<name>` (`BE`, `MB`, `WEB`)
and numbered in the order to do them; `_001` is each platform's initialization.
Read the folder before starting on that feature and update its PROGRESS when you
stop.

## Developer docs (`docs/dev/`)

Read the one that matches your task before you start it.

| File | Read when |
|---|---|
| [`project-status.md`](docs/dev/project-status.md) | Orienting: repo layout, backend direction, what is unimplemented |
| [`commands.md`](docs/dev/commands.md) | Building, running, testing, linting (Flutter and the hosted dev Supabase project) |
| [`architecture.md`](docs/dev/architecture.md) | Adding code: `lib/` layout, and which skill advice to ignore |
| [`known-constraints.md`](docs/dev/known-constraints.md) | Touching dependencies, Android build, JSON casing, join codes |
| [`rules.md`](docs/dev/rules.md) | Always. It is imported below |

**When running a build, do not pipe through `tail`** — the pipeline's exit code
masks Gradle's, and a failure will look like a success.

@docs/dev/rules.md
