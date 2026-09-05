import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:live_activities/live_activities.dart';

import '../../features/events/domain/event.dart';
import '../env/env.dart';
import '../notifications/notification_service.dart';
import '../result/result.dart';

/// The live countdown in the final hours (technical-design.md §10).
///
/// **The 8-hour budget is the governing constraint.** ActivityKit ends an
/// activity after roughly 8 hours, so a "final 24 hours" Live Activity is not
/// achievable as a single activity. We start at T-8h and describe it in the UI
/// as "live countdown in the final hours" rather than promising a day (§10.1).
abstract interface class LiveActivityBridge {
  /// Whether the platform can show one at all, and the user has allowed it.
  Future<bool> isAvailable();

  Future<Result<String?>> start(Event event, DateTime targetInstantUtc);
  Future<Result<void>> update(
    String activityId,
    Event event,
    DateTime targetInstantUtc,
  );
  Future<Result<void>> end(String activityId);
  Future<void> endAll();

  /// The window in which an event qualifies for a live countdown.
  static const Duration window = Duration(hours: 8);

  /// Whether [targetInstantUtc] is inside the window as of [nowUtc].
  static bool qualifies(DateTime nowUtc, DateTime targetInstantUtc) {
    final remaining = targetInstantUtc.difference(nowUtc);
    return !remaining.isNegative && remaining <= window;
  }
}

/// iOS implementation over ActivityKit.
///
/// The content state carries only the target instant and display config; the
/// SwiftUI view uses `Text(timerInterval:)` so the countdown ticks without any
/// push updates or background execution. That is why no APNs token dance is
/// needed for this feature (§10.2).
final class ActivityKitLiveActivityBridge implements LiveActivityBridge {
  ActivityKitLiveActivityBridge(this._plugin);

  final LiveActivities _plugin;
  bool _initialised = false;

  Future<void> _ensureInitialised() async {
    if (_initialised) return;
    await _plugin.init(appGroupId: Env.appGroupId);
    _initialised = true;
  }

  @override
  Future<bool> isAvailable() async {
    if (!Platform.isIOS) return false;
    await _ensureInitialised();
    return await _plugin.areActivitiesSupported() &&
        await _plugin.areActivitiesEnabled();
  }

  @override
  Future<Result<String?>> start(Event event, DateTime targetInstantUtc) async {
    try {
      await _ensureInitialised();
      final id = await _plugin.createActivity(
        event.id,
        _contentState(event, targetInstantUtc),
        // The activity should outlive a force-quit; the system ends it on its
        // own schedule.
        removeWhenAppIsKilled: false,
        staleIn: LiveActivityBridge.window,
      );
      return Result.ok(id);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  /// Updated only if the underlying event is edited (§10.2).
  @override
  Future<Result<void>> update(
    String activityId,
    Event event,
    DateTime targetInstantUtc,
  ) async {
    try {
      await _plugin.updateActivity(
        activityId,
        _contentState(event, targetInstantUtc),
      );
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> end(String activityId) async {
    try {
      await _plugin.endActivity(activityId);
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  @override
  Future<void> endAll() async {
    for (final id in await _plugin.getAllActivitiesIds()) {
      await _plugin.endActivity(id);
    }
  }

  /// Target instant and display config only — never a precomputed countdown,
  /// for the same reason the widget payload carries absolute targets (§9.2).
  Map<String, dynamic> _contentState(Event event, DateTime targetInstantUtc) =>
      {
        'id': event.id,
        'title': event.title,
        'emoji': event.emoji ?? '',
        'colour': event.colour,
        'target_instant_utc': targetInstantUtc.toUtc().toIso8601String(),
        'display_format': event.displayFormat.name,
      };
}

/// Android equivalent: an ongoing notification the system ticks natively
/// (§10.3).
///
/// Posted to a low-importance channel so it is silent, and dismissible by the
/// user. Deliberately **not** a foreground service — a countdown does not
/// justify one and would likely be rejected under the foreground service type
/// policy on Android 14+.
final class OngoingNotificationLiveActivityBridge
    implements LiveActivityBridge {
  const OngoingNotificationLiveActivityBridge(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;

  /// Fixed id: only one live countdown is shown at a time.
  static const int _notificationId = 2;

  @override
  Future<bool> isAvailable() async => Platform.isAndroid;

  @override
  Future<Result<String?>> start(Event event, DateTime targetInstantUtc) async {
    final result = await _post(event, targetInstantUtc);
    return result.fold(
      ok: (_) => const Result.ok('$_notificationId'),
      err: (e) => Result.err(e.error, e.stackTrace),
    );
  }

  @override
  Future<Result<void>> update(
    String activityId,
    Event event,
    DateTime targetInstantUtc,
  ) => _post(event, targetInstantUtc);

  @override
  Future<Result<void>> end(String activityId) async {
    try {
      await _plugin.cancel(id: _notificationId);
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }

  @override
  Future<void> endAll() => _plugin.cancel(id: _notificationId);

  Future<Result<void>> _post(Event event, DateTime targetInstantUtc) async {
    try {
      await _plugin.show(
        id: _notificationId,
        title: '${event.emoji ?? ''} ${event.title}'.trim(),
        body: 'Counting down',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            NotificationService.liveChannelId,
            'Live countdown',
            channelDescription:
                'A silent, ongoing countdown for imminent events.',
            importance: Importance.low,
            priority: Priority.low,
            ongoing: true,
            autoCancel: false,
            silent: true,
            // The system ticks these itself, which is the Android analogue of
            // Text(timerInterval:) — no periodic wake-ups from us.
            usesChronometer: true,
            chronometerCountDown: true,
            when: targetInstantUtc.millisecondsSinceEpoch,
          ),
        ),
      );
      return const Result.ok(null);
    } catch (error, stackTrace) {
      return Result.err(error, stackTrace);
    }
  }
}

/// No live countdown on this platform.
final class NoopLiveActivityBridge implements LiveActivityBridge {
  const NoopLiveActivityBridge();

  @override
  Future<bool> isAvailable() async => false;

  @override
  Future<Result<String?>> start(Event event, DateTime targetInstantUtc) async =>
      const Result.ok(null);

  @override
  Future<Result<void>> update(
    String activityId,
    Event event,
    DateTime targetInstantUtc,
  ) async => const Result.ok(null);

  @override
  Future<Result<void>> end(String activityId) async => const Result.ok(null);

  @override
  Future<void> endAll() async {}
}
