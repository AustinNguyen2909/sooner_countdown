import 'package:timezone/timezone.dart' as tz;

import 'clock.dart';
import 'working_days.dart';

/// Whether a countdown is running toward an event or up from a past one.
enum CountdownDirection { future, today, past }

/// A derived countdown value. Never persisted — storing it guarantees
/// staleness at midnight (technical-design.md §5.1).
final class Countdown {
  const Countdown({
    required this.direction,
    required this.days,
    required this.remainder,
  });

  final CountdownDirection direction;

  /// Whole calendar days between now and the target. Always non-negative;
  /// read [direction] for the sign.
  final int days;

  /// Sub-day remainder for timed events. [Duration.zero] for all-day events.
  final Duration remainder;

  bool get isToday => direction == CountdownDirection.today;
}

/// Calendar-day arithmetic for countdowns.
///
/// The naive `target.difference(now).inDays` is wrong twice over: it truncates
/// toward zero, so an event 0.9 days away reads "0 days", and it counts elapsed
/// 24-hour periods rather than calendar days, so it is off by one across every
/// DST transition (§7.2).
final class CountdownCalculator {
  const CountdownCalculator(this._clock);

  final Clock _clock;

  /// Days remaining for an all-day, floating-date event (§4.3).
  ///
  /// Measured against the device's *current* local midnight, so Christmas does
  /// not move when the user flies to London.
  Countdown forAllDay(DateTime localDate, {WorkweekMask? workweek}) {
    final zone = _clock.deviceTimeZone();
    final today = _clock.localMidnightToday();
    final target = tz.TZDateTime(
      zone,
      localDate.year,
      localDate.month,
      localDate.day,
    );

    final calendarDays = _calendarDaysBetween(today, target);
    if (calendarDays == 0) {
      return const Countdown(
        direction: CountdownDirection.today,
        days: 0,
        remainder: Duration.zero,
      );
    }

    final days = workweek == null
        ? calendarDays.abs()
        : countWorkingDays(from: today, to: target, workweek: workweek).abs();

    return Countdown(
      direction: calendarDays > 0
          ? CountdownDirection.future
          : CountdownDirection.past,
      days: days,
      remainder: Duration.zero,
    );
  }

  /// Countdown to an absolute instant (§4.3).
  ///
  /// The day component is still counted in calendar days so that the headline
  /// number agrees with the one an all-day event on the same date would show.
  Countdown forInstant(DateTime instantUtc, {WorkweekMask? workweek}) {
    assert(instantUtc.isUtc, 'timed events are stored as UTC instants');
    final zone = _clock.deviceTimeZone();
    final now = _clock.nowLocal();
    final target = tz.TZDateTime.from(instantUtc, zone);

    final today = _clock.localMidnightToday();
    final targetMidnight = tz.TZDateTime(
      zone,
      target.year,
      target.month,
      target.day,
    );
    final calendarDays = _calendarDaysBetween(today, targetMidnight);

    final remainder = target.difference(now).abs();

    if (calendarDays == 0) {
      return Countdown(
        direction: target.isBefore(now)
            ? CountdownDirection.past
            : CountdownDirection.today,
        days: 0,
        remainder: remainder,
      );
    }

    final days = workweek == null
        ? calendarDays.abs()
        : countWorkingDays(
            from: today,
            to: targetMidnight,
            workweek: workweek,
          ).abs();

    return Countdown(
      direction: calendarDays > 0
          ? CountdownDirection.future
          : CountdownDirection.past,
      days: days,
      remainder: remainder,
    );
  }
}

/// Signed number of calendar days between two local midnights.
///
/// Both arguments must already be normalised to midnight. Uses a noon-anchored
/// difference so a 23- or 25-hour DST day still counts as exactly one day.
int _calendarDaysBetween(tz.TZDateTime fromMidnight, tz.TZDateTime toMidnight) {
  final from = DateTime.utc(
    fromMidnight.year,
    fromMidnight.month,
    fromMidnight.day,
    12,
  );
  final to = DateTime.utc(
    toMidnight.year,
    toMidnight.month,
    toMidnight.day,
    12,
  );
  return to.difference(from).inDays;
}
