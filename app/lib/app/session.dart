import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/notifications/notification_service.dart';
import '../core/time/midnight_rollover.dart';
import 'providers.dart';

/// Everything that has to happen when the app comes to the foreground, at each
/// local midnight, and after a background wake.
///
/// The foreground pass is the correctness guarantee: Realtime and silent push
/// only accelerate convergence, and neither is reliable on either platform
/// (technical-design.md §6.6, §12.4). So this runs unconditionally rather than
/// as an optimisation.
final class SessionCoordinator with WidgetsBindingObserver {
  SessionCoordinator(this._ref);

  final Ref _ref;
  MidnightRollover? _rollover;
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;

    WidgetsBinding.instance.addObserver(this);

    await _initialiseNotifications();
    await _startEntitlement();
    await _startAds();

    _rollover = MidnightRollover(
      clock: _ref.read(clockProvider),
      tasks: [
        // Order matters: recompute the sort keys first, so the widget payload
        // and reminder window are built from the new day's values (§7.5).
        () => _ref.read(eventRepositoryProvider).recomputeAllOccurrences(),
        _rescheduleReminders,
        _reconcileLiveActivity,
      ],
    )..start();

    _ref
        .read(shareRepositoryProvider)
        .listen(() => _ref.read(syncEngineProvider).syncNow());

    await _ref.read(reviewPromptServiceProvider).recordSession();
    await onForeground();
  }

  /// Runs on every resume.
  Future<void> onForeground() async {
    await _ref.read(syncEngineProvider).syncNow();
    await _rescheduleReminders();
    await _reconcileLiveActivity();
    await _ref.read(eventRepositoryProvider).rewriteWidgetPayload();
  }

  /// Entry point for the sentinel notification and the background refresh task
  /// (§8.3, point 3).
  Future<void> onBackgroundRefresh() async {
    await _rescheduleReminders();
    await _ref.read(syncEngineProvider).syncNow();
  }

  Future<void> _initialiseNotifications() async {
    await _ref
        .read(notificationServiceProvider)
        .initialize(
          onTapped: (payload) {
            if (payload == NotificationService.sentinelPayload) {
              // The sentinel is how the window advances for a user who has not
              // opened the app in weeks.
              unawaited(onBackgroundRefresh());
            }
          },
        );
  }

  Future<void> _startEntitlement() async {
    final userId = _ref.read(supabaseProvider).auth.currentUser?.id;
    await _ref.read(entitlementRepositoryProvider).start(supabaseUid: userId);
  }

  /// Ads are initialised only after entitlement is known, and never for a
  /// premium user (§13.2).
  Future<void> _startAds() async {
    final hasPremium = _ref.read(entitlementRepositoryProvider).hasPremium;
    await _ref
        .read(adsServiceProvider)
        .initialiseIfPermitted(hasPremium: hasPremium);
  }

  Future<void> _rescheduleReminders() async {
    final events = await _ref.read(eventRepositoryProvider).watchActive().first;
    await _ref.read(notificationSchedulerProvider).reschedule(events);
  }

  Future<void> _reconcileLiveActivity() async {
    final events = await _ref.read(eventRepositoryProvider).watchActive().first;
    await _ref.read(liveActivityCoordinatorProvider).reconcile(events);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(onForeground());
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _rollover?.dispose();
  }
}

final sessionCoordinatorProvider = Provider<SessionCoordinator>((ref) {
  final coordinator = SessionCoordinator(ref);
  ref.onDispose(coordinator.dispose);
  return coordinator;
});
