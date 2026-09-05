import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/notifications/notification_window.dart';
import 'package:sooner/core/notifications/reminder_instant.dart';
import 'package:sooner/features/events/domain/event.dart';

void main() {
  final now = DateTime.utc(2026, 3, 1, 9);

  ReminderInstant at(Duration fromNow, {String id = 'e', int occurrence = 0}) =>
      ReminderInstant(
        eventId: id,
        eventTitle: 'Event $id',
        kind: ReminderKind.atTime,
        instantUtc: now.add(fromNow),
        occurrence: occurrence,
      );

  group('the platform cap', () {
    test('reserves slots, so we never schedule all 64', () {
      expect(NotificationWindow.platformLimit, 64);
      expect(
        NotificationWindow.capacity,
        lessThan(NotificationWindow.platformLimit),
      );
    });

    test('everything fits when there is room, and no sentinel is needed', () {
      final window = buildNotificationWindow([
        for (var i = 1; i <= 10; i++) at(Duration(days: i)),
      ], now: now);

      expect(window.scheduled, hasLength(10));
      expect(window.deferred, isEmpty);
      expect(window.sentinelAt, isNull);
      expect(window.isComplete, isTrue);
    });

    test('120 wanted reminders are capped, not silently dropped', () {
      // 40 events with three reminders each is the case §8.3 calls out.
      final window = buildNotificationWindow([
        for (var i = 1; i <= 120; i++) at(Duration(hours: i)),
      ], now: now);

      expect(window.scheduled.length + window.deferred.length, 120);
      expect(
        window.scheduled.length,
        lessThanOrEqualTo(NotificationWindow.capacity),
        reason: 'exceeding the cap means reminders silently stop firing',
      );
      expect(window.deferred, isNotEmpty);
      expect(window.isComplete, isFalse);
    });

    test('a sentinel is scheduled so the window can advance itself', () {
      final window = buildNotificationWindow([
        for (var i = 1; i <= 120; i++) at(Duration(hours: i)),
      ], now: now);

      expect(window.sentinelAt, isNotNull);
      expect(window.sentinelAt!.isAfter(now), isTrue);
      expect(
        window.sentinelAt!.isBefore(window.scheduled.last.instantUtc),
        isTrue,
        reason: 'the refresh must run before the edge of the window is reached',
      );
    });

    test('the nearest reminders are the ones scheduled', () {
      final window = buildNotificationWindow([
        for (var i = 1; i <= 120; i++) at(Duration(hours: i)),
      ], now: now);

      expect(
        window.scheduled.last.instantUtc.isBefore(
          window.deferred.first.instantUtc,
        ),
        isTrue,
      );
    });
  });

  group('past reminders', () {
    test('are dropped rather than scheduled', () {
      final window = buildNotificationWindow([
        at(const Duration(days: -2)),
        at(const Duration(hours: -1)),
        at(const Duration(days: 1)),
      ], now: now);

      expect(window.scheduled, hasLength(1));
      expect(window.scheduled.single.instantUtc.isAfter(now), isTrue);
    });

    test('an empty set produces an empty, complete window', () {
      final window = buildNotificationWindow(const [], now: now);

      expect(window.scheduled, isEmpty);
      expect(window.sentinelAt, isNull);
      expect(window.isComplete, isTrue);
    });
  });

  group('notification ids', () {
    test('are stable, so rescheduling replaces rather than duplicates', () {
      final first = at(const Duration(days: 1), id: 'abc', occurrence: 2);
      final second = at(const Duration(days: 5), id: 'abc', occurrence: 2);

      expect(first.notificationId, second.notificationId);
    });

    test('differ across events and occurrences', () {
      final base = at(const Duration(days: 1), id: 'abc');
      final otherEvent = at(const Duration(days: 1), id: 'xyz');
      final otherOccurrence = at(
        const Duration(days: 1),
        id: 'abc',
        occurrence: 1,
      );

      expect(base.notificationId, isNot(otherEvent.notificationId));
      expect(base.notificationId, isNot(otherOccurrence.notificationId));
    });

    test('stay inside the signed 32-bit range Android requires', () {
      for (var i = 0; i < 500; i++) {
        final id = at(const Duration(days: 1), id: 'event-$i').notificationId;
        expect(id, greaterThanOrEqualTo(0));
        expect(id, lessThanOrEqualTo(0x7fffffff));
      }
    });
  });
}
