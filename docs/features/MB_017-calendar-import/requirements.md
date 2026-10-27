# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 18. CAL — Calendar Auto-Import (v1.1)

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-CAL-01 | Connect one or more device calendars | M | Premium | 1.1 | §22.1 |
| FR-CAL-02 | Filter imported events by calendar and optional keyword | M | Premium | 1.1 | §22.2 |
| FR-CAL-03 | Imported events are auto-tagged | M | Premium | 1.1 | §22.2 |
| FR-CAL-04 | Import runs automatically and on an ongoing basis | M | Premium | 1.1 | §22.4 |
| FR-CAL-05 | Re-running import is idempotent — no duplicates | M | Premium | 1.1 | §22.3 |
| FR-CAL-06 | Source date changes update the countdown and reschedule reminders | M | Premium | 1.1 | §22.5 |
| FR-CAL-07 | Locally edited titles are not overwritten by source changes | M | Premium | 1.1 | §22.5 |
| FR-CAL-08 | **A source event deleted from the calendar orphans the countdown; it is never auto-deleted** | M | Premium | 1.1 | §22.5 |
| FR-CAL-09 | Import is limited to future events within 24 months, capped at 200 per rule | M | Premium | 1.1 | §22.4 |

### Acceptance criteria

**AC-CAL-05 — idempotency is what makes automation safe**
```gherkin
Given a calendar with 20 matching events already imported
 When the import runs again
 Then no duplicate countdowns are created
```

**AC-CAL-08 — orphan, never delete**

Calendar sync glitches, revoked account access, and a temporarily unavailable calendar are indistinguishable from a genuine deletion. Auto-deleting on that signal would destroy countdowns a user may have kept for months.

```gherkin
Given an imported countdown whose source calendar event no longer exists
 When the import runs
 Then the countdown is retained
  And its source link is detached
  And it is flagged in the UI as no longer linked
  And the user is offered, but never forced, the option to delete it
```
