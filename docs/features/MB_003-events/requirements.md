# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 4. EV — Event Management

> **As any user, I want to create and manage countdowns for the dates that matter to me, so that I can see how long is left at a glance.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-EV-01 | Create an unlimited number of events | M | Both | 1.0 | §4.1 |
| FR-EV-02 | An event has a title (1–120 chars, required) | M | Both | 1.0 | §4.1 |
| FR-EV-03 | An event has a single emoji, defaulting to one inferred from the title | M | Both | 1.0 | §4.1 |
| FR-EV-04 | An event has a background colour from a basic palette (Free) or the full palette with gradients (Premium) | M | Both | 1.0 | §6.1 BA |
| FR-EV-05 | An event is either **all-day** (a floating calendar date) or **timed** (a specific instant with a timezone) | M | Both | 1.0 | §4.3 |
| FR-EV-06 | An event may carry free-text notes | M | Both | 1.0 | §4.1 |
| FR-EV-07 | Edit any field of an existing event | M | Both | 1.0 | §5.2 |
| FR-EV-08 | Delete an event, with undo available for 5 seconds | M | Both | 1.0 | §5.2 |
| FR-EV-09 | Events with a past date count **up** rather than down, and appear in a separate Past section | M | Both | 1.0 | §7.2 |
| FR-EV-10 | An event may repeat daily, weekly, monthly or yearly, with an interval | M | Both | 1.0 | §7.3 |
| FR-EV-11 | An event may be pinned, which prioritises it for widget display | S | Both | 1.0 | §9.2 |
| FR-EV-12 | An event may be marked to count only working days, with a configurable workweek | M | Premium | 1.0 | §7.4 |
| FR-EV-13 | Duplicate an existing event | C | Both | 1.0 | — |
| FR-EV-14 | Public holidays are excluded from working-day counts | W | Premium | — | §7.4 |

### Acceptance criteria

**AC-EV-05a — all-day events do not move across timezones**
```gherkin
Given an all-day event "Christmas" on 25 December 2026
  And the device timezone is Asia/Ho_Chi_Minh
 When the device timezone changes to America/Los_Angeles
 Then the event still shows 25 December 2026
  And the day count is recomputed against the new local midnight
```

**AC-EV-05b — timed events are absolute**
```gherkin
Given a timed event "Flight" at 2026-07-19 14:35 in Europe/London
 When the device timezone changes to Asia/Tokyo
 Then the event displays 22:35 local time on 19 July 2026
  And the original time and zone remain visible on the detail screen
```

**AC-EV-09 — count-up**
```gherkin
Given an event dated 3 days ago
 When the user views the list
 Then the event appears under "Past" showing "3 days ago"
```

**AC-EV-10 — recurrence edge cases**
```gherkin
Given a yearly event on 29 February
 When the next occurrence falls in a non-leap year
 Then it occurs on 28 February

Given a monthly event on the 31st
 When the next occurrence falls in a 30-day month
 Then it occurs on the last day of that month
```

**AC-EV-12 — working days**
```gherkin
Given an event 10 calendar days away with workweek Mon–Fri
  And today is Monday
 When the user views the countdown
 Then it shows 8 working days
```
