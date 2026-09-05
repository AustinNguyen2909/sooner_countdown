import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:timezone/timezone.dart' as tz;

part 'recurrence.freezed.dart';
part 'recurrence.g.dart';

/// The constrained subset of RFC 5545 frequencies we support (§7.3).
enum RecurrenceFreq { daily, weekly, monthly, yearly }

/// A recurrence rule, stored as jsonb on the event row.
///
/// Deliberately unsupported in v1: `BYSETPOS`, `COUNT`, `UNTIL` and multi-value
/// `BYDAY`. They add substantial complexity for cases a countdown app does not
/// need (§7.3).
@freezed
abstract class Recurrence with _$Recurrence {
  const factory Recurrence({
    required RecurrenceFreq freq,
    @Default(1) int interval,

    /// Day of month, 1–31. Meaningful for `monthly` and `yearly`.
    int? byMonthDay,

    /// Month, 1–12. Meaningful for `yearly`.
    int? byMonth,

    /// Single weekday ([DateTime.monday] … [DateTime.sunday]) for `weekly`.
    int? byWeekday,
  }) = _Recurrence;

  factory Recurrence.fromJson(Map<String, dynamic> json) =>
      _$RecurrenceFromJson(json);
}

/// Expands a recurrence rule to the first occurrence at or after [from].
///
/// All arithmetic happens on the local calendar. Every edge case in the table
/// in §7.3 has a test in `test/core/time/recurrence_test.dart`; changing this
/// function without adding to that table is how the off-by-one-day bugs that
/// destroy ratings in this category get shipped.
final class RecurrenceExpander {
  const RecurrenceExpander();

  /// Next occurrence of [seed] under [rule], at or after [from].
  ///
  /// [seed] and [from] must be local dates (time components are preserved from
  /// [seed] so a timed event keeps its wall-clock time).
  DateTime nextOccurrence({
    required Recurrence rule,
    required DateTime seed,
    required DateTime from,
  }) {
    if (rule.interval < 1) {
      throw ArgumentError.value(rule.interval, 'interval', 'must be >= 1');
    }

    var candidate = seed;
    // Bounded so a malformed rule cannot spin forever.
    for (var i = 0; i < 4000 && candidate.isBefore(from); i++) {
      candidate = _step(rule, seed, candidate, i + 1);
    }
    return candidate;
  }

  /// All occurrences in `[from, until)`, ascending.
  Iterable<DateTime> occurrencesBetween({
    required Recurrence rule,
    required DateTime seed,
    required DateTime from,
    required DateTime until,
    int limit = 500,
  }) sync* {
    var next = nextOccurrence(rule: rule, seed: seed, from: from);
    var step = 0;
    while (next.isBefore(until) && step < limit) {
      yield next;
      step++;
      next = nextOccurrence(
        rule: rule,
        seed: seed,
        from: next.add(const Duration(days: 1)),
      );
    }
  }

  DateTime _step(Recurrence rule, DateTime seed, DateTime current, int n) {
    switch (rule.freq) {
      case RecurrenceFreq.daily:
        return _sameTime(seed, current.add(Duration(days: rule.interval)));

      case RecurrenceFreq.weekly:
        return _sameTime(seed, current.add(Duration(days: 7 * rule.interval)));

      case RecurrenceFreq.monthly:
        final day = rule.byMonthDay ?? seed.day;
        final month = seed.month + (n * rule.interval);
        return _clampedDate(
          year: seed.year + ((month - 1) ~/ 12),
          month: ((month - 1) % 12) + 1,
          day: day,
          timeOfDay: seed,
        );

      case RecurrenceFreq.yearly:
        final month = rule.byMonth ?? seed.month;
        final day = rule.byMonthDay ?? seed.day;
        return _clampedDate(
          year: seed.year + (n * rule.interval),
          month: month,
          day: day,
          timeOfDay: seed,
        );
    }
  }

  /// Builds a date, clamping [day] to the last day of the month.
  ///
  /// This is what makes "31st, monthly" land on 30 April and "29 Feb, yearly"
  /// land on 28 February in a non-leap year, rather than silently rolling into
  /// the following month the way `DateTime` normalisation would.
  DateTime _clampedDate({
    required int year,
    required int month,
    required int day,
    required DateTime timeOfDay,
  }) {
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(
      year,
      month,
      day > lastDay ? lastDay : day,
      timeOfDay.hour,
      timeOfDay.minute,
      timeOfDay.second,
    );
  }

  DateTime _sameTime(DateTime seed, DateTime date) => DateTime(
    date.year,
    date.month,
    date.day,
    seed.hour,
    seed.minute,
    seed.second,
  );
}

/// Resolves a local wall-clock time to an absolute instant, handling the two
/// DST cases that have no single correct answer (§7.3).
///
/// Spring-forward onto a time that does not exist clamps forward to the first
/// valid instant; fall-back onto an ambiguous time takes the first (earlier)
/// occurrence.
tz.TZDateTime resolveLocalWallClock(
  tz.Location zone,
  int year,
  int month,
  int day,
  int hour,
  int minute,
) {
  final naive = tz.TZDateTime(zone, year, month, day, hour, minute);

  // A skipped local time is normalised by the library into a different
  // wall-clock reading. Detect that and clamp to the first valid instant after
  // the gap rather than silently reporting a time the user never chose.
  if (naive.hour != hour || naive.minute != minute) {
    var probe = tz.TZDateTime(zone, year, month, day, hour, minute);
    for (
      var i = 0;
      i < 240 && (probe.hour != hour || probe.minute != minute);
      i++
    ) {
      probe = probe.add(const Duration(minutes: 1));
      if (probe.hour * 60 + probe.minute >= hour * 60 + minute) return probe;
    }
    return probe;
  }

  // Ambiguous (repeated) local times: step back an hour and forward again; if
  // that lands on the same wall clock we are in the repeated hour and the
  // earlier instant is the one we keep.
  final earlier = naive
      .subtract(const Duration(hours: 1))
      .add(const Duration(hours: 1));
  return earlier.isBefore(naive) ? earlier : naive;
}
