import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'clock.dart';
import 'countdown.dart';
import 'recurrence.dart';

/// Overridden at bootstrap with a [SystemClock] carrying the resolved device
/// zone, and in tests with a [FakeClock] (technical-design.md §3.3, §19).
final clockProvider = Provider<Clock>(
  (ref) =>
      throw UnimplementedError('clockProvider must be overridden at bootstrap'),
);

final countdownCalculatorProvider = Provider<CountdownCalculator>(
  (ref) => CountdownCalculator(ref.watch(clockProvider)),
);

final recurrenceExpanderProvider = Provider<RecurrenceExpander>(
  (ref) => const RecurrenceExpander(),
);
