# Backend Design: technology

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 3. Technology Decisions

| Concern | Choice | Rationale |
|---|---|---|
| Client data path | **PostgREST** (via `supabase_flutter`) | Already shipping in the client. RLS gives per-row authorization without application code in between |
| Schema and migrations | Hand-written SQL, applied by the Supabase CLI | RLS policies, `security definer` functions, check constraints and triggers are the domain rules; an ORM's generator cannot express them |
| Validation | **Check constraints and triggers**, plus the client | The database is the only code every write passes through (§14.6) |
| Scheduling | `pg_cron` in Postgres | The maintenance jobs are SQL; no process needs to stay up (§13.1) |
| API language | **Open:** TypeScript (NestJS + Fastify) or Go | See below and [`DECISIONS.md`](../DECISIONS.md) #3 |
| API database access | Typed SQL against the existing schema: Kysely (TS) or `sqlc` + `pgx` (Go) | §3.1 |
| JWT verification | `jose` (TS) or `lestrrat-go/jwx` (Go), against Supabase JWKS | §8.2 |
| Push | Firebase Admin SDK | FCM delivers to APNs on iOS via an uploaded auth key: one integration, not two |
| Errors | Sentry, on both client and service | |
| Tests | pgTAP or plain SQL scripts for RLS; service integration tests against the local Supabase stack | §18 |

**The language choice.** At the planned scale (~10 000 users, ~1 000 concurrent)
the service handles a few requests per second: webhooks, share joins and push
fan-out. Throughput is bounded by Postgres connections, not by the language.
TypeScript shares types and validation schemas with the Next.js admin console
and has the most mature Supabase and Firebase SDKs; Go uses a fraction of the
memory, ships as a single binary and starts fast on serverless targets. Pick by
team fluency. Code examples below are TypeScript and are illustrative.

### 3.1 Why typed SQL and not an ORM

The schema is authored as SQL and includes row-level security policies,
`security definer` functions, check constraints that encode domain invariants,
and triggers. An ORM that owns the schema will either fail to represent those
or silently drift from them.

Kysely-with-codegen and `sqlc` both generate their types *from the live
database or the migration SQL*, so the schema stays in SQL where it belongs, and
a migration that adds a column makes the compiler point at the code that must
handle it.
