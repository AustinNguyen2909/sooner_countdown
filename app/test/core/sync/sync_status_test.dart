import 'package:flutter_test/flutter_test.dart';
import 'package:sooner/core/sync/sync_status.dart';

void main() {
  group('outbox backoff', () {
    test('grows exponentially from two seconds', () {
      expect(outboxBackoff(1), const Duration(seconds: 2));
      expect(outboxBackoff(2), const Duration(seconds: 4));
      expect(outboxBackoff(3), const Duration(seconds: 8));
    });

    test('caps at five minutes rather than growing without bound', () {
      expect(outboxBackoff(20), const Duration(minutes: 5));
      expect(outboxBackoff(1000), const Duration(minutes: 5));
    });

    test('never overflows, however many attempts have been made', () {
      for (final attempts in [1, 10, 31, 32, 64, 1 << 20]) {
        final delay = outboxBackoff(attempts);
        expect(delay, greaterThan(Duration.zero));
        expect(delay, lessThanOrEqualTo(const Duration(minutes: 5)));
      }
    });

    test('a fresh operation is retried immediately', () {
      expect(outboxBackoff(0), Duration.zero);
    });
  });

  group('failure threshold', () {
    test('ten consecutive failures surfaces in Settings', () {
      const status = SyncStatus(consecutiveFailures: 10);
      expect(status.needsAttention, isTrue);
    });

    test('nine does not', () {
      const status = SyncStatus(consecutiveFailures: 9);
      expect(status.needsAttention, isFalse);
    });
  });
}
