# Project decisions

Feature-scoped decisions live in each `features/<slug>/DECISIONS.md`.

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | **Thin-hybrid backend.** The client reads and writes Postgres directly under RLS. A small service owns only the billing webhook, share create/join, push fan-out and account deletion | The direct path already ships and its merge is tested. RLS and triggers already enforce ownership, entitlement and time shape. Removes the sync API, server merge, idempotency layer and per-transaction identity (`backend-design.md` §6, §7, §8.4, §14.4) | Full NestJS write path (`backend-design.md` v1.1) | 2026-10-27 |
| 2 | Feature folders are prefixed `be-` / `mb-` / `web-`, one folder per side of the stack | A product feature that spans both sides has separately trackable halves | One folder per feature with tags inside | 2026-10-27 |
| 3 | **Open:** API language (TypeScript/NestJS vs Go) | At ~10k users / 1k concurrent, throughput comes from DB connections, not the language. TS shares types with the admin console; Go is cheaper to host | — | 2026-10-27 |
| 4 | The conflict merge runs on the client only, guarded by an optimistic `updated_at` check | One tested implementation (`conflict_merge.dart`); the check stops two devices interleaving | Server-side merge in the API (v1.1); a PL/pgSQL upsert RPC | 2026-10-27 |
| 5 | `backend-design.md` keeps its section numbers across versions; removed topics stay as stubs | Code, migrations and docs cite `§` numbers; renumbering would silently break them | Renumbering v2.0 | 2026-10-27 |
| 6 | Feature folders are `<PLATFORM>_<NNN>-<name>` (`BE`/`MB`/`WEB`), numbered in the order to do them, with `_001` an initialization feature per platform; supersedes #2's `be-`/`mb-`/`web-` prefixes | The folder list itself shows what to do next; setup work gets explicit, verifiable rows | Unnumbered prefixes; one global sequence across platforms (cross-platform order lives in `features/README.md`) | 2026-10-27 |
