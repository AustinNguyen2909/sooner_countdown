# Backend Design: overview

> Split out of [`backend-design.md`](../backend-design.md) on 2026-10-27, content unchanged. `§` numbers are backend-design.md's numbering; its index maps every `§` to a file.

## 1. Purpose and Audience

Sooner is a cross-platform countdown and event-tracker app. Users create events
("Vacation, 19 July"), see how long until they happen, get reminders, put them
on home-screen widgets, and — on the paid tier — sync across devices and share
countdowns with other people.

This document specifies the backend that serves that client: **Supabase**
(Postgres, Auth, Storage, Realtime) plus a **thin API service**. It is written
for the engineers building either half and for the client engineers who call
them.

**What this document covers:** what each component owns, the schema rules the
client depends on, how sync works over direct database access, conflict
resolution, authentication and authorization, billing, sharing, feedback, push,
scheduled work, and the order to stand it up in.

**What it does not cover:** the Flutter client's internal architecture, native
widget implementation, or UI design.

### 1.1 The one thing to understand before reading further

**The client works offline and is the source of truth for its own device.** Its
local SQLite database is authoritative for the user's own data; the backend is
a synchronisation and sharing layer. Every core feature — creating events,
viewing countdowns, notifications, widgets — must keep working with the backend
permanently unreachable.

A countdown app that shows a spinner where a number should be has failed at its
only job. The thin hybrid follows from this: the backend is a place the client
reconciles with, so the less code sits between the client and the database, the
fewer things can be down.

---

## 2. System Overview

### 2.1 What each component owns

| Component | Owns | Technology |
|---|---|---|
| **Postgres** | Persistence. Schema, constraints and triggers that encode the domain rules. **Row-level security as the authorization boundary** for every client read and write. Scheduled maintenance via `pg_cron` (§13) | Postgres (Supabase-hosted) |
| **PostgREST** | The client's read and write path for events, shares, reactions, feedback and device tokens | Supabase |
| **Supabase Auth** | Identity. Issues the JWTs that PostgREST and the API both verify | Supabase |
| **Supabase Realtime** | Read-only change notification to foregrounded clients | Supabase |
| **Supabase Storage** | Feedback screenshots, uploaded directly by the client under a per-user folder policy | Supabase |
| **API service** | The four operations RLS cannot express: RevenueCat webhook (§9), share create and join (§10), push fan-out (§12), account deletion (§15) | Language open — §3 |
| **Flutter client** | All UI, all business logic, the conflict merge, local persistence, countdown arithmetic | Dart |

**The rule for what goes in the API service:** an operation belongs there only
if it needs a secret, the service role, a cryptographically secure random
value, or a rate limit that must hold across clients. Everything else goes
through PostgREST under RLS. The service is also where future server features
land, so it is kept small, not absent.

### 2.2 Request topology

```mermaid
graph TB
    subgraph Device["User Device"]
        FA["Flutter App"]
        DB[("Local SQLite<br/>source of truth for this device")]
    end

    subgraph Supabase["Supabase"]
        AU["Auth"]
        REST["PostgREST"]
        PG[("Postgres<br/>RLS + triggers<br/>+ pg_cron")]
        RT["Realtime"]
        ST["Storage"]
        WH["Database Webhook"]
    end

    subgraph API["API service"]
        BILL["Billing webhook"]
        SHARE["Share create / join"]
        PUSH["Push fan-out"]
        ACC["Account deletion"]
    end

    subgraph Third["Third-party"]
        RC["RevenueCat"]
        FCM["FCM → APNs"]
    end

    FA -->|"sign in"| AU
    FA -->|"sync, revoke, react,<br/>feedback, tokens"| REST
    REST --> PG
    FA -->|"upload screenshot"| ST
    FA -.->|"subscribe, read-only"| RT
    RT -.-> PG
    FA -->|"create / join share,<br/>delete account"| SHARE & ACC
    RC -->|webhook| BILL
    PG --> WH -->|"shared event changed"| PUSH
    SHARE & BILL & PUSH & ACC --> PG
    PUSH --> FCM
    FCM -.->|"silent wake"| FA
```

### 2.3 Non-negotiable architectural rules

These exist because breaking them produces bugs that are invisible in testing
and highly visible to users.

1. **The server never computes a countdown.** Not the number of days, not the
   next occurrence of a recurring event, not a formatted string. It stores
   absolute dates and instants; the client derives everything (§5).
2. **The backend never blocks a local write.** The client queues mutations and
   drains the queue opportunistically. A failure from PostgREST or the API must
   never lose data or surface as a failure to save.
3. **Every write is idempotent.** The client retries indefinitely. Upserts are
   keyed on client-generated ids, tombstones are set-once, and each API endpoint
   is idempotent by construction (§14.4).
4. **RLS is the authorization boundary.** Every table has it enabled; every
   policy is covered by a test (§18). The client holds only the public anon key
   and the user's JWT. Anything that costs money — sync, sharing, push — is
   gated by `has_premium()` in a policy or checked by the API service.
5. **The service role is confined to the API service's elevated operations**
   (§8.4.2). It never reaches the client or the browser.
6. **No event content leaves the backend in a push payload.** Pushes are
   content-free wake signals (§12.4).
