# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 8. Authentication and Authorization

### 8.1 Identity comes from Supabase Auth

The backend issues no tokens of its own. PostgREST and the API service both
verify the JWT that Supabase Auth issued to the client.

**Anonymous sign-in on first launch.** Free users never see a signup wall — the
client obtains an anonymous session immediately, which gives every device a
stable user id for feedback tickets and analytics without collecting anything.
Anonymous users are ordinary `authenticated` principals; they simply hold no
entitlement.

Upgrade paths (Apple, Google, email magic link) are offered only when the user
reaches for a feature that needs an account. **Linking preserves the user id**,
so tickets, subscriptions and local data carry over with no migration logic.

### 8.2 Token verification

PostgREST verifies tokens itself. The API service verifies with the project's
JWKS endpoint (asymmetric ES256/RS256), caching the key set and refreshing on an
unknown `kid`:

```
https://<project>.supabase.co/auth/v1/.well-known/jwks.json
```

Projects still on the legacy symmetric secret verify HS256 against
`SUPABASE_JWT_SECRET`. **Prefer the asymmetric path** — the service then holds no
signing secret (§21 #1).

Verify, in order: signature, `exp`, `aud` (`authenticated`), and issuer. Extract
`sub` as the user id and `is_anonymous` as a claim. Reject anything else with 401
and no detail.

Apply the guard globally and opt out per route. **Default-deny is the point** — a
new route is protected before anyone remembers to think about it. The only public
routes are the health checks and the two webhooks (§9.2, §12.3), which
authenticate by shared secret instead.

### 8.3 Entitlement

A single entitlement identifier, `premium`, granted by any of three products
(monthly, annual, lifetime).

**The enforcement point is `has_premium(uuid)`**, a `security definer` function
reading `subscriptions`, called from the RLS policies of every premium write:
`events` insert/update, `tags` writes and `shares` insert. It treats a row as
active when `is_active` is true and `expires_at` is null (lifetime) or in the
future.

The API service calls the same function for its own premium checks (share
creation, §10.3) rather than re-implementing the rule.

The client gates its UI on entitlement read from the billing SDK's cache — that
is an affordance, so the paywall appears instantly and works offline. It is not a
security boundary.

Premium-gated: event and tag sync, share creation, device-token registration.
**Not** gated: joining a share, reacting, and feedback (§11), which is available
to every user including anonymous ones.

## 14. API Conventions

These apply to the API service. §14.6 also covers the PostgREST path.

### 14.1 Versioning

URI-prefixed: `/v1/…`. The client ships in app stores and old versions run for
months, so **breaking a v1 contract is not an option** — add v2 alongside.

The same applies to the schema the client reads and writes through PostgREST:
**columns the client uses are an API.** Renaming or dropping one breaks every
installed build; add, migrate, then remove only after old builds age out.

### 14.2 Casing

Request and response bodies are **snake_case**, matching the database columns, so
the API and PostgREST paths look the same to the client. The single exception is
the `recurrence` blob's internal keys (§5.4).

### 14.3 Errors

**API service:** RFC 9457 problem details:

```json
{
  "type": "https://sooner.app/problems/entitlement-required",
  "title": "Premium entitlement required",
  "status": 403,
  "detail": "Sharing requires an active premium entitlement.",
  "instance": "/v1/shares"
}
```

| Status | Used for |
|---|---|
| 400 | Malformed request |
| 401 | Missing or invalid token or webhook secret |
| 403 | Authenticated but not permitted, including entitlement failures |
| 404 | Not found, or not visible to this caller |
| 409 | Conflict — already a member |
| 410 | Gone — revoked share |
| 422 | Semantically invalid |
| 429 | Rate limited. Always include `Retry-After` |
| 500 | An unexpected fault. Never a domain outcome |
| 503 | Dependency unavailable. Include `Retry-After` |

**Never leak whether a resource exists** when the caller cannot see it: a share
code belonging to someone else and one that does not exist both return 404.

**PostgREST path:** errors arrive as Postgres error codes. The client maps them:

| Code | Meaning | Client action |
|---|---|---|
| `23514` `check_violation` | Constraint or trigger refused the row (time shape, shape checks, feedback rate limit with a hint) | Permanent: park, surface in sync status (§7.3). Feedback rate limit: back off |
| `23502` `not_null_violation` | Missing required field, e.g. `id` (§5.2.1) | Permanent: park |
| `23505` `unique_violation` | Row exists | Re-read and merge (§6.4) |
| `42501` / empty result on update | RLS refused: not owner, or not premium | Permanent for this operation; refresh entitlement |
| Network, 5xx, 503 | Transient | Retry with backoff, honouring `Retry-After` |

Without `Retry-After` and backoff, every client invents its own retry rate, and a
thundering herd after an outage turns a brief blip into a sustained one.

### 14.4 Idempotency

Every write is idempotent by construction, so there is **no `Idempotency-Key`
header and no `idempotency_keys` table**:

| Write | Why a retry is safe |
|---|---|
| Event upsert | Keyed on the client-generated id; the same content rewrites the same row (§6.4) |
| Tombstone | Set-once by trigger (§6.5) |
| Share create | Returns the existing live share for the event (§10.3) |
| Share join | 409 on repeat, which the client treats as success |
| Reaction, revoke | Last-write-wins on one column |
| Feedback ticket | **Not** naturally idempotent, so the client generates the ticket `id` and inserts with `Prefer: resolution=ignore-duplicates` (`on conflict do nothing`, which needs only the insert policy). A retry is a no-op. The rate-limit trigger fires before conflict detection, so a retry still counts toward the hourly cap; acceptable |
| Account deletion | Deleting a deleted user is a no-op |
| RevenueCat webhook | Deduplicated on event id (§9.2) |

The `idempotency_keys` table and its purge job in `20260904090000_idempotency.sql`
have never been executed; remove them in place (`features/BE_002-database`).

#### 14.4.1 Where the keys live

Removed in 2.0: there are no keys. See §14.4.

#### 14.4.2 The protocol

Removed in 2.0: see §14.4.

### 14.5 Rate limits

| Path | Limit | Where it is enforced |
|---|---|---|
| `POST /v1/shares/join` | 10 / user / hour | A counter table in Postgres (service role only), read and incremented in the join transaction — never per-instance memory, because it is the only defence against code enumeration (§10.2.2) |
| Feedback insert | 5 / user / hour | `enforce_feedback_rate_limit()` trigger |
| `POST /v1/shares` | 30 / user / hour | Same counter mechanism |
| PostgREST reads and writes | **None per user** | Supabase's platform limits only |

The last row is a deliberate trade. A misbehaving or malicious client can hammer
its own rows through PostgREST, and RLS confines the damage to that user's data;
at the planned scale the database absorbs it. If it ever becomes a problem, the
mitigation is a per-user counter in a trigger on `events`, or moving that write
path behind the service; §2.1 is where that decision gets recorded.

### 14.6 Validation

With the client writing directly, **the database is the only code every write
passes through**, so validation that used to live in an API schema lives in
constraints and triggers. The client validates the same rules first, so a user
sees a form error rather than a parked sync operation.

| Field | Rule | Where |
|---|---|---|
| `kind` + time fields | Time-shape invariant (§5.1) | `events_time_shape` check |
| `id` | Required | No default (§5.2.1) |
| `title` | 1–120 chars | Check |
| `time_zone` | A real IANA zone — a typo produces a countdown wrong by hours, which the client cannot detect | Trigger: `exists (select 1 from pg_timezone_names where name = new.time_zone)` (`pg_timezone_names` is a view, so this cannot be a check constraint) |
| `workweek` + `working_days_only` | `working_days_only` implies `workweek > 0` | Check |
| `reminders` | Array whose elements are one of the client's `Reminder` shapes: `atTime`, `oneDayBefore`, `oneWeekBefore`, `custom` with integer `minutes_before` in 0–525 600 | Check calling an immutable validation function. A malformed entry crashes notification scheduling on a background isolate |
| `recurrence` | Known `freq`, `interval ≥ 1`, ranges on `byMonth`/`byMonthDay`/`byWeekday` | Check calling an immutable validation function |
| `field_versions` | Future values clamped (§7.4) | Trigger |
| `deleted_at` | Server-stamped, set-once (§6.5) | Trigger |
| `emoji` | Exactly one grapheme cluster | **Client only.** SQL cannot count grapheme clusters; the `char_length(emoji) <= 8` check is the server-side bound. An event with eight emoji in that field is ugly, not dangerous |
| Diagnostics keys, attachment path | §11.3, §11.4 | Triggers on `feedback_tickets` |

Mirror the client's `Reminder` union in the validation function exactly, and
treat a mismatch as a test failure (§18) rather than something to be lenient
about — leniency here means storing a reminder no device can schedule.

API endpoints validate their own request bodies with one schema per payload
(Zod in TypeScript; struct tags plus explicit checks in Go).

---

## 19. Project Initialization

### 19.1 Scaffold

```bash
# From the repository root; no local stack (docs/DECISIONS.md #7)
supabase link --project-ref <dev-ref>
supabase db push --linked  # applies migrations the dev project lacks
supabase db lint --linked  # catches search_path and RLS issues
```

The API service is scaffolded once the language is chosen (§3). For TypeScript:
NestJS with the Fastify adapter, `zod`, `kysely` + `pg`, `jose`,
`firebase-admin`, `nestjs-pino`, `@sentry/nestjs`. For Go: `net/http` or `chi`,
`pgx`, `sqlc`, `lestrrat-go/jwx`, `firebase.google.com/go`.

### 19.2 Order of work

Each stage is independently demonstrable and checkable before the next depends
on it.

1. **Database comes up.** `supabase db push --linked` and `db lint --linked` are clean
   on the dev project. Fix a broken migration in place only until it first
   reaches a hosted project; after that, with a new migration.
2. **RLS suite.** Write it before anything points a real client at a hosted
   project. This is the authorization layer now.
3. **Schema changes for the hybrid:** drop the id defaults, add the §14.6
   triggers and checks, the §6.5 tombstone trigger, the §7.4 clamp, the §11
   feedback triggers, `has_premium()` on `device_tokens`; remove
   `idempotency_keys`; fix `should_send_share_push()`.
4. **Client sync fixes:** composite cursor, optimistic check, revocation query,
   permanent-error parking. Convergence test passes.
5. **API service:** config, health, JWT guard.
6. **Billing webhook.** Verified with a sandbox purchase on staging.
7. **Sharing:** create and join; repoint the client from the Edge Function
   calls.
8. **Feedback:** repoint the client to the direct insert.
9. **Push fan-out:** Firebase project, Database Webhook, receiver.
10. **Account deletion.**
11. **Verify the `pg_cron` jobs** ran (`select * from cron.job_run_details order
    by start_time desc`).

Do not reorder 2 after 4. Sync is where an authorization mistake is most
expensive.

### 19.3 Development project

There is no local stack (`docs/DECISIONS.md` #7); development uses a hosted
`dev` project.

```bash
supabase link --project-ref <dev-ref>
supabase db push --linked
supabase test db --linked  # runs the RLS suite (pgTAP)
```

The Flutter client points at the dev project through `app/config/dev.json`.

### 19.4 Definition of done for initialization

- [ ] `supabase db push --linked` applies cleanly to the dev project and `db lint --linked` is quiet
- [ ] RLS suite passes in CI
- [ ] A free user's event upsert is refused; a premium user's succeeds
- [ ] User B cannot read user A's events through PostgREST
- [ ] A convergence test passes: two offline edits, both survive
- [ ] The page-boundary pull test passes
- [ ] All four `pg_cron` jobs succeed in `cron.job_run_details` after a day
- [ ] The API service boots against the dev project, refuses to boot with a
      variable missing, and `/health/ready` reports the database reachable
- [ ] A request to the API with no token is 401
- [ ] Exactly one Database Webhook exists on `events`, pointing at the service
