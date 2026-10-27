# Technical & Integration Design: overview

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, updated the same day for the thin hybrid. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

## 1. Purpose and Audience

This document specifies how Sooner is built and how it integrates with every external system it depends on. It is written for the engineers implementing the Flutter app, the four native modules and the Next.js admin console. **The backend has its own document** — `backend-design.md` — and engineers building the API should read that instead; see the note at the head of this file for which sections here it supersedes.

It assumes the decisions recorded in §11 of the business analysis are settled. Where a technical choice is still genuinely open, it appears in §21 rather than being silently assumed.

**What this document covers:** architecture, data model, sync protocol, time and recurrence semantics, native bridge contracts, third-party integration specifications, security, and release process.

**What it does not cover:** UI design (Phase 1 deliverable), API endpoint reference for the admin console (generated from the Supabase schema), and the test plan (separate document).

---

## 2. System Overview

Sooner is an **offline-first** application. The local SQLite database is the source of truth for the user's own device; the backend is a synchronisation and sharing layer, not a dependency. Every core feature — creating events, viewing countdowns, notifications, widgets — works with the network permanently unavailable.

This is not a stylistic preference. A countdown app that shows a spinner where a number should be has failed at its only job.

```mermaid
graph TB
    subgraph Device["User Device"]
        FA["Flutter App<br/>(Dart)"]
        DB[("Drift / SQLite<br/>source of truth")]
        SS["Shared Store<br/>App Group / SharedPreferences"]
        subgraph Native["Native Modules"]
            IW["SwiftUI Widgets<br/>Home / Lock / StandBy"]
            LA["Live Activity<br/>Dynamic Island"]
            GW["Glance Widget<br/>Android"]
            WT["Wear OS Tile"]
        end
    end

    subgraph Backend["Backend"]
        API["API service<br/>billing · share create/join · push · account deletion"]
        REST["PostgREST"]
        PG[("Postgres<br/>+ RLS + pg_cron")]
        RT["Realtime"]
        AU["Auth"]
        ST["Storage"]
    end

    subgraph Third["Third-Party"]
        RC["RevenueCat"]
        AM["AdMob + UMP"]
        FCM["FCM → APNs<br/>silent push"]
    end

    ADM["Next.js Admin<br/>(internal)"]
    WEB["Public share pages<br/>(Next.js)"]

    FA <--> DB
    FA --> SS
    SS --> IW & LA & GW & WT
    FA <-->|"sync, revoke, react, feedback, tokens"| REST
    FA -->|"share create/join, delete account"| API
    FA -->|"feedback screenshot"| ST
    FA <-.->|"subscribe, read-only"| RT
    FA --> AU
    FA <--> RC
    FA --> AM
    REST --> PG
    API --> PG
    PG -->|"shared event changed"| API
    RT -.-> PG
    RC -->|webhook| API
    ADM --> PG
    WEB --> PG
    API --> FCM
    FCM -.->|wake| FA
```

The edge worth noticing: **the app reads and writes Postgres directly, through
PostgREST, under row-level security** — the thin hybrid of `docs/DECISIONS.md`
#1. The API service handles only what RLS cannot express. Realtime reads
replication straight from Postgres, and screenshots upload with the client's own
session into a per-user Storage folder (`backend-design.md` §2).

### 2.1 Component responsibilities

| Component | Responsibility | Language |
|---|---|---|
| Flutter app | All UI, business logic, local persistence, sync orchestration | Dart |
| iOS widget extension | Render Home/Lock/StandBy widgets from the shared store | Swift / SwiftUI |
| Live Activity extension | Render Lock Screen + Dynamic Island live countdown | Swift / SwiftUI |
| Android Glance widget | Render home screen widgets | Kotlin / Glance |
| Wear OS tile | Render watch tile | Kotlin |
| API service | RevenueCat webhook, share create and join, push fan-out, account deletion (`backend-design.md` §2.1) | Open: TypeScript or Go |
| Supabase | Auth; persistence with RLS as the authorization boundary; PostgREST as the client's data path; realtime for shared events; storage; scheduled maintenance via `pg_cron` | Postgres |
| Next.js admin | Internal feedback inbox and analytics | TypeScript |
| Next.js public | Shared-countdown landing pages, universal link hosting | TypeScript |

### 2.2 Non-negotiable architectural rules

1. **Native modules never contain business logic.** They read a precomputed payload and render it. Any countdown arithmetic beyond "format this instant" lives in Dart.
2. **Widgets do not require the app to run.** They must render correct values after a cold boot with the app never launched that day.
3. **The network is never on the critical path** for reading or writing an event. Push and Realtime accelerate convergence; they are never relied on for correctness.
4. **Premium entitlement is verified server-side** for anything that costs us money (sync, sharing). Client-side gating alone is for UI affordances only. The enforcement point is `has_premium()` in the Postgres RLS policies; the API service calls the same function for its own premium operations (`backend-design.md` §8.3–8.4).
