import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/notifications/reminder_planner.dart';
import 'package:sooner/core/time/recurrence.dart';
import 'package:sooner/features/events/domain/event.dart';
import 'package:timezone/timezone.dart' as tz;

import '../time/clock_fixture.dart';

void main() {
  setUpAll(initTestTimeZones);

  Event event({
    required EventKind kind,
    DateTime? localDate,
    DateTime? instantUtc,
    Recurrence? recurrence,
    List<ReminderOffset> reminders = const [
      ReminderOffset(kind: ReminderKind.atTime),
    ],
  }) => Event(
    id: 'e1',
    title: 'Trip',
    kind: kind,
    localDate: localDate,
    instantUtc: instantUtc,
    recurrence: recurrence,
    reminders: reminders,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );

  group('all-day events', () {
    test('fire at 09:00 local, not at midnight', () {
      // A reminder that arrives while the user is asleep is one they never saw.
      final clock = clockAt('Asia/Ho_Chi_Minh', DateTime(2026, 3, 1, 8));
      final planner = ReminderPlanner(clock: clock);

      final instants = planner.plan([
        event(kind: EventKind.allDay, localDate: DateTime(2026, 3, 10)),
      ]);

      expect(instants, hasLength(1));
      final local = tz.TZDateTime.from(
        instants.single.instantUtc,
        clock.deviceTimeZone(),
      );
      expect(local.hour, 9);
      expect(local.day, 10);
    });

    test('an event already past produces nothing', () {
      final planner = ReminderPlanner(
        clock: clockAt('Europe/London', DateTime(2026, 3, 10, 12)),
      );

      final instants = planner.plan([
        event(kind: EventKind.allDay, localDate: DateTime(2026, 3, 1)),
      ]);

      expect(instants, isEmpty);
    });
  });

  group('reminder offsets', () {
    test('each offset produces its own instant', () {
      final planner = ReminderPlanner(
        clock: clockAt('Europe/London', DateTime(2026, 3, 1, 8)),
      );

      final instants = planner.plan([
        event(
          kind: EventKind.allDay,
          localDate: DateTime(2026, 4, 1),
          reminders: const [
            ReminderOffset(kind: ReminderKind.atTime),
            ReminderOffset(kind: ReminderKind.oneDayBefore),
            ReminderOffset(kind: ReminderKind.oneWeekBefore),
          ],
        ),
      ]);

      expect(instants, hasLength(3));
      expect(instants, isA<List<Object>>());
      // Sorted ascending, so the week-before reminder comes first.
      expect(instants.first.kind, ReminderKind.oneWeekBefore);
      expect(instants.last.kind, ReminderKind.atTime);
    });

    test('an event with no reminders produces nothing', () {
      final planner = ReminderPlanner(
        clock: clockAt('Europe/London', DateTime(2026, 3, 1, 8)),
      );

      final instants = planner.plan([
        event(
          kind: EventKind.allDay,
          localDate: DateTime(2026, 4, 1),
          reminders: const [],
        ),
      ]);

      expect(instants, isEmpty);
    });
  });

  group('recurring events', () {
    test('expand to several occurrences, bounded by the cap', () {
      final planner = ReminderPlanner(
        clock: clockAt('Europe/London', DateTime(2026, 3, 1, 8)),
        maxOccurrencesPerEvent: 5,
      );

      final instants = planner.plan([
        event(
          kind: EventKind.allDay,
          localDate: DateTime(2026, 3, 5),
          recurrence: const Recurrence(freq: RecurrenceFreq.weekly),
        ),
      ]);

      expect(instants, hasLength(5));
      expect(
        instants.map((i) => i.occurrence).toSet(),
        {0, 1, 2, 3, 4},
        reason:
            'occurrence index must differ so notification ids do not collide',
      );
    });

    test('a daily rule does not generate thousands of candidates', () {
      final planner = ReminderPlanner(
        clock: clockAt('Europe/London', DateTime(2026, 3, 1, 8)),
        maxOccurrencesPerEvent: 12,
      );

      final instants = planner.plan([
        event(
          kind: EventKind.allDay,
          localDate: DateTime(2026, 3, 2),
          recurrence: const Recurrence(freq: RecurrenceFreq.daily),
        ),
      ]);

      expect(instants.length, lessThanOrEqualTo(12));
    });
  });

  group('deleted events', () {
    test('are skipped', () {
      final planner = ReminderPlanner(
        clock: clockAt('Europe/London', DateTime(2026, 3, 1, 8)),
      );

      final deleted = event(
        kind: EventKind.allDay,
        localDate: DateTime(2026, 4, 1),
      ).copyWith(deletedAt: DateTime.utc(2026, 3, 1));

      expect(planner.plan([deleted]), isEmpty);
    });
  });
}
