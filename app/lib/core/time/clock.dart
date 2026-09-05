import 'package:timezone/timezone.dart' as tz;

/// The single source of "now" for the entire application.
///
/// Nothing outside this file may call [DateTime.now]. Countdown correctness
/// across DST boundaries, leap years and timezone changes is untestable if the
/// code reads the system clock directly (technical-design.md §3.3).
abstract interface class Clock {
  /// The current instant, always in UTC.
  DateTime nowUtc();

  /// The device's current IANA zone.
  tz.Location deviceTimeZone();
}

/// Reads the real system clock. The only implementation used in production.
final class SystemClock implements Clock {
  SystemClock(this._zone);

  tz.Location _zone;

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  tz.Location deviceTimeZone() => _zone;

  /// Called when the platform reports a timezone change (§7.1).
  void updateZone(tz.Location zone) => _zone = zone;
}

/// A clock that stands still until moved. For tests only.
final class FakeClock implements Clock {
  FakeClock({required DateTime nowUtc, required tz.Location zone})
    : assert(nowUtc.isUtc, 'FakeClock must be seeded with a UTC instant'),
      _now = nowUtc,
      _zone = zone;

  DateTime _now;
  tz.Location _zone;

  @override
  DateTime nowUtc() => _now;

  @override
  tz.Location deviceTimeZone() => _zone;

  void advance(Duration by) => _now = _now.add(by);
  void setNowUtc(DateTime instant) {
    assert(instant.isUtc);
    _now = instant;
  }

  void travelTo(tz.Location zone) => _zone = zone;
}

/// Convenience view of the clock in the device's zone.
extension ClockLocalTime on Clock {
  /// The current wall-clock time on the device.
  tz.TZDateTime nowLocal() => tz.TZDateTime.from(nowUtc(), deviceTimeZone());

  /// Midnight that began the current local day.
  ///
  /// Every all-day countdown is measured from here, never from "now minus
  /// 24 hours" (§7.2).
  tz.TZDateTime localMidnightToday() {
    final now = nowLocal();
    return tz.TZDateTime(deviceTimeZone(), now.year, now.month, now.day);
  }

  /// The next local midnight — the instant at which every countdown changes
  /// and the rollover work of §7.5 must run.
  tz.TZDateTime nextLocalMidnight() {
    final today = localMidnightToday();
    // Adding 24h then normalising to midnight survives DST transitions, where
    // a local day may be 23 or 25 hours long.
    final tomorrowish = today.add(const Duration(hours: 26));
    return tz.TZDateTime(
      deviceTimeZone(),
      tomorrowish.year,
      tomorrowish.month,
      tomorrowish.day,
    );
  }
}
