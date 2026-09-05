import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/time/working_days.dart';

void main() {
  group('WorkweekMask', () {
    test('the default mask is Monday to Friday', () {
      const mask = WorkweekMask.monToFri;

      expect(mask.bits, 31);
      expect(mask.includes(DateTime.monday), isTrue);
      expect(mask.includes(DateTime.friday), isTrue);
      expect(mask.includes(DateTime.saturday), isFalse);
      expect(mask.includes(DateTime.sunday), isFalse);
    });
  });

  group('countWorkingDays', () {
    test('excludes the weekend', () {
      // Friday 6 March 2026 to Monday 9 March 2026.
      final count = countWorkingDays(
        from: DateTime(2026, 3, 6),
        to: DateTime(2026, 3, 9),
        workweek: WorkweekMask.monToFri,
      );

      expect(count, 1);
    });

    test('counts a full working fortnight as 10', () {
      final count = countWorkingDays(
        from: DateTime(2026, 3, 2),
        to: DateTime(2026, 3, 16),
        workweek: WorkweekMask.monToFri,
      );

      expect(count, 10);
    });

    test('is negative when the target is in the past', () {
      final count = countWorkingDays(
        from: DateTime(2026, 3, 9),
        to: DateTime(2026, 3, 6),
        workweek: WorkweekMask.monToFri,
      );

      expect(count, -1);
    });

    test('an empty workweek counts nothing rather than looping', () {
      final count = countWorkingDays(
        from: DateTime(2026, 3, 2),
        to: DateTime(2027, 3, 2),
        workweek: const WorkweekMask(0),
      );

      expect(count, 0);
    });

    test('a seven-day workweek matches the calendar count', () {
      final count = countWorkingDays(
        from: DateTime(2026, 3, 2),
        to: DateTime(2026, 3, 16),
        workweek: WorkweekMask.everyDay,
      );

      expect(count, 14);
    });
  });
}
