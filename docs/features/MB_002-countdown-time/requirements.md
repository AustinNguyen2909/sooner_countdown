# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 5. CD — Countdown Display and Time Semantics

> **As any user, I want the number I see to be correct, always, on every surface.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-CD-01 | The list shows each event's remaining whole days | M | Both | 1.0 | §7.2 |
| FR-CD-02 | The detail screen shows a coarse unit (months + days) and a fine unit (h:m:s) | M | Both | 1.0 | — |
| FR-CD-03 | The countdown display format is selectable: auto, days, months+days, full, h:m:s | M | Premium | 1.0 | §4.1 |
| FR-CD-04 | Counts update automatically at local midnight without the app being reopened | M | Both | 1.0 | §7.5 |
| FR-CD-05 | Counts remain correct across DST transitions, timezone changes and leap years | M | Both | 1.0 | §7.2 |
| FR-CD-06 | An event occurring today displays "Today", not "0 days" | M | Both | 1.0 | §17 |
| FR-CD-07 | An event occurring tomorrow displays "Tomorrow" | S | Both | 1.0 | §17 |

### Acceptance criteria

**AC-CD-04 — midnight rollover**
```gherkin
Given an event 5 days away
  And the app is open in the foreground at 23:59:58 local time
 When the clock passes local midnight
 Then within 2 seconds the count displays 4 days
  And no user interaction was required
```

**AC-CD-05a — DST does not shift the count**
```gherkin
Given an all-day event 10 days away
  And a DST transition occurs within those 10 days
 When the count is computed
 Then it shows 10 days, not 9 or 11
```

**AC-CD-05b — calendar days, not elapsed hours**
```gherkin
Given an all-day event tomorrow
  And the current local time is 23:00
 When the count is computed
 Then it shows 1 day, not 0
```
