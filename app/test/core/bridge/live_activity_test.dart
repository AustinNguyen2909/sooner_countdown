import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/bridge/live_activity_bridge.dart';

void main() {
  final now = DateTime.utc(2026, 3, 1, 12);

  group('the 8-hour budget', () {
    test('the window is 8 hours, not 24', () {
      // ActivityKit ends an activity after roughly 8 hours, so a "final 24
      // hours" Live Activity is not achievable as a single activity
      // (technical-design.md §10.1). The UI says "the final hours" for exactly
      // this reason.
      expect(LiveActivityBridge.window, const Duration(hours: 8));
    });

    test('an event 7 hours out qualifies', () {
      expect(
        LiveActivityBridge.qualifies(now, now.add(const Duration(hours: 7))),
        isTrue,
      );
    });

    test('an event 9 hours out does not yet qualify', () {
      expect(
        LiveActivityBridge.qualifies(now, now.add(const Duration(hours: 9))),
        isFalse,
      );
    });

    test('exactly 8 hours out qualifies, at the boundary', () {
      expect(
        LiveActivityBridge.qualifies(now, now.add(const Duration(hours: 8))),
        isTrue,
      );
    });

    test('a past event does not qualify', () {
      expect(
        LiveActivityBridge.qualifies(
          now,
          now.subtract(const Duration(minutes: 1)),
        ),
        isFalse,
      );
    });

    test('the event instant itself still qualifies', () {
      expect(LiveActivityBridge.qualifies(now, now), isTrue);
    });
  });
}
