# Technical & Integration Design: data model

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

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
