# Requirements Specification: excerpt

> Split out of [`requirements.md`](../../requirements.md) on 2026-10-27, content unchanged. `§` numbers are requirements.md's numbering; its index maps every `§` to a file.

## 7. NOT — Notifications and Reminders

> **As any user, I want to be reminded before the date arrives, because a countdown I forget to look at has failed.**

| ID | Requirement | Pri | Tier | Rel | Design |
|---|---|---|---|---|---|
| FR-NOT-01 | Receive a notification at the event time | M | Both | 1.0 | §8.1 |
| FR-NOT-02 | Optionally receive reminders 1 day and 1 week before | M | Both | 1.0 | §8.2 |
| FR-NOT-03 | Set a custom reminder offset | M | Premium | 1.0 | §8.2 |
| FR-NOT-04 | Notification permission is requested at the first reminder-setting action, never at launch | M | Both | 1.0 | §8.1 |
| FR-NOT-05 | Reminders fire correctly after a device reboot | M | Both | 1.0 | §8.1 |
| FR-NOT-06 | Reminders fire at the intended local time after a timezone change | M | Both | 1.0 | §7.1 |
| FR-NOT-07 | When the configured reminder set exceeds the platform scheduling limit, Settings discloses which reminders are actually scheduled | M | Both | 1.0 | §8.3 |
| FR-NOT-08 | The scheduling window advances without the user opening the app | M | Both | 1.0 | §8.3 |

### Acceptance criteria

**AC-NOT-07 — honest disclosure at the platform limit**

This is the requirement that prevents our worst silent failure. iOS permits only 64 pending local notifications; a user with 40 events and 3 reminders each has configured 120.

```gherkin
Given an iOS user whose configured reminders exceed the 60-slot scheduling window
 When they open Settings > Notifications
 Then the app states how many reminders are scheduled and how far ahead coverage extends
  And it does not imply that all configured reminders will fire
```

**AC-NOT-08 — window advances unattended**
```gherkin
Given a user who has not opened the app for 30 days
  And whose reminders extend beyond the initial scheduling window
 When a sentinel notification at the window edge is delivered
 Then a background refresh reschedules the next window
  And upcoming reminders continue to fire
```

**AC-NOT-05 — reboot survival**
```gherkin
Given a scheduled reminder 2 days out
 When the device is rebooted
 Then the reminder still fires at the correct local time
```
