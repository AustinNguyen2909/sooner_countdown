import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/time/recurrence.dart';

void main() {
  const expander = RecurrenceExpander();

  DateTime next(Recurrence rule, DateTime seed, DateTime from) =>
      expander.nextOccurrence(rule: rule, seed: seed, from: from);

  group(
    'the edge cases technical-design.md §7.3 requires explicit tests for',
    () {
      test('29 February, yearly, occurs on 28 February in a non-leap year', () {
        const rule = Recurrence(freq: RecurrenceFreq.yearly);
        final occurrence = next(
          rule,
          DateTime(2024, 2, 29),
          DateTime(2025, 1, 1),
        );

        expect(occurrence, DateTime(2025, 2, 28));
      });

      test(
        '29 February, yearly, returns to 29 February in the next leap year',
        () {
          const rule = Recurrence(freq: RecurrenceFreq.yearly);
          final occurrence = next(
            rule,
            DateTime(2024, 2, 29),
            DateTime(2028, 1, 1),
          );

          expect(occurrence, DateTime(2028, 2, 29));
        },
      );

      test('the 31st, monthly, occurs on the last day of a 30-day month', () {
        const rule = Recurrence(freq: RecurrenceFreq.monthly, byMonthDay: 31);
        final occurrence = next(
          rule,
          DateTime(2026, 1, 31),
          DateTime(2026, 4, 1),
        );

        expect(occurrence, DateTime(2026, 4, 30));
      });

      test('the 31st, monthly, does not roll into the following month', () {
        const rule = Recurrence(freq: RecurrenceFreq.monthly, byMonthDay: 31);
        final occurrence = next(
          rule,
          DateTime(2026, 1, 31),
          DateTime(2026, 2, 1),
        );

        expect(occurrence, DateTime(2026, 2, 28));
      });
    },
  );

  group('frequencies and intervals', () {
    test('daily', () {
      const rule = Recurrence(freq: RecurrenceFreq.daily);
      expect(
        next(rule, DateTime(2026, 3, 1), DateTime(2026, 3, 5)),
        DateTime(2026, 3, 5),
      );
    });

    test('every third day lands only on multiples of the interval', () {
      const rule = Recurrence(freq: RecurrenceFreq.daily, interval: 3);
      expect(
        next(rule, DateTime(2026, 3, 1), DateTime(2026, 3, 5)),
        DateTime(2026, 3, 7),
      );
    });

    test('weekly keeps the weekday', () {
      const rule = Recurrence(freq: RecurrenceFreq.weekly);
      final seed = DateTime(2026, 3, 2); // Monday
      final occurrence = next(rule, seed, DateTime(2026, 3, 20));

      expect(occurrence.weekday, DateTime.monday);
      expect(occurrence, DateTime(2026, 3, 23));
    });

    test('a seed already in the future is returned unchanged', () {
      const rule = Recurrence(freq: RecurrenceFreq.yearly);
      expect(
        next(rule, DateTime(2027, 5, 4), DateTime(2026, 1, 1)),
        DateTime(2027, 5, 4),
      );
    });

    test('an interval below 1 is rejected rather than looping forever', () {
      const rule = Recurrence(freq: RecurrenceFreq.daily, interval: 0);
      expect(
        () => next(rule, DateTime(2026, 1, 1), DateTime(2026, 6, 1)),
        throwsArgumentError,
      );
    });
  });

  group('json round trip', () {
    test('survives the jsonb column', () {
      const rule = Recurrence(
        freq: RecurrenceFreq.yearly,
        byMonth: 12,
        byMonthDay: 25,
      );
      expect(Recurrence.fromJson(rule.toJson()), rule);
    });
  });
}
