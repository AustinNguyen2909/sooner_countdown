import 'package:sooner/core/time/clock.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Call once per test file before building a [FakeClock].
void initTestTimeZones() => tz_data.initializeTimeZones();

/// A clock parked at a known local wall-clock time in [zoneName].
FakeClock clockAt(String zoneName, DateTime localWallClock) {
  final zone = tz.getLocation(zoneName);
  final local = tz.TZDateTime(
    zone,
    localWallClock.year,
    localWallClock.month,
    localWallClock.day,
    localWallClock.hour,
    localWallClock.minute,
  );
  return FakeClock(nowUtc: local.toUtc(), zone: zone);
}
