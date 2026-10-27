# Architecture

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
└── l10n/         ARB files (EN only so far; six locales planned)
```

Note for agents on the backend: most of it is SQL. The client reads and writes
Postgres through PostgREST under RLS, so domain rules live in
`supabase/migrations/` as policies, constraints and triggers, and the API
service stays small (`backend-design.md` §2.1, §4). If the service is written
in NestJS, the `nestjs-expert` skill's `class-validator` DTOs and
TypeORM/Prisma do not apply — the design uses Zod for request bodies and typed
SQL generated *from* the schema (Kysely, or `sqlc` in Go), because an ORM cannot
represent the hand-authored policies, `security definer` functions and check
constraints (`backend-design.md` §3.1, §14.6). The skill's other guidance —
constructor injection, typed HTTP exceptions, module boundaries, a unit test per
service — does apply.

Note for agents: the `flutter-apply-architecture-best-practices` skill
prescribes MVVM with `ChangeNotifier` and a layer-first `lib/data|domain|ui`
split. **This project deliberately does not follow that** — the docs mandate
Riverpod and feature-first, and the docs win. The shared principles (strict
layer separation, repositories over services, constructor injection, no logic
in views) still apply.
