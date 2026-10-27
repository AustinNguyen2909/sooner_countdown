# Technical & Integration Design: client architecture

> Split out of [`technical-design.md`](../technical-design.md) on 2026-10-27, content unchanged. `§` numbers are technical-design.md's numbering; its index maps every `§` to a file.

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
