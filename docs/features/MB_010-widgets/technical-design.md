# Technical & Integration Design: excerpt

> Split out of [`technical-design.md`](../../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file. Backend direction: see this folder's README and DECISIONS.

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
