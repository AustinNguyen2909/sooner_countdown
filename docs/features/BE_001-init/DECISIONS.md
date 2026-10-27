# BE_001-init: decisions

Project-wide decisions are in [`docs/DECISIONS.md`](../../DECISIONS.md).

| # | Decision | Why | Rejected | Date |
|---|---|---|---|---|
| 1 | Install the Supabase CLI with `brew install supabase/tap/supabase` | Official tap, matches Homebrew already on the machine, upgrades with `brew upgrade` | `npm i -g supabase` (unsupported globally), `npx supabase` (re-downloads, version drifts) | 2026-10-27 |
| 2 | Keep `supabase init` defaults: `project_id = "countdown_app"`, Postgres 17, ports 54321–54329 | No doc pins a version or ports; defaults match what Supabase hosted projects run and what `docs/dev/commands.md` assumes | Custom ports (no conflict: other local Postgres is on 5432) | 2026-10-27 |
| 3 | Drop the local stack; BE_001-02 becomes "CLI linked to the hosted dev project" and BE_001-03 uses `supabase db push`. Supersedes #2's ports (`config.toml` kept for `link`/`db push`) | User decision: the local stack is too heavy for this machine (project-wide: `docs/DECISIONS.md` #7) | Keeping the local stack for tests only; `db reset --linked` for row 03 (wipes the remote, and on a fresh project `db push` proves the same thing) | 2026-10-27 |
| 4 | The dev project is `sooner-countdown-dev` (`akugjrirodvnxzlpxcui`); staging and prod are separate projects | User decision when renaming the project | Dev doubling as staging | 2026-10-27 |
| 5 | Document `supabase db push --linked`, not bare `db push` | CLI 2.122.0 warns its next major makes `db push` target a local database by default, and there is none | Relying on the current default | 2026-10-27 |
| 6 | `.env.example` lists the 15 API variables of `backend-design.md` §17 plus `click_up_api` | The row asks for every variable in `.env`; the only one there today is the ClickUp token, so the §17 list is what the file must cover once the service exists | Only §17 (would omit a variable `.env` holds); only what `.env` holds today (one tooling key) | 2026-10-27 |
