# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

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
