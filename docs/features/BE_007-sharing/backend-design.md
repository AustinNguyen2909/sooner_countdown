# Backend Design: excerpt

> Split out of [`backend-design.md`](../../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 10. Sharing

### 10.1 The flow

```mermaid
sequenceDiagram
    participant A as Owner
    participant API as API service
    participant PG as Postgres
    participant W as Web page
    participant B as Joiner

    A->>API: POST /v1/shares { event_id }
    API->>PG: has_premium, owns event, insert shares(join_code)
    API-->>A: { share_id, join_code, url }
    A->>B: share link (iMessage / WhatsApp / Stories)
    B->>W: opens https://sooner.app/c/ABC234
    alt app installed
        W-->>B: universal link → app opens
        B->>API: POST /v1/shares/join { join_code }
        API->>PG: rate limit, insert share_members (elevated)
        API-->>B: { share_id, event_id }
        B->>PG: delta pull returns the shared event (RLS)
    else app not installed
        W-->>B: server-rendered countdown + install CTA
    end
```

The web fallback renders the countdown server-side, which makes shared links
indexable and turns every share into a landing page (`features/WEB_002-share-page`).

### 10.2 Join codes

Six characters from a 31-symbol unambiguous alphabet:

```
ABCDEFGHJKMNPQRSTUVWXYZ23456789
```

No `0`/`O`, no `1`/`I`/`L` — these codes get read aloud, typed from screenshots
and transcribed out of group chats. That gives **~887 million** combinations
(31⁶ = 887,503,681).

#### 10.2.1 Three sources disagreed; this is the resolution

Settled; do not re-derive. Before v1.1 the alphabet was specified three ways and
two were wrong. **31 symbols wins**, because it matches the stated rationale: `L`
is misread as `1` in exactly the situations these codes are used in. Applied
everywhere:

- `shares.join_code` is constrained to `^[A-HJKMNP-Z2-9]{6}$`.
- `JoinCode.alphabet` in the client matches it literally, guarded by
  `join_code_test.dart`.
- `generate_join_code()` was removed from the schema because it used `random()`,
  which is not a CSPRNG.

#### 10.2.2 Generating a code

The API service mints codes with a **CSPRNG**, avoiding modulo bias: 256 is not a
multiple of 31, so `randomBytes(6).map(b => alphabet[b % 31])` skews toward the
first ten symbols. Use a rejection-sampling primitive (`crypto.randomInt` in
Node, `crypto/rand.Int` in Go):

```ts
const ALPHABET = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';  // 31 symbols, §10.2.1

const joinCode = () =>
  Array.from({ length: 6 }, () => ALPHABET[randomInt(ALPHABET.length)]).join('');
```

Retry on unique-violation; three collisions in a row means the generator is
broken, so log it rather than looping.

**Entropy is not the defence. Rate limiting is.** `POST /v1/shares/join` is capped
at **10 attempts per user per hour**, counted in Postgres so the limit holds
across instances and restarts (§14.5). Without it the code space is enumerable,
and nothing else — no policy, no constraint — stands in front of enumeration.

### 10.3 Endpoints and direct paths

| Operation | Path | Notes |
|---|---|---|
| Create | `POST /v1/shares` (API, user tier) | Premium. Body `{ event_id }`. Returns `{ share_id, join_code, url }`. **Idempotent:** if the event already has a live share, return it — `shares.event_id` is not unique, so a retried create would otherwise mint a second share |
| Join | `POST /v1/shares/join` (API, elevated insert) | Rate-limited. Body `{ join_code }` |
| Revoke | `PATCH /rest/v1/shares?id=eq.…` `{ revoked_at }` (PostgREST) | `shares_owner_all` limits it to the owner |
| Members | `GET /rest/v1/share_members?share_id=eq.…` (PostgREST) | `share_members_select`: members may see each other |
| React | `PATCH /rest/v1/share_members?…` `{ reaction }` (PostgREST) | `share_members_update_own`. A single emoji, ≤ 8 bytes |
| Leave | `DELETE /rest/v1/share_members?…` (PostgREST) | `share_members_leave` |

Create also sets `events.share_id`; it does so in the same transaction, on the
user tier, under the owner's update policy.

Join error semantics, which the client renders as distinct messages:

| Status | Meaning |
|---|---|
| 404 | No live share for that code — including one that exists but the caller may not learn about |
| 410 | The owner revoked it |
| 409 | Already a member. The client treats this as success, which makes join retry-safe |
| 429 | Rate limit reached, with `Retry-After` |

### 10.4 Permissions

**Sharing is one-way.** The owner edits; members view and react. Collaborative
editing introduces a merge problem across untrusted parties for no proven
demand.

So a member's delta pull returns the shared event **read-only** — RLS gives
members a select policy on `events` and nothing else. Reactions write to
`share_members`, never to the event, and are last-write-wins per member.

#### 10.4.1 Revocation must be pulled explicitly

Revoking sets `revoked_at`. The member's next pull must **stop returning the
event** *and* tell the member it is gone, so the client deletes it locally rather
than leaving an orphan on a widget forever.

The second half does not happen by itself: `events_shared_select` requires
`s.revoked_at is null`, so the instant a share is revoked the event **stops
appearing in the member's delta**, which is indistinguishable from "unchanged".

So the client runs a second query in every sync cycle (§6.2 step 3), against
`shares` rather than `events` — `shares_member_select` carries no `revoked_at`
predicate, so a member can still see a revoked share row and its `event_id`:

```sql
select s.event_id
from public.shares s
join public.share_members m on m.share_id = s.id
where m.user_id = (select auth.uid())
  and s.revoked_at is not null
  and s.revoked_at > :last_revocation_check
```

and deletes those events locally, then rewrites the widget payload. That a member
retains visibility of a revoked `shares` row is load-bearing; do not add a
`revoked_at is null` filter to that policy without replacing this mechanism.

Rules:

- `revoked_at > :last_revocation_check` keeps the result bounded.
- **A member removed from a share** (their `share_members` row deleted) needs the
  same treatment, and deleting the row destroys the evidence. Record removal
  before the row goes — soft-delete `share_members` with a `deleted_at` is the
  simplest. Open: §21 #8.
- An owner's own events never appear here; owners delete via tombstones (§6.5).
- A client that receives an id it does not have ignores it, so a duplicate or
  late removal costs nothing.

### 10.5 Change propagation

| Path | Latency | Reliability |
|---|---|---|
| Realtime subscription | Seconds | Foregrounded app only |
| Silent push → background pull (§12) | Seconds to minutes | Best-effort |
| Foreground pull on resume | Next app open | **Unconditional — the guarantee** |

Realtime reaches the client from Postgres replication (`events` and
`share_members` are in the `supabase_realtime` publication) and needs no backend
code.
