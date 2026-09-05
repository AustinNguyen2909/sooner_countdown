import 'dart:async';

import 'clock.dart';

/// Work that must happen at every local midnight, because that is when every
/// countdown in the app changes (technical-design.md §7.5).
///
/// The Flutter UI is only one of four surfaces that has to react. The other
/// three — the local database's `next_occurrence_utc`, the iOS widget timeline
/// and the Android alarm — are scheduled independently precisely because none
/// of them can rely on the app being open.
typedef RolloverTask = Future<void> Function();

final class MidnightRollover {
  MidnightRollover({required Clock clock, required List<RolloverTask> tasks})
    : _clock = clock,
      _tasks = tasks;

  final Clock _clock;
  final List<RolloverTask> _tasks;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    final now = _clock.nowUtc();
    final next = _clock.nextLocalMidnight().toUtc();
    // A second of slack so we are unambiguously on the far side of midnight.
    final delay = next.difference(now) + const Duration(seconds: 1);
    _timer = Timer(delay.isNegative ? Duration.zero : delay, _fire);
  }

  Future<void> _fire() async {
    for (final task in _tasks) {
      await task();
    }
    // Reschedule from the new "today", which is the only way this survives DST
    // and a timezone change mid-flight.
    start();
  }

  void dispose() => _timer?.cancel();
}
