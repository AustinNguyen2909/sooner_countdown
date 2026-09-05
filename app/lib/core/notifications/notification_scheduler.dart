import 'dart:async';

import '../../features/events/domain/event.dart';
import '../time/clock.dart';
import 'notification_service.dart';
import 'notification_window.dart';
import 'reminder_instant.dart';
import 'reminder_planner.dart';

/// What Settings shows the user about their reminders (§8.3, point 4).
///
/// If a configuration exceeds what the window can cover we say so, rather than
/// pretending every reminder is scheduled. Silently dropping reminders is the
/// single worst failure mode this app has.
final class ReminderScheduleReport {
  const ReminderScheduleReport({
    required this.requested,
    required this.scheduled,
    required this.deferredUntil,
    required this.permissions,
  });

  final int requested;
  final int scheduled;

  /// When the window next advances, if some reminders did not fit.
  final DateTime? deferredUntil;
  final NotificationPermissions permissions;

  int get deferred => requested - scheduled;
  bool get isComplete => deferred == 0;
}

/// Maintains the scheduling window (§8.3).
///
/// Rescheduled on app foreground, after any mutation, and from the background
/// refresh task the sentinel triggers. Rescheduling is idempotent: reminder ids
/// are a deterministic hash, so re-running replaces rather than duplicates.
final class NotificationScheduler {
  NotificationScheduler({
    required NotificationService service,
    required ReminderPlanner planner,
    required Clock clock,
    required String Function(ReminderInstant reminder) bodyBuilder,
  }) : _service = service,
       _planner = planner,
       _clock = clock,
       _bodyBuilder = bodyBuilder;

  final NotificationService _service;
  final ReminderPlanner _planner;
  final Clock _clock;
  final String Function(ReminderInstant) _bodyBuilder;

  ReminderScheduleReport? _lastReport;
  ReminderScheduleReport? get lastReport => _lastReport;

  Future<ReminderScheduleReport> reschedule(Iterable<Event> events) async {
    final permissions = await _service.checkPermissions();
    final requested = _planner.plan(events);

    if (!permissions.notificationsGranted) {
      // Nothing to schedule, and saying "60 scheduled" here would be a lie the
      // user discovers only when a reminder never arrives.
      await _service.cancelAll();
      return _lastReport = ReminderScheduleReport(
        requested: requested.length,
        scheduled: 0,
        deferredUntil: null,
        permissions: permissions,
      );
    }

    final window = buildNotificationWindow(requested, now: _clock.nowUtc());
    final zone = _clock.deviceTimeZone();

    // Clearing first is what keeps us inside the platform cap: a reminder that
    // has dropped out of the window must give its slot back.
    await _service.cancelAll();

    var scheduled = 0;
    for (final reminder in window.scheduled) {
      final result = await _service.schedule(
        reminder,
        zone: zone,
        body: _bodyBuilder(reminder),
      );
      if (result.isOk) scheduled++;
    }

    if (window.sentinelAt case final DateTime sentinelAt) {
      await _service.scheduleSentinel(sentinelAt, zone: zone);
    }

    return _lastReport = ReminderScheduleReport(
      requested: requested.length,
      scheduled: scheduled,
      deferredUntil: window.sentinelAt,
      permissions: permissions,
    );
  }

  /// Debounced entry point for the write path (§5.2, steps 4 and 5).
  ///
  /// A rapid sequence of edits produces one reschedule, not ten.
  Timer? _debounce;

  void scheduleDebounced(
    Future<List<Event>> Function() readEvents, {
    Duration delay = const Duration(milliseconds: 300),
  }) {
    _debounce?.cancel();
    _debounce = Timer(delay, () async => reschedule(await readEvents()));
  }

  void dispose() => _debounce?.cancel();
}
