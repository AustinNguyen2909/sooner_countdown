import 'reminder_instant.dart';

/// The set of reminders actually handed to the platform, and the ones that did
/// not fit (technical-design.md §8.3).
final class NotificationWindow {
  const NotificationWindow({
    required this.scheduled,
    required this.deferred,
    required this.sentinelAt,
  });

  /// Ascending, and never longer than [capacity].
  final List<ReminderInstant> scheduled;

  /// Everything beyond the window. Not lost — the window advances and picks
  /// these up later — but not currently pending with the OS either, which is
  /// what Settings reports honestly rather than pretending otherwise.
  final List<ReminderInstant> deferred;

  /// When to wake up and advance the window, or null if everything fits.
  ///
  /// Delivery of a notification at this instant triggers a background refresh,
  /// so the window keeps moving even if the user has not opened the app for
  /// weeks.
  final DateTime? sentinelAt;

  bool get isComplete => deferred.isEmpty;

  /// iOS permits only 64 pending local notifications per app. This is a hard
  /// platform limit with no workaround, and handling it wrongly means
  /// reminders silently stop firing.
  static const int platformLimit = 64;

  /// Left for the system and for the sentinel's own slot.
  static const int reserved = 4;

  static const int capacity = platformLimit - reserved;
}

/// Selects the nearest [capacity] reminders and places a sentinel at the far
/// edge of the window.
///
/// Anything already in the past is dropped rather than scheduled — the
/// platform would either fire it immediately or reject it, and both are wrong.
NotificationWindow buildNotificationWindow(
  Iterable<ReminderInstant> pending, {
  required DateTime now,
  int capacity = NotificationWindow.capacity,
}) {
  assert(capacity > 1, 'a window with no room for a sentinel cannot advance');

  final upcoming = pending.where((r) => r.instantUtc.isAfter(now)).toList()
    ..sort();

  if (upcoming.length <= capacity) {
    return NotificationWindow(
      scheduled: upcoming,
      deferred: const [],
      sentinelAt: null,
    );
  }

  // One slot goes to the sentinel, so the window can advance itself.
  final take = capacity - 1;
  final scheduled = upcoming.sublist(0, take);
  final deferred = upcoming.sublist(take);

  // Fire the sentinel a little before the last scheduled reminder, so the
  // refresh has run before the edge of the window is reached.
  final edge = scheduled.last.instantUtc;
  final sentinelAt = edge.subtract(const Duration(hours: 1));

  return NotificationWindow(
    scheduled: scheduled,
    deferred: deferred,
    sentinelAt: sentinelAt.isAfter(now) ? sentinelAt : edge,
  );
}
