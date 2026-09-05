import '../../features/events/domain/event.dart';
import '../result/result.dart';
import '../time/clock.dart';
import 'live_activity_bridge.dart';

/// Decides which event, if any, deserves the live countdown right now.
///
/// Started from the notification scheduling pass rather than on a timer of its
/// own (technical-design.md §10.2), because that pass already runs on
/// foreground, after every mutation, and from the background refresh task.
final class LiveActivityCoordinator {
  LiveActivityCoordinator({
    required LiveActivityBridge bridge,
    required Clock clock,
  }) : _bridge = bridge,
       _clock = clock;

  final LiveActivityBridge _bridge;
  final Clock _clock;

  String? _activityId;
  String? _eventId;

  String? get activeEventId => _eventId;

  /// Reconciles the current activity with what [events] now says.
  ///
  /// Only timed events qualify: an all-day event has no instant to tick down
  /// to, and a chronometer counting to local midnight is not what "live
  /// countdown" means to anyone.
  Future<void> reconcile(Iterable<Event> events) async {
    if (!await _bridge.isAvailable()) return;

    final now = _clock.nowUtc();
    final candidate = _pick(events, now);

    if (candidate == null) {
      await _endIfRunning();
      return;
    }

    final target = candidate.instantUtc!;

    if (_activityId == null) {
      final result = await _bridge.start(candidate, target);
      if (result case Ok<String?>(:final value)) {
        _activityId = value;
        _eventId = candidate.id;
      }
      return;
    }

    if (_eventId != candidate.id) {
      // A nearer event has appeared. Only one live countdown at a time, so the
      // old one ends before the new one starts.
      await _endIfRunning();
      await reconcile(events);
      return;
    }

    await _bridge.update(_activityId!, candidate, target);
  }

  /// The nearest timed event inside the 8-hour window.
  Event? _pick(Iterable<Event> events, DateTime now) {
    Event? best;
    for (final event in events) {
      if (event.isDeleted) continue;
      if (event.kind != EventKind.timed) continue;

      final instant = event.instantUtc;
      if (instant == null) continue;
      if (!LiveActivityBridge.qualifies(now, instant)) continue;

      if (best == null || instant.isBefore(best.instantUtc!)) best = event;
    }
    return best;
  }

  Future<void> _endIfRunning() async {
    final id = _activityId;
    if (id == null) return;
    await _bridge.end(id);
    _activityId = null;
    _eventId = null;
  }
}
