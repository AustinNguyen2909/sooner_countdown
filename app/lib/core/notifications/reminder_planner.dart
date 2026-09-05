import 'package:timezone/timezone.dart' as tz;

import '../../features/events/domain/event.dart';
import '../time/clock.dart';
import '../time/recurrence.dart';
import 'reminder_instant.dart';

/// Expands events into the reminder instants they want (§8.2).
///
/// Each offset expands to one scheduled notification per upcoming occurrence,
/// bounded by a horizon so a daily recurring event does not generate thousands
/// of candidates the window would only throw away.
final class ReminderPlanner {
  const ReminderPlanner({
    required Clock clock,
    RecurrenceExpander expander = const RecurrenceExpander(),
    Duration horizon = const Duration(days: 400),
    int maxOccurrencesPerEvent = 12,
  }) : _clock = clock,
       _expander = expander,
       _horizon = horizon,
       _maxOccurrences = maxOccurrencesPerEvent;

  final Clock _clock;
  final RecurrenceExpander _expander;
  final Duration _horizon;
  final int _maxOccurrences;

  List<ReminderInstant> plan(Iterable<Event> events) {
    final now = _clock.nowUtc();
    final until = now.add(_horizon);
    final instants = <ReminderInstant>[];

    for (final event in events) {
      if (event.isDeleted || event.reminders.isEmpty) continue;

      final occurrences = _occurrencesOf(event, now: now, until: until);
      for (var index = 0; index < occurrences.length; index++) {
        for (final reminder in event.reminders) {
          final instant = occurrences[index].subtract(reminder.leadTime);
          if (!instant.isAfter(now) || instant.isAfter(until)) continue;

          instants.add(
            ReminderInstant(
              eventId: event.id,
              eventTitle: event.title,
              kind: reminder.kind,
              instantUtc: instant,
              occurrence: index,
            ),
          );
        }
      }
    }

    return instants..sort();
  }

  /// Upcoming occurrence instants, in UTC.
  ///
  /// All-day events fire at 09:00 local rather than midnight — a reminder that
  /// arrives while the user is asleep is a reminder they never saw.
  List<DateTime> _occurrencesOf(
    Event event, {
    required DateTime now,
    required DateTime until,
  }) {
    final zone = _clock.deviceTimeZone();
    final nowLocal = tz.TZDateTime.from(now, zone);
    final fromLocal = DateTime(nowLocal.year, nowLocal.month, nowLocal.day);

    DateTime? seedLocal;
    switch (event.kind) {
      case EventKind.allDay:
        final date = event.localDate;
        if (date == null) return const [];
        seedLocal = DateTime(date.year, date.month, date.day, 9);
      case EventKind.timed:
        final instant = event.instantUtc;
        if (instant == null) return const [];
        final local = tz.TZDateTime.from(instant, zone);
        seedLocal = DateTime(
          local.year,
          local.month,
          local.day,
          local.hour,
          local.minute,
        );
    }

    final rule = event.recurrence;
    if (rule == null) {
      final absolute = _toUtc(zone, seedLocal);
      return absolute.isAfter(now) ? [absolute] : const [];
    }

    final locals = _expander.occurrencesBetween(
      rule: rule,
      seed: seedLocal,
      from: fromLocal,
      until: DateTime(until.year, until.month, until.day),
      limit: _maxOccurrences,
    );

    return [
      for (final local in locals.take(_maxOccurrences)) _toUtc(zone, local),
    ];
  }

  DateTime _toUtc(tz.Location zone, DateTime local) => resolveLocalWallClock(
    zone,
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute,
  ).toUtc();
}
