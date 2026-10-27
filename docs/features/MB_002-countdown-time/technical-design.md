# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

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
