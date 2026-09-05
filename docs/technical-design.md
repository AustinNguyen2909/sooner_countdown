# Sooner — Technical & Integration Design

**Version:** 1.2
**Date:** 2026-09-04
**Status:** Draft for engineering review
**Companion document:** [`business-analysis.md`](./business-analysis.md) — product scope, monetization, delivery plan
**Backend companion:** [`backend-design.md`](./backend-design.md) — the NestJS API server

> **The backend has moved, and parts of this document are superseded.** The
> client no longer writes to Postgres directly: a NestJS API owns every write
> and the sync delta-pull, while Supabase keeps Auth, Storage and Realtime.
> `backend-design.md` is authoritative wherever the two disagree about the
> backend, and it supersedes **§6.3–6.4** (the sync protocol as direct Postgres
> access), **§11.2** (RLS as the enforcement point) and **§11.3** (Deno Edge
> Functions) outright. Those sections are retained, annotated, because the
> client-side halves of them — the outbox, the cursor, the merge rules — are
> still specified here.
>
> **This document remains the authority on the client**: architecture, time and
> recurrence semantics, the native bridge contracts, notifications and widgets.
> Section numbers in the two documents are independent; a `§` here never points
> into that one, and vice versa. Cross-document references are always written
> out in full.

---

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
        API["NestJS API<br/>every write · delta-pull"]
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
    FA <-->|"read + write"| API
    FA <-.->|"subscribe, read-only"| RT
    FA --> AU
    FA <--> RC
    FA --> AM
    API --> PG
    API --> ST
    RT -.-> PG
    RC -->|webhook| API
    ADM --> PG
    WEB --> PG
    API --> FCM
    FCM -.->|wake| FA
```

The one edge worth noticing: **the app no longer touches Postgres directly.**
Realtime still reads replication straight from Postgres, which is why shared-event
propagation needs no code in the API, and Storage uploads go to a signed URL the
API mints rather than through the client's own session.

### 2.1 Component responsibilities

| Component | Responsibility | Language |
|---|---|---|
| Flutter app | All UI, business logic, local persistence, sync orchestration | Dart |
| iOS widget extension | Render Home/Lock/StandBy widgets from the shared store | Swift / SwiftUI |
| Live Activity extension | Render Lock Screen + Dynamic Island live countdown | Swift / SwiftUI |
| Android Glance widget | Render home screen widgets | Kotlin / Glance |
| Wear OS tile | Render watch tile | Kotlin |
| NestJS API | Every write, the sync delta-pull, sharing, billing reconciliation, feedback ingest, push fan-out (`backend-design.md`) | TypeScript / Node |
| Supabase | Auth, persistence, realtime for shared events, storage, scheduled maintenance via `pg_cron` | Postgres |
| Next.js admin | Internal feedback inbox and analytics | TypeScript |
| Next.js public | Shared-countdown landing pages, universal link hosting | TypeScript |

### 2.2 Non-negotiable architectural rules

1. **Native modules never contain business logic.** They read a precomputed payload and render it. Any countdown arithmetic beyond "format this instant" lives in Dart.
2. **Widgets do not require the app to run.** They must render correct values after a cold boot with the app never launched that day.
3. **The network is never on the critical path** for reading or writing an event. Push and Realtime accelerate convergence; they are never relied on for correctness.
4. **Premium entitlement is verified server-side** for anything that costs us money (sync, sharing). Client-side gating alone is for UI affordances only. The enforcement point is the API's entitlement guard, with Postgres RLS as defence-in-depth behind it (`backend-design.md` §8.3–8.4).

---

## 3. Client Architecture (Flutter)

### 3.1 Layering

```
lib/
├── app/                    # bootstrap, routing, theme, localisation
├── features/               # feature-first modules
│   ├── events/
│   │   ├── data/           # repositories, DAOs, mappers
│   │   ├── domain/         # entities, use cases, pure countdown logic
│   │   └── presentation/   # widgets, controllers
│   ├── sharing/
│   ├── paywall/
│   ├── feedback/
│   └── settings/
├── core/
│   ├── time/               # clock abstraction, recurrence, working-days
│   ├── sync/               # sync engine, conflict resolution
│   ├── bridge/             # native channel wrappers (widgets, live activity)
│   ├── notifications/
│   └── ads/
└── l10n/                   # ARB files
```

**Feature-first, not layer-first.** Each feature owns its data, domain and presentation. `core/` holds only what genuinely crosses features.

### 3.2 State management

**Riverpod** for dependency injection and state. Chosen over alternatives because the countdown UI depends heavily on derived, time-varying state, and Riverpod's provider composition expresses that cleanly without manual subscription management.

A single `tickerProvider` emits at an interval derived from the most granular countdown currently visible — one second when an h:m:s display is on screen, one minute otherwise, and it pauses entirely when the app is backgrounded. Never run a one-second timer to update a screen showing days.

### 3.3 The clock abstraction

All time reads go through a `Clock` interface, never `DateTime.now()` directly.

```dart
abstract interface class Clock {
  DateTime nowUtc();
  tz.Location deviceTimeZone();
}
```

This is load-bearing for testing. Countdown correctness across DST boundaries, leap years, and timezone changes is untestable if the code reads the system clock directly. Every DST bug we ship will be found here or not at all.

---

## 4. Data Model

### 4.1 Core entity: Event

| Field | Type | Notes |
|---|---|---|
| `id` | UUID v7 | Client-generated. v7 is time-ordered, which keeps index locality on sync |
| `title` | text | 1–120 chars |
| `emoji` | text | Single grapheme cluster |
| `colour` | int | ARGB |
| `kind` | enum | `allDay` \| `timed` |
| `local_date` | date | Set when `kind = allDay`. Floating — no timezone |
| `instant_utc` | timestamptz | Set when `kind = timed` |
| `time_zone` | text | IANA id, e.g. `Asia/Ho_Chi_Minh`. Set when `kind = timed` |
| `recurrence` | jsonb | See §7.3. Null for one-off events |
| `notes` | text | Nullable |
| `display_format` | enum | `auto` \| `days` \| `monthsDays` \| `full` \| `hms` — premium |
| `working_days_only` | bool | See §7.4 |
| `workweek` | int | Bitmask, Mon=1 … Sun=64. Default 31 (Mon–Fri) |
| `reminders` | jsonb | Array of offsets, see §8.2 |
| `is_pinned` | bool | Drives widget selection default |
| `created_at` | timestamptz | |
| `updated_at` | timestamptz | Sync conflict resolution |
| `deleted_at` | timestamptz | Soft delete tombstone, nullable |
| `owner_id` | UUID | Supabase auth uid |
| `share_id` | UUID | Nullable. Non-null once shared |

### 4.2 Supporting entities

- **`tags`** — `id`, `name`, `colour`, `owner_id`, plus timestamps. Free tier limited to 3, **enforced client-side only.** The schema carries an `enforce_tag_limit()` trigger, but it cannot fire: writes to `tags` require an active entitlement, so a free user's tags never reach the database at all. It is a product limit on local data, not a security boundary — see `backend-design.md` §5.7.
- **`event_tags`** — join table.
- **`shares`** — `share_id`, `event_id`, `owner_id`, `join_code`, `created_at`, `revoked_at`.
- **`share_members`** — `share_id`, `user_id`, `display_name`, `joined_at`, `reaction`.
- **`feedback_tickets`** — see §14.2.
- **`subscriptions`** — mirror of RevenueCat entitlement state, see §13.1.

### 4.3 The critical modelling decision: floating vs. absolute time

This is the single most consequential choice in the data model, and getting it wrong produces the bug class that destroys ratings in this category.

**All-day events are floating.** "Christmas is 25 December" is true regardless of where you are. If a user in Ho Chi Minh City flies to London, Christmas does not move. Store `local_date` as a bare date with no timezone, and compute the countdown against the *device's current local midnight*.

**Timed events are absolute.** "The flight departs 14:35" is a specific instant. Store `instant_utc` plus the originating `time_zone` so we can display the original local time when the user has since travelled.

Storing all-day events as `2026-12-25T00:00:00Z` is the tempting shortcut and it is wrong. It puts Christmas at 7am on 25 December for a user in Vietnam and at 4pm on 24 December for one in Los Angeles, and it silently shifts every anniversary by a day for half the world.

---

## 5. Local Persistence

**Drift** over SQLite, with schema migrations checked into version control and a migration test for every version step.

### 5.1 Query patterns

The list screen is the hot path. It must render 200+ events at 60fps.

- The countdown value is **never stored** — it is derived. Storing it guarantees staleness at midnight.
- The list query returns events ordered by a computed `next_occurrence_utc`, materialised into an indexed column and recomputed on write and at each local midnight rollover (§7.5).
- Tag filters use a covering index on `event_tags(tag_id, event_id)`.

### 5.2 Write path

Every mutation is a single transaction that:

1. Writes the event row, setting `updated_at = now()`
2. Recomputes `next_occurrence_utc`
3. Enqueues a sync operation in the outbox (§6.2)
4. Reschedules affected notifications (§8.3)
5. Rewrites the widget payload (§9.2)

Steps 4 and 5 are debounced by 300ms so a rapid sequence of edits produces one reschedule, not ten.

---

## 6. Sync Protocol

### 6.1 Design constraints

- Sync is a **premium feature**. Free users run purely local.
- The user may edit on two devices while both are offline. We need deterministic convergence, not correctness-by-luck.
- Full-table sync is unacceptable — a user with 500 events on mobile data should transfer only what changed.

### 6.2 Outbox pattern

Every local mutation appends to a `sync_outbox` table: `(id, entity_type, entity_id, op, payload, attempts, created_at)`.

The operation's `id` doubles as its **idempotency key**: it is sent as the `Idempotency-Key` header and must stay stable across every retry of that operation, because the API replays a stored response rather than executing twice (`backend-design.md` §14.4). This matters precisely because of the retry rule below — a client that retries indefinitely cannot tell "request lost" from "response lost", so the key is the only thing that makes the difference safe.

A background worker drains the outbox whenever connectivity is available and the user holds the `premium` entitlement. Failed operations back off exponentially (2s → 4s → … → 5min cap) and are retried indefinitely; they are never silently dropped. After 10 consecutive failures the sync status surfaces in Settings with a "Report a problem" affordance that prefills a feedback ticket (§14).

### 6.3 Pull

> **Superseded as a protocol** by `backend-design.md` §6.3. The pull is an
> authenticated HTTP call, not a Postgres query. What remains true here is the
> client's side of it: one cursor per device, tombstones applied like any other
> row, and the pull never on the critical path for a read.

```
GET /v1/sync/events?cursor=<opaque>&limit=500
```

**The cursor is opaque and server-issued.** It is whatever string the last
response returned — internally a composite over `(updated_at, id)` — and the
client's only contract is to store it and send it back. It is emphatically *not*
"the highest `updated_at` observed", which was this document's original design
and is unsafe: a batch write stamps every row in the transaction from the same
`now()`, so identical timestamps are the normal case, and a timestamp-only
cursor drops rows that straddle a page boundary with no error anywhere. See
`backend-design.md` §6.3.1.

The practical consequence for the client is that `SyncCursorStore` holds a
string, not a `DateTime`, and never computes a cursor of its own.

Tombstones (`deleted_at IS NOT NULL`) are included in the delta so deletions
propagate; they are purged server-side after 90 days, which is comfortably
longer than any realistic offline window.

**Shared events that the user has lost access to arrive separately.** A revoked
share stops matching the member's read policy, so the event simply disappears
from the delta — indistinguishable from "unchanged". The response therefore
carries a `removed_event_ids` list, and the client must delete those events
locally and rewrite the widget payload. Ignoring it leaves a dead countdown on a
home screen forever (`backend-design.md` §10.4.1).

**Only events sync.** Tags and tag assignments have no endpoints, so they are
local-only in v1 even for premium users — `backend-design.md` §6.6 records why
and what closing it needs.

### 6.4 Conflict resolution

> **The merge now happens on the server**, inside a transaction, so there is one
> implementation and two clients cannot interleave into an inconsistent result
> (`backend-design.md` §7.1). The client keeps its own implementation for
> reconciling a delta-pull against unsent local edits, and as defence-in-depth.
> **The two must agree**, and the rules below are the shared specification: change
> one, change both, and keep both test suites in step.

**Last-write-wins on `updated_at`, at field granularity for scalar fields.**

Whole-row LWW would let a title edit on phone silently discard a colour change on tablet. Field-level merge avoids the most common and most annoying class of loss. Each mutable field carries a `_updated_at` entry in a `field_versions` jsonb column; on merge, each field independently takes the value with the later timestamp.

**Ties go to the remote row.** The server stamps `updated_at` on everything that reaches it, so an exact tie means both sides describe the same server write and the server's copy is canonical.

Three cases are deliberately excluded from independent field-level merge:

- **Deletion always wins over edit.** A user who deleted an event on one device does not want it resurrected by a stale edit on another. The server answers such a write with `rejected_deleted`, and the client must drop the pending operation rather than retry it forever.
- **The time shape merges as one unit, never four.** `kind`, `local_date`, `instant_utc` and `time_zone` are coupled by the `events_time_shape` constraint (§4.3). Merging them independently takes `kind` from one device and `local_date` from the other, producing a row Postgres refuses outright — so the outbox retries something unstorable forever instead of converging. The newest version among the four decides, and all four come from the winning side, nulls included.
- **`recurrence` merges whole.** Merging individual recurrence sub-fields can produce a rule that neither device ever specified.

In the client this is the split between `mergeableEventFields` and
`atomicEventFieldGroups` in `core/sync/conflict_merge.dart`. A field that is
coupled to another field belongs in a group; adding it to the independent set
reintroduces the bug above.

Clock skew is bounded by using the **server's** `now()` for `updated_at` on any row that reaches the server, with the client value used only while the row is local-only. Client-supplied `field_versions` are therefore *relative markers, not trusted times*: the server clamps values more than 24 hours in the future, and logs — rather than clamps — versions that are far in the past, since a stale offline edit and a slow clock are indistinguishable (`backend-design.md` §7.4).

### 6.5 Realtime

Supabase Realtime is used **only for shared events** (§12), where a second user's change should appear within seconds. Personal sync uses polling on foreground plus a push-triggered pull, which is dramatically cheaper than holding a websocket open for a workload that changes a few times a day.

### 6.6 Push-triggered sync

Realtime only reaches a foregrounded app. To propagate a shared-event change to a device whose app is backgrounded or terminated — which is the normal case — we need a push.

**Transport: FCM for both platforms.** Firebase delivers to APNs on iOS via an uploaded `.p8` auth key, so this is one integration rather than two. Direct APNs would save a dependency but doubles the server-side send path for no benefit.

#### Token registry

```sql
create table public.device_tokens (
  user_id     uuid not null references auth.users on delete cascade,
  token       text primary key,
  platform    text not null check (platform in ('ios','android')),
  app_version text not null,
  updated_at  timestamptz not null default now()
);
```

RLS: owner-only. Tokens are registered **only for users with sync enabled** — free users have nothing to sync and are never sent a push. Stale tokens are pruned when FCM returns `UNREGISTERED`.

#### Send path

Fan-out is performed by the API, in the same request as the write but after the
transaction commits — **not** by a database webhook. The earlier design fired a
`notify-share-members` Edge Function from an `AFTER UPDATE` webhook; that path is
decommissioned, because enabling both sends every member two wake-ups per change
and runs two independent coalescing windows (`backend-design.md` §12.3.1). The
API is also the only participant that knows who the actor was, which is what lets
it exclude their devices.

```mermaid
sequenceDiagram
    participant O as Owner device
    participant API as NestJS API
    participant PG as Postgres
    participant FCM as FCM / APNs
    participant M as Member device

    O->>API: POST /v1/sync/events (shared event)
    API->>PG: write, commit
    API->>PG: select member tokens (exclude actor)
    API->>FCM: silent data message {type, share_id}
    FCM->>M: wake background handler
    M->>API: GET /v1/sync/events?cursor=…
    M->>M: write Drift, rewrite widget payload, reload timelines
```

#### Payload

```json
{ "type": "share_changed", "share_id": "018f...", "v": 1 }
```

**The push carries no content.** No title, no date, no member name. It is a wake signal; the device pulls the actual data over an authenticated channel. This keeps event content out of Google's and Apple's infrastructure and means the payload needs no privacy review.

#### Platform behaviour, and its limits

| | iOS | Android |
|---|---|---|
| Type | `content-available: 1`, `apns-push-type: background`, `apns-priority: 5` | Data-only message, normal priority |
| Handler | Background isolate | `@pragma('vm:entry-point')` background handler |
| Delivery | **Best-effort, throttled** — roughly 2–3/hour, suppressed in Low Power Mode and when the user force-quit the app | Delayed by Doze; OEM power managers may drop entirely (§9.5) |

**Silent push is not a guarantee on either platform, and the design must not assume it.** It is an optimisation that makes shared events feel live. Correctness still comes from the foreground pull on app resume, which runs unconditionally. Anyone who treats background push as reliable delivery will ship a bug that reproduces only on someone else's phone.

Sends are coalesced: at most one push per share per 60 seconds, so an owner editing a title character by character does not fan out fifty wake-ups. The `share_push_ledger` table and its `should_send_share_push()` function still implement this — the API calls them now instead of the Edge Function.


---

## 7. Time, Timezone and Recurrence

This section is the technical heart of the product. Every bug here is user-visible, and most are visible as a wrong number on a widget the user is staring at.

### 7.1 Library

`package:timezone` with the full IANA database bundled. The device's zone is resolved at startup and re-resolved on `ACTION_TIMEZONE_CHANGED` (Android) and `NSSystemTimeZoneDidChangeNotification` (iOS).

### 7.2 Countdown computation

```dart
/// Days remaining for an all-day event, computed in calendar days —
/// NOT by dividing an elapsed duration by 24 hours.
int daysUntil(DateTime localMidnightToday, DateTime targetLocalDate) =>
    targetLocalDate.difference(localMidnightToday).inDays;
```

The naive implementation — `target.difference(now).inDays` — is wrong twice over. It truncates toward zero, so an event 0.9 days away reads "0 days", and it counts elapsed 24-hour periods rather than calendar days, so it is off by one across every DST transition. Both must be computed against local midnight boundaries.

### 7.3 Recurrence

A constrained subset of RFC 5545 RRULE, stored as jsonb:

```json
{ "freq": "yearly", "interval": 1, "byMonthDay": 25, "byMonth": 12 }
```

Supported: `daily`, `weekly`, `monthly`, `yearly`, each with an `interval`. Deliberately unsupported in v1: `BYSETPOS`, `COUNT`, `UNTIL`, and multi-value `BYDAY`. These add substantial complexity for cases a countdown app does not need.

**The keys are camelCase, and deliberately so.** Every other JSON payload in the
project is snake_case — the widget payload, the Postgres columns, the API's
request and response bodies — which is why `Recurrence` opts out of the
project-wide `build.yaml` casing. The blob is written and read by the client and
passes through the backend opaquely, so normalising it would mean migrating
stored data to fix a cosmetic inconsistency. `backend-design.md` §5.4 documents
it as the API's one wire-format exception and recommends leaving it.

**Edge cases that must have explicit tests:**

| Case | Rule |
|---|---|
| 29 Feb, yearly, non-leap year | Occurs 28 Feb |
| 31st monthly, in a 30-day month | Occurs on the last day of the month |
| DST spring-forward onto a 02:30 timed event | Clamp to 03:00 local |
| DST fall-back onto an ambiguous local time | Take the first (earlier) occurrence |

### 7.4 Working-days counting

Counts only days whose weekday bit is set in `workweek`. v1 does **not** subtract public holidays — holiday calendars are per-country, per-region, and need annual maintenance. Called out in the UI as "working days" rather than "business days" to avoid implying holiday awareness we do not have.

**Decision: build our own holiday dataset in a later phase**, rather than licensing one. The shape when we do: a versioned `holidays(country, region, date, name)` table in Supabase, shipped to clients as a delta-synced reference table so counting stays offline. Budget for annual curation — this is a recurring maintenance commitment, not a one-off import, and it is the reason it is not in v1.

### 7.5 The midnight rollover

At each local midnight every countdown changes. This drives four separate actions and each has to be scheduled independently, because none of them can rely on the app being open:

| Surface | Mechanism |
|---|---|
| Flutter UI | Timer scheduled to the next local midnight; recompute and rebuild |
| Local DB | Recompute `next_occurrence_utc` for recurring events |
| iOS widget | WidgetKit timeline entries generated at each local midnight (§9.3) |
| Android widget | `AlarmManager` exact alarm at local midnight, plus `ACTION_DATE_CHANGED` / `ACTION_TIMEZONE_CHANGED` receivers |

---

## 8. Notifications

### 8.1 Platform integration

`flutter_local_notifications` with `zonedSchedule` and explicit `tz.TZDateTime`. Never use `schedule` with a raw `DateTime` — it does not survive DST correctly.

**Permissions:**

| Platform | Requirement |
|---|---|
| iOS | `UNAuthorizationOptions` requested at the first reminder-setting action, not at launch |
| Android 13+ | `POST_NOTIFICATIONS` runtime permission |
| Android 12+ | `SCHEDULE_EXACT_ALARM`; on Android 14+ this is not user-grantable by default, so we declare `USE_EXACT_ALARM` (permitted for alarm/calendar-class apps, which we are) |

### 8.2 Reminder offsets

Stored per event as an array of offsets: `at_time`, `1_day_before`, `1_week_before`, plus a premium custom offset. Each expands to one scheduled notification per upcoming occurrence.

### 8.3 The 64-notification problem

**iOS permits only 64 pending local notifications per app.** A user with 40 events and three reminders each wants 120. This is a hard platform limit with no workaround, and handling it wrongly means reminders silently stop firing — the single worst failure mode this app has.

Strategy:

1. Maintain a **scheduling window**, not a full schedule. Sort all pending reminder instants ascending and schedule only the nearest 60, reserving 4 slots for system use.
2. Reschedule the window on app foreground, after any mutation, and from a background refresh task (`BGAppRefreshTask` on iOS, `WorkManager` on Android).
3. Schedule a **sentinel notification** at the far edge of the window whose delivery triggers a background refresh, so the window advances even if the user has not opened the app for weeks.
4. Surface honestly: if a user's configuration exceeds what the window can cover, Settings shows which reminders are actually scheduled rather than pretending all of them are.

Android has no equivalent hard cap but is subject to OEM battery restrictions, which is a worse problem because it is silent and vendor-specific. The doctor flow (§15.3) exists primarily for this.

---

## 9. Native Integration: Widgets

### 9.1 The fundamental constraint

**Widgets cannot run Dart.** The Flutter engine does not execute in a WidgetKit extension or a Glance provider. Every widget surface is native code reading a precomputed payload from shared storage. This is true of Flutter, React Native and Expo alike — it is a platform property, not a framework limitation.

The bridge is `home_widget`, which wraps App Group `UserDefaults` on iOS and `SharedPreferences` on Android.

### 9.2 The payload contract

The Dart side owns this schema. It is versioned, because a widget extension updated by the App Store may briefly run against a payload written by an older app build, or vice versa.

```json
{
  "v": 1,
  "written_at": "2026-08-31T09:12:44Z",
  "locale": "en",
  "events": [
    {
      "id": "018f...",
      "title": "Vacation",
      "emoji": "✈️",
      "colour": 4280391411,
      "kind": "allDay",
      "target_local_date": "2026-07-19",
      "target_instant_utc": null,
      "display_format": "monthsDays",
      "working_days_only": false,
      "workweek": 31
    }
  ]
}
```

Rules:

- **Absolute targets only, never precomputed countdown values.** If we wrote `"days_left": 52`, the widget would display 52 forever until the app next ran. The widget must be able to derive the correct number itself at any future moment.
- The payload contains at most 20 events — the widget only ever displays a handful, and App Group storage is not a database.
- Unknown fields are ignored by the reader; a reader encountering a higher `v` than it understands renders a "please update Sooner" state rather than crashing.

### 9.3 iOS: WidgetKit

**Refresh budget is the governing constraint.** WidgetKit grants roughly 40–70 timeline refreshes per widget per day and the system may grant fewer. Burning the budget on a ticking clock leaves nothing for real updates.

Two rendering strategies, chosen per display format:

| Display | Technique | Timeline cost |
|---|---|---|
| Days / months+days | `TimelineEntry` per local midnight | 1 entry/day |
| h:m:s live tick | `Text(timerInterval:countsDown:)` | **Zero** — SwiftUI renders the tick without any timeline reload |

`Text(timerInterval:)` is the key API. It lets the system animate a live countdown entirely within one timeline entry, which is what makes a second-resolution widget viable at all.

Timeline reloads are additionally triggered by `WidgetCenter.shared.reloadAllTimelines()` from the app after any mutation.

**StandBy** requires no separate widget target — it reuses the `.systemSmall` family with `.widgetRenderingMode(.vibrant)` handled by the accessory rendering environment. **Lock Screen** requires `.accessoryRectangular`, `.accessoryCircular` and `.accessoryInline` families.

### 9.4 Android: Glance

Glance composables read the same JSON from `SharedPreferences` via `HomeWidgetGlanceStateDefinition`.

Update triggers:

1. `HomeWidgetPlugin.updateWidget()` from Dart after any mutation
2. An exact `AlarmManager` alarm at the next local midnight, rescheduled by the receiver each time it fires
3. Broadcast receivers for `ACTION_DATE_CHANGED`, `ACTION_TIMEZONE_CHANGED`, `ACTION_TIME_CHANGED`, `ACTION_BOOT_COMPLETED`

There is no Android equivalent of `Text(timerInterval:)` in Glance. Second-resolution countdowns on an Android home screen widget are therefore **not offered** — we display minute resolution at finest. Attempting per-second widget updates on Android drains battery and gets the app killed by OEM power managers, which costs us far more than the feature is worth.

### 9.5 OEM battery management

Xiaomi (MIUI), Samsung, Huawei, OPPO and Vivo aggressively terminate background work and silently cancel alarms. This is the highest-risk area on Android and is not fully solvable in code.

Mitigations: request `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` in context, detect vendor and deep-link to the vendor's autostart settings screen from the doctor flow (§14.3), and maintain a device test matrix covering at minimum Xiaomi, Samsung and Pixel.

### 9.6 Wear OS tile

Kotlin, using the Tiles + ProtoLayout libraries. Reads the same payload via a Data Layer replication from the phone. Tile refresh is limited by the system to roughly one update per 20 minutes when not visible, so it renders day resolution only.

**v1 ships a tile only.** Complications are expected in a later phase — they multiply the surface area (several families, each with its own layout and refresh characteristics) for an incremental gain over a tile that is already glanceable.

### 9.7 Shared events on widgets

Shared events **are** included in the widget payload, flagged `"shared": true` so native code can render an ownership marker.

The refresh question has a reassuring answer. Because the payload carries an **absolute target** and never a precomputed count (§9.2), a shared event's countdown stays correct indefinitely without any refresh. Staleness only becomes visible if the *owner changes the date or title* — everything else the widget derives locally.

So the payload is rewritten when:

1. A push-triggered background pull lands a change (§6.6)
2. The app foregrounds and pulls
3. The local midnight rollover fires (§7.5)

Given path 1 is best-effort, the worst realistic case is that a member's widget shows a superseded date until the app is next opened. That is acceptable and self-correcting. It would *not* be acceptable if we cached day counts — another reason §9.2's rule is absolute.

Shared events are capped at 5 of the 20 payload slots, so a user in many shares cannot crowd their own events off their widget.

---

## 10. Native Integration: Live Activity

### 10.1 Budget

ActivityKit Live Activities remain active for up to **8 hours**, after which the system ends them; the Lock Screen presentation persists up to 4 hours more. A "final 24 hours" Live Activity is therefore not achievable as a single activity.

**Design consequence:** start the Live Activity at **T-8h**, not T-24h. Document this in the UI as "live countdown in the final hours" rather than promising a day.

### 10.2 Implementation

`live_activities` handles the Dart→ActivityKit channel. The activity's `ContentState` carries only the target instant and display config; the SwiftUI view uses `Text(timerInterval:)` so the countdown ticks without any push updates or background execution.

Lifecycle:

- **Start:** scheduled locally when an event enters the T-8h window, triggered from the notification scheduling pass (§8.3)
- **Update:** only if the underlying event is edited
- **End:** at the event instant, with `.dismissalPolicy: .after(instant + 1h)`

No push notifications are required, which avoids a per-activity APNs token dance for a feature that does not need it.

### 10.3 Android equivalent

An ongoing notification with `setUsesChronometer(true)` and `setChronometerCountDown(true)`, which the system ticks natively. Posted to a low-importance channel so it is silent, and dismissible by the user. On Android 14+ this uses a regular ongoing notification rather than a foreground service — a countdown does not justify a foreground service and would likely be rejected under the foreground service type policy.

---

## 11. Backend (Supabase + the API)

### 11.1 Auth

**Anonymous sign-in on first launch.** Free users never see a signup wall — they get a Supabase anonymous session immediately, which gives every device a stable `uid` for feedback tickets and analytics without collecting anything.

Upgrade paths, offered only when the user reaches for a feature that needs an account (sync, sharing):

- Sign in with Apple (mandatory on iOS if any third-party sign-in is offered)
- Google Sign-In
- Email magic link

Linking an anonymous session to a permanent identity preserves the `uid`, so local data and existing tickets carry over.

### 11.2 Schema and RLS

> **Superseded as the enforcement point** by `backend-design.md` §8.3–8.4.
> Entitlement and authorization are enforced by the API's guards; RLS stays
> enabled as defence-in-depth behind them, so a missing `WHERE owner_id` becomes
> an empty result rather than a cross-tenant leak. The policies below are still
> the ones in the schema, and the client still never holds service-role access.

Every table has row-level security enabled. There are no exceptions and no service-role access from the client.

Abridged from `supabase/migrations/…090200_events_and_tags.sql` and `…090300_shares.sql`:

```sql
-- Owner reads. Note the (select …) wrapper: it makes the planner treat this as
-- a stable initplan rather than re-evaluating per row.
create policy events_owner_select on public.events
  for select using ((select auth.uid()) = owner_id);

-- Sync is premium: writes require an active entitlement.
create policy events_owner_insert on public.events
  for insert with check (
    (select auth.uid()) = owner_id
    and public.has_premium((select auth.uid()))
  );

create policy events_owner_update on public.events
  for update using (
    (select auth.uid()) = owner_id
    and public.has_premium((select auth.uid()))
  )
  with check ((select auth.uid()) = owner_id);

-- Deliberately NO delete policy. Deletion is a soft delete through the update
-- path so tombstones can propagate (§6.3); hard deletes happen only in
-- purge_tombstones().

-- Shared events: members may read, never write.
create policy events_shared_select on public.events
  for select using (
    share_id is not null
    and exists (
      select 1
      from public.share_members m
      join public.shares s on s.id = m.share_id
      where m.share_id = events.share_id
        and m.user_id  = (select auth.uid())
        and s.revoked_at is null
    )
  );
```

That last `revoked_at is null` is load-bearing in a way worth flagging: it is
what makes a revoked event disappear from the member's delta, and therefore why
revocation has to be communicated explicitly rather than inferred (§12.4).

`has_premium(uuid)` is a `security definer` function reading the `subscriptions` table (§13.1).

**Entitlement is enforced server-side, never in the client** — but the primary
gate is now the API's `EntitlementGuard`, not this policy. The distinction
matters when reading these policies: the API serves user requests on a
connection that is *subject* to RLS, passing the caller's identity through per
transaction, so both layers apply. A handful of operations the policies
deliberately do not permit — inserting a `share_members` row on join, writing
`subscriptions` from the billing webhook, the push ledger, minting a signed
upload URL — run on a separate elevated connection with explicit ownership
checks in application code. `backend-design.md` §8.4.2 enumerates them, and that
list is meant to stay short.

Client-side gating controls what the UI offers, and works offline. It is not a
security boundary.

### 11.3 Edge Functions — superseded, none are deployed

> **There are no Edge Functions.** Every one of them became either an API
> endpoint or a `pg_cron` job. This table is kept as the migration map, because
> the client still contains calls to three of them.

| Was | Is now | Client work |
|---|---|---|
| `revenuecat-webhook` | `POST /v1/webhooks/revenuecat` | None — server-to-server |
| `create-share` | `POST /v1/shares` | `ShareRemoteService` calls an Edge Function today; repoint it |
| `join-share` | `POST /v1/shares/join` | Same |
| `submit-feedback` | `POST /v1/feedback` | `FeedbackRemoteService`; repoint it |
| `notify-share-members` | In-request fan-out in the API (§6.6) | None. **Do not configure the database webhook** |
| `purge-tombstones` | `pg_cron`, in Postgres | None |

Two consequences worth being explicit about:

- **Sharing and feedback do not work at runtime yet.** They compile and are
  wired, but they call functions that will never be deployed. That is a client
  change waiting on the API, not a missing deployment.
- **Join codes are minted by the API**, with a CSPRNG over the 31-symbol
  alphabet of §12.3. The `generate_join_code()` helper was removed from the
  schema because it used `random()`.

Scheduling lives in `pg_cron` rather than in the API, so maintenance does not
depend on the deployment target running a persistent process
(`backend-design.md` §13.1).

### 11.4 Storage

One bucket, `feedback-attachments`, private. Screenshots are capped at 2MB and auto-deleted 180 days after ticket resolution.

**Uploads go through a signed URL minted by the API** rather than the client
uploading with its own session (`backend-design.md` §11.4). The client asks for a
URL, uploads directly to it, then submits the returned path with the ticket; the
API verifies the path's first segment is the caller's own user id before
accepting it, which is what stops a user attaching someone else's screenshot to
their ticket. Admin console access remains signed-URL only.

---

## 12. Shared Countdowns

### 12.1 Flow

```mermaid
sequenceDiagram
    participant A as Owner (app)
    participant API as NestJS API
    participant PG as Postgres
    participant W as Web (Next.js)
    participant B as Joiner (app)

    A->>API: POST /v1/shares { event_id }
    API->>API: verify premium entitlement
    API->>PG: insert shares(join_code)
    API-->>A: https://sooner.app/c/ABC234
    A->>B: share link (iMessage / WhatsApp / Stories)
    B->>W: open link
    alt app installed
        W-->>B: universal link → app opens
        B->>API: POST /v1/shares/join { join_code }
        API->>PG: insert share_members
        PG-->>B: realtime subscription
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
attempts per user per hour, and that limit is now the only thing in front of
enumeration, since the rate-limited Edge Function it replaced is gone.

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
delta, which is indistinguishable from "unchanged". The removal is therefore
delivered explicitly, in the pull response's `removed_event_ids`; the client
deletes the event locally and rewrites the widget payload. Without that the
countdown stays on the member's home screen forever
(`backend-design.md` §10.4.1).

---

## 13. Monetization Integrations

### 13.1 RevenueCat

**Entitlement:** a single identifier, `premium`, granted by any of the three products.

| Product | Store identifier | Type |
|---|---|---|
| Monthly | `sooner_premium_monthly` | Auto-renewing, $2.99 |
| Annual | `sooner_premium_annual` | Auto-renewing, $14.99, 7-day trial |
| Lifetime | `sooner_premium_lifetime` | Non-consuming, $29.99 |

Integration notes:

- `Purchases.logIn(supabaseUid)` on session start so RevenueCat's app user ID matches our `uid`. Without this, entitlement cannot be reconciled server-side.
- The client reads entitlement from the RevenueCat SDK cache for **UI gating** (instant, works offline).
- The **webhook** is the source of truth for the `subscriptions` table, which is what RLS consults. Signature verified against the RevenueCat auth header; unverified payloads are rejected and logged.
- Paywall offerings are configured remotely in RevenueCat so pricing and layout experiments do not require an app release.
- Restore purchases must be reachable without an account, per App Store guideline 3.1.1.

### 13.2 AdMob

`google_mobile_ads`, free tier only. The ad SDK is **not initialised at all** for entitled users — no initialisation, no requests, no data collection.

| Placement | Format | Rule |
|---|---|---|
| Event list | Native, inline | Every ~6 rows, never in the first screenful |
| Style unlock | Rewarded video | User-initiated only |
| Session | Interstitial | Max 1 per session, on return to list, never after the first session of the day |

**Absolute prohibition:** no ad may appear in, interrupt, or follow the create/edit/save flow. This is the top-cited complaint against every Android competitor in the category and is a release-blocking bug, not a tuning parameter.

**Consent, in strict order:**

1. UMP `ConsentInformation.requestConsentInfoUpdate()` → present the consent form where required (EEA, UK, and increasingly elsewhere)
2. **Then** iOS App Tracking Transparency prompt
3. **Then** initialise the ads SDK

Initialising before consent resolves is a policy violation. ATT must follow UMP, not precede it.

Google Play Data Safety and the App Store privacy nutrition label must both be updated in the same release as any change to ad SDK configuration.

---

## 14. Feedback and Diagnostics

### 14.1 Why this is engineering, not support

Our two highest-severity risks — silent widget/notification failure on Android OEMs, and ads dragging the rating below 4.6 — are both invisible without user reports. A feedback path with auto-attached diagnostics converts "it doesn't work" into a debuggable ticket, and it is the only instrument we have for the OEM problem described in §9.5.

### 14.2 Ticket schema

```json
{
  "id": "uuid",
  "user_id": "uuid",
  "category": "widget_not_updating",
  "message": "free text, max 4000 chars",
  "email": "optional, user-supplied",
  "attachment_path": "feedback-attachments/...",
  "diagnostics": {
    "app_version": "1.0.3", "build": "412",
    "platform": "android", "os_version": "14",
    "device_model": "Xiaomi 23127PN0CG", "manufacturer": "Xiaomi",
    "locale": "es-ES", "time_zone": "Europe/Madrid",
    "notification_permission": "granted",
    "exact_alarm_permission": "denied",
    "battery_optimisation_exempt": false,
    "widgets_installed": 2,
    "event_count": 47,
    "premium": true,
    "last_sync_at": "2026-08-31T08:44:00Z",
    "last_sync_error": "timeout"
  },
  "status": "open",
  "created_at": "..."
}
```

**Diagnostics contain no PII.** No event titles, no notes, no email unless the user typed one, no advertising identifier. Counts and states only. The payload is shown to the user before submission — if we would be uncomfortable showing it, it does not belong in there.

### 14.3 The doctor flow

Runs *before* offering to file a ticket, and deflects the largest expected support category:

1. Check `POST_NOTIFICATIONS` / `UNAuthorizationStatus` → deep-link to settings if denied
2. Check exact alarm permission (Android 12+) → deep-link
3. Check battery optimisation exemption → deep-link, with vendor-specific instructions for MIUI, One UI, EMUI, ColorOS
4. Check widget payload freshness — if `written_at` is stale, force a rewrite
5. Fire a test notification 10 seconds out and ask the user whether it arrived

Only if the user is still stuck does the flow offer to submit a ticket, pre-filled with everything the doctor learned.

### 14.4 Smart review prompt

Ask in-app first: "How's Sooner working for you?" Positive responses route to `SKStoreReviewController` / Play In-App Review. Negative responses route to the feedback form instead. Gated on ≥ 3 sessions and ≥ 1 event created, at most once per 120 days.

---

## 15. Admin Console (Next.js)

**Internal only.** Not a product surface, never exposed to end users.

| Aspect | Choice |
|---|---|
| Framework | Next.js App Router, TypeScript |
| Data access | `@supabase/supabase-js` — anon key + RLS in Server Components; service role **never** reaches the browser |
| Auth | Supabase Auth restricted to a `staff` claim, checked in middleware |
| Charts | Recharts |
| Hosting | Vercel |

### 15.1 Views

- **Feedback inbox** — filter by category, status, platform, app version, locale; diagnostics and screenshot inline; status workflow; email reply via Resend
- **Activation funnel** — install → first countdown → widget installed → paywall view → trial → paid
- **Retention cohorts** — D1/D7/D30 by install week
- **Revenue** — MRR, churn, trial conversion from RevenueCat webhooks; ARPDAU from the AdMob reporting API
- **Quality** — crash rate and feedback volume **by app version**, which is the view that tells us whether a release regressed widgets or notifications

### 15.2 Analytics pipeline

v1 uses a Supabase `analytics_events` table written directly from the client, with Postgres materialised views refreshed hourly for the dashboards.

This is deliberately the simple option, and it has a known ceiling. Building a dedicated pipeline now would be premature for a pre-launch product with no users — but the threshold is agreed **in advance** so the migration is planned rather than forced.

**Migration triggers — any one of these, checked monthly in the admin quality view:**

| Signal | Threshold |
|---|---|
| `analytics_events` volume | > 5M rows/month |
| Materialised view refresh duration | > 60s |
| Analytics table storage | > 20 GB |
| Supabase compute at refresh time | Sustained > 70% |

On trigger, migrate to a dedicated pipeline (PostHog or BigQuery export) with a one-release overlap period writing to both. Retention on the Postgres side drops to 90 days once the export is authoritative.

---

## 16. Security and Privacy

| Area | Control |
|---|---|
| Data at rest (device) | SQLite via Drift; OS-level encryption. No separate app-level encryption in v1 — countdown dates are not credentials |
| Data in transit | TLS 1.2+ throughout; certificate pinning **not** used (it breaks more releases than it prevents attacks for this threat model) |
| Secrets | No API secrets in the client. RevenueCat and Supabase publishable keys only. The Postgres service role reaches only the API's elevated connection and Vercel server env (`backend-design.md` §8.4.2) |
| Authorization | Postgres RLS is the enforcement point. Client checks are UI affordances |
| PII | Email only if volunteered. No contacts, no location, no advertising ID beyond what AdMob requires post-consent |
| GDPR / CCPA | In-app export (JSON) and account deletion, the latter cascading through Postgres FKs and Storage |
| Store compliance | App Store privacy labels and Play Data Safety regenerated whenever an SDK or data flow changes |
| Children | Not directed at children; no COPPA-specific handling. Age gate not required at our content rating |

---

## 17. Localisation

Six launch locales: **EN, ES, PT-BR, DE, FR, JA.**

- Flutter `intl` with ARB files; `flutter gen-l10n` in CI
- **Never concatenate translated strings.** "3" + "days left" breaks in every inflected language. Use ICU plurals and placeholders throughout: `{count, plural, =0{Today} one{# day left} other{# days left}}`
- Japanese has no plural forms; German compounds run long. Every countdown string needs a pseudo-localisation pass at 1.4× length to catch overflow before it reaches a translator
- Dates and numbers via `DateFormat.yMMMMEEEEd(locale)` — never hand-formatted
- The widget payload carries `locale` so native code formats consistently with the app (§9.2)
- Store listings localised for all six

---

## 18. Environments and Release

| Environment | Supabase | API | Purpose |
|---|---|---|---|
| `dev` | Local Supabase CLI | Local `start:dev` | Day-to-day development |
| `staging` | Hosted project | Hosted | TestFlight / Play internal, sandbox RevenueCat |
| `prod` | Hosted project | Hosted | Live |

Flutter flavours (`dev`, `staging`, `prod`) carry the Supabase URL, the API base URL, the RevenueCat key and the AdMob app ID via `--dart-define-from-file`. **No secrets are committed.**

### 18.1 CI/CD

GitHub Actions:

- **On PR:** analyze, format check, unit + widget tests, build both platforms
- **On merge to `main`:** build, sign via Fastlane match, upload to TestFlight and Play internal track
- **Supabase migrations:** applied via `supabase db push` in a gated job requiring manual approval for prod. Note they have **never been executed** against a live Postgres — see `supabase/migrations/README.md`; expect to fix things on the first `db reset`
- **Admin console:** Vercel preview per PR, production on merge

### 18.2 Native module builds

The iOS widget and Live Activity extensions are separate Xcode targets in `ios/`, sharing an App Group (`group.app.sooner`). The Android Glance widget and Wear tile live in the Android module. All four are versioned **in lockstep with the Flutter app** — a payload schema change (§9.2) requires shipping app and extensions together, which is why the payload is versioned.

---

## 19. Testing Strategy

| Layer | Coverage |
|---|---|
| Unit | Countdown arithmetic, recurrence expansion, working-days, conflict merge. **Target: 100% of `core/time` and `core/sync`.** These are pure functions with high bug cost. The merge's atomic groups (§6.4) need explicit coverage: a mixed time shape is a row the database rejects, and the local Drift schema has no equivalent constraint to catch it |
| Golden | Event list and detail rendering across all six locales, light and dark |
| Integration | Sync round-trip against the API and a local Supabase stack, including offline-edit-on-two-devices convergence. Fixtures for the delta-pull and batch-upsert shapes are shared with the backend repository as contract tests (`backend-design.md` §18) |
| Native | XCTest for widget timeline generation; instrumented tests for Glance state |
| Manual matrix | Xiaomi, Samsung, Pixel, plus iPhone with StandBy — for widget, alarm and battery behaviour that cannot be automated |

**Time-dependent tests inject a fake `Clock` (§3.3).** Any test that reads the real system clock will pass in CI and fail in production somewhere across the date line.

---

## 20. Observability

- **Crashes:** Sentry for Flutter, with native symbol upload for both platforms
- **Structured logging:** local ring buffer, attached to feedback tickets on request — never auto-uploaded
- **Sync health:** outbox depth and failure rate reported as analytics events; surfaced in the admin quality view
- **Widget health:** the app records widget payload write success and whether widgets are installed; a rise in "widget installed but stale" is the early signal for an OEM regression

---

## 21. Resolved Technical Decisions

| # | Question | Decision | Specified in |
|---|---|---|---|
| 1 | Push-triggered sync | **Add push.** FCM for both platforms, silent content-free wake signal, foreground pull remains the correctness guarantee | §6.6 |
| 2 | Holiday calendars | **Build our own, later phase.** Weekday-only counting in v1; versioned dataset synced to clients when built | §7.4 |
| 3 | Calendar auto-import | **Ship it, with automatic ongoing import.** `device_calendar` on iOS, native platform channel on Android | §22 |
| 4 | Analytics ceiling | **Supabase-native for now**, with four concrete migration triggers agreed in advance | §15.2 |
| 5 | Wear OS scope | **Tile only in v1.** Complications in a later phase | §9.6 |
| 6 | Shared events on widgets | **Yes, included and flagged.** Absolute targets mean no refresh is needed for correctness; push accelerates edit propagation | §9.7, §12.4 |

| 7 | Backend topology | **A NestJS API owns every write and the delta-pull**; Supabase keeps Auth, Storage, Realtime and `pg_cron`. Supersedes §6.3–6.4, §11.2 and §11.3 | `backend-design.md` |
| 8 | Where the conflict merge runs | **Server-side, authoritatively**, inside a transaction. The client keeps its implementation for local reconciliation and as defence-in-depth; the two share one specification (§6.4) | §6.4, `backend-design.md` §7 |

### Newly open

- **Holiday dataset scope** — which countries in the first cut, and who owns annual curation? (Blocking only for the later phase that builds it.)
- **Tag sync** — tags and tag assignments are local-only, so a premium user's tags do not follow them between devices. Closing it needs a merge rule for the `(owner_id, name)` uniqueness collision two offline devices can create (`backend-design.md` §6.6, open question 9).

*Resolved since v1.1, in `backend-design.md`: the delta-pull cursor is an opaque
composite rather than a bare `updated_at` (§6.3); the join-code alphabet is 31
symbols, not 32 (§12.3); the free-tier tag cap is a client rule, since free users
never write to `tags` (§4.2).*

*Resolved since v1.1: calendar import conflict policy — **orphan, do not delete** (§22.5), confirmed.*

---

## 22. Calendar Auto-Import (v1.1)

A premium feature: connect a calendar, and matching events become countdowns automatically and on an ongoing basis.

### 22.1 Platform access

| | iOS | Android |
|---|---|---|
| API | EventKit | `CalendarContract` ContentProvider |
| Package | `device_calendar` | **Custom platform channel** |
| Permission | `NSCalendarsFullAccessUsageDescription` (iOS 17+ splits full vs. write-only; we need **full**) | `READ_CALENDAR` |

**Why the split.** `device_calendar` wraps EventKit competently, and iOS's permission model is the fiddly part it handles well. On Android the package is rough, while `CalendarContract` is a plain ContentProvider query — roughly 200 lines of Kotlin against a stable API. Fighting the package there costs more than replacing it.

*This implementation split is the recommendation, not a stakeholder decision — flag it if you would rather standardise on one route.*

### 22.2 Import rules

```sql
create table public.calendar_import_rules (
  id           uuid primary key,
  owner_id     uuid not null,
  calendar_id  text not null,      -- platform calendar identifier
  title_filter text,               -- optional substring / keyword match
  tag_id       uuid,               -- auto-tag imported events
  enabled      boolean not null default true,
  created_at   timestamptz not null default now()
);
```

The user picks calendars and optionally a keyword filter, and every match becomes a countdown. Imported events are auto-tagged so they are trivially bulk-managed or removed.

### 22.3 Deduplication

`events` gains `source_calendar_id` and `source_event_id`, with a unique index on `(owner_id, source_calendar_id, source_event_id)`. Re-running an import is idempotent — this is what makes "automatic and ongoing" safe.

### 22.4 Ongoing sync

- **iOS:** `BGAppRefreshTask`, opportunistic — plus a foreground pass on every app open
- **Android:** `WorkManager` periodic, 6-hour interval (the 15-minute floor is far more than this needs)
- Scope: future events only, within a 24-month horizon, capped at 200 imported events per rule

### 22.5 Change handling

| Source change | Behaviour |
|---|---|
| Event date moved | Update the countdown, reschedule notifications |
| Event title changed | Update, unless the user has edited the title locally — local edits win |
| Event deleted from calendar | **Orphan, do not delete** (confirmed). Detach the source link and flag it in the UI |

The last row is deliberate. Calendar sync glitches, revoked account access, and a device temporarily losing a calendar are all common, and all look identical to a deletion. Auto-deleting on that signal would silently destroy countdowns a user may have been keeping for months. Orphaning is recoverable; deletion is not.

---
## 23. Glossary

| Term | Meaning |
|---|---|
| **Floating date** | A date with no timezone. "25 December" is the same day everywhere |
| **Absolute instant** | A specific point in universal time, rendered differently per zone |
| **Entitlement** | RevenueCat's term for a granted capability (`premium`), decoupled from which product granted it |
| **Outbox** | Local queue of mutations pending upload |
| **Tombstone** | A soft-deleted row retained so the deletion can propagate |
| **Payload** | The JSON contract between Dart and native widget code (§9.2) |
| **Doctor** | The self-diagnosis flow that checks permissions before offering support (§14.3) |
| **Silent push** | A content-free notification that wakes the app to pull data; never user-visible (§6.6) |
| **Orphaned event** | An imported countdown whose source calendar event has disappeared; kept, not deleted (§22.5) |
