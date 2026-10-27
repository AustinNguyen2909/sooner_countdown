# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 12. Shared Countdowns

### 12.1 Flow

```mermaid
sequenceDiagram
    participant A as Owner (app)
    participant API as API service
    participant PG as Postgres
    participant W as Web (Next.js)
    participant B as Joiner (app)

    A->>API: POST /v1/shares { event_id }
    API->>PG: has_premium, owns event, insert shares(join_code)
    API-->>A: https://sooner.app/c/ABC234
    A->>B: share link (iMessage / WhatsApp / Stories)
    B->>W: open link
    alt app installed
        W-->>B: universal link → app opens
        B->>API: POST /v1/shares/join { join_code }
        API->>PG: rate limit, insert share_members
        B->>PG: delta pull (PostgREST, RLS) + realtime subscription
    else app not installed
        W-->>B: public countdown page + install CTA
    end
```

Note the example code: `ABC123` would be invalid — `1` is not in the alphabet
(§12.3).

### 12.2 Universal / App Links

Hosted by the Next.js public site:

- `https://sooner.app/.well-known/apple-app-site-association` — served as `application/json`, no file extension, no redirect
- `https://sooner.app/.well-known/assetlinks.json` — SHA-256 fingerprints for both debug and release signing keys

The web fallback page is not a consolation prize. It renders the live countdown server-side, which makes shared links SEO-indexable and turns every share into a landing page. This is the cheapest acquisition channel we have.

### 12.3 Permissions

Sharing is **one-way** in v1. The owner edits; members view and react. Collaborative editing introduces a merge problem across untrusted parties for no proven demand — deferred until we see usage data.

`join_code` is 6 characters from a **31-symbol** unambiguous alphabet —
`ABCDEFGHJKMNPQRSTUVWXYZ23456789`, excluding `0`/`O` and `1`/`I`/`L` — giving
**~887 million** combinations, not the "~1 billion" this document claimed
through v1.1. The earlier figure came from a 32-symbol alphabet that included
`L`, contradicting its own rationale; `backend-design.md` §10.2.1 records the
resolution across all three places the alphabet was written down.

Entropy is not the defence: `POST /v1/shares/join` is rate-limited to 10
attempts per user per hour, counted in Postgres so it holds across API
instances, and that limit is the only thing in front of enumeration
(`backend-design.md` §10.2.2, §14.5). Revoke, member lists and reactions go
straight to Postgres under RLS; only create and join use the API.

### 12.4 Change propagation

When an owner edits a shared event, members converge through three independent paths, in descending order of speed and reliability:

| Path | Latency | Reliability |
|---|---|---|
| Realtime subscription | Seconds | Foregrounded app only |
| Silent push → background pull (§6.6) | Seconds to minutes | Best-effort; throttled on iOS, Doze/OEM-dependent on Android |
| Foreground pull on resume | Next app open | **Unconditional — the correctness guarantee** |

Members never write to a shared event (§12.3), so there is no conflict to resolve on this path — it is strictly owner-to-member replication. Member *reactions* write to `share_members`, not to the event, and are last-write-wins per member.

Revoking a share sets `revoked_at`. **The next member pull does not 403** — the
event stops matching the member's read policy, so it silently vanishes from the
delta, which is indistinguishable from "unchanged". So every sync cycle also
queries `shares` for revocations since the last check (members can still read a
revoked `shares` row); the client deletes those events locally and rewrites the
widget payload. Without that the
countdown stays on the member's home screen forever
(`backend-design.md` §10.4.1).
