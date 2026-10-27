# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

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
