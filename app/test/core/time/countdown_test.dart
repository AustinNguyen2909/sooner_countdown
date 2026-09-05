import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/time/countdown.dart';
import 'package:sooner/core/time/working_days.dart';

import 'clock_fixture.dart';

void main() {
  setUpAll(initTestTimeZones);

  group('all-day events are floating', () {
    test('Christmas does not move when the user flies to London', () {
      final saigon = clockAt('Asia/Ho_Chi_Minh', DateTime(2026, 12, 20, 9));
      final london = clockAt('Europe/London', DateTime(2026, 12, 20, 9));

      final christmas = DateTime(2026, 12, 25);

      expect(CountdownCalculator(saigon).forAllDay(christmas).days, 5);
      expect(CountdownCalculator(london).forAllDay(christmas).days, 5);
    });

    test('an event 0.9 days away reads 1 day, not 0', () {
      // 23:00 today, target tomorrow. Elapsed-duration arithmetic truncates
      // this to 0; calendar-day arithmetic must not.
      final clock = clockAt('Europe/Madrid', DateTime(2026, 3, 10, 23));
      final countdown = CountdownCalculator(clock)
          .forAllDay(DateTime(2026, 3, 11));

      expect(countdown.days, 1);
      expect(countdown.direction, CountdownDirection.future);
    });

    test('today reads as today', () {
      final clock = clockAt('Europe/Madrid', DateTime(2026, 3, 10, 23));
      final countdown = CountdownCalculator(clock)
          .forAllDay(DateTime(2026, 3, 10));

      expect(countdown.isToday, isTrue);
      expect(countdown.days, 0);
    });

    test('past events count up', () {
      final clock = clockAt('Europe/Madrid', DateTime(2026, 3, 10, 8));
      final countdown = CountdownCalculator(clock)
          .forAllDay(DateTime(2026, 3, 1));

      expect(countdown.direction, CountdownDirection.past);
      expect(countdown.days, 9);
    });
  });

  group('DST', () {
    test('spring-forward does not shift the day count', () {
      // Europe/Madrid springs forward on 29 March 2026. The local day is 23
      // hours long; a 24-hour-period count would be off by one across it.
      final clock = clockAt('Europe/Madrid', DateTime(2026, 3, 28, 12));
      final countdown = CountdownCalculator(clock)
          .forAllDay(DateTime(2026, 3, 30));

      expect(countdown.days, 2);
    });

    test('fall-back does not shift the day count', () {
      // Europe/Madrid falls back on 25 October 2026 — a 25-hour local day.
      final clock = clockAt('Europe/Madrid', DateTime(2026, 10, 24, 12));
      final countdown = CountdownCalculator(clock)
          .forAllDay(DateTime(2026, 10, 26));

      expect(countdown.days, 2);
    });
  });

  group('timed events are absolute', () {
    test('the headline day count agrees with the local calendar day', () {
      final clock = clockAt('Asia/Ho_Chi_Minh', DateTime(2026, 7, 1, 10));
      final departure = DateTime.utc(2026, 7, 3, 7, 35); // 14:35 in Saigon

      final countdown = CountdownCalculator(clock).forInstant(departure);

      expect(countdown.days, 2);
      expect(countdown.direction, CountdownDirection.future);
    });

    test('an instant later today is today, with an h:m:s remainder', () {
      final clock = clockAt('Asia/Ho_Chi_Minh', DateTime(2026, 7, 1, 10));
      final departure = DateTime.utc(2026, 7, 1, 7, 35); // 14:35 in Saigon

      final countdown = CountdownCalculator(clock).forInstant(departure);

      expect(countdown.isToday, isTrue);
      expect(countdown.remainder, const Duration(hours: 4, minutes: 35));
    });
  });

  group('working days', () {
    test('a Friday-to-Monday countdown skips the weekend', () {
      // 2026-03-06 is a Friday; 2026-03-09 is the following Monday.
      final clock = clockAt('Europe/London', DateTime(2026, 3, 6, 9));
      final countdown = CountdownCalculator(clock)
          .forAllDay(DateTime(2026, 3, 9), workweek: WorkweekMask.monToFri);

      expect(countdown.days, 1);
    });

    test('the calendar count over the same span is 3', () {
      final clock = clockAt('Europe/London', DateTime(2026, 3, 6, 9));
      expect(
        CountdownCalculator(clock).forAllDay(DateTime(2026, 3, 9)).days,
        3,
      );
    });
  });
}
