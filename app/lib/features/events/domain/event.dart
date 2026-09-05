import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/time/recurrence.dart';
import '../../../core/time/working_days.dart';

part 'event.freezed.dart';
part 'event.g.dart';

/// Whether an event is a floating date or an absolute instant.
///
/// This distinction is the single most consequential choice in the data model
/// (technical-design.md §4.3). "Christmas is 25 December" is true regardless of
/// where you are; "the flight departs 14:35" is a specific instant.
enum EventKind { allDay, timed }

/// How the countdown is rendered. Anything other than [auto] is premium.
enum DisplayFormat { auto, days, monthsDays, full, hms }

@freezed
abstract class Event with _$Event {
  const Event._();

  const factory Event({
    /// UUID v7 — client-generated and time-ordered, which keeps index locality
    /// on sync (§4.1).
    required String id,
    required String title,
    required EventKind kind,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? emoji,

    /// ARGB.
    @Default(0xFF2F6FED) int colour,

    /// Set when [kind] is [EventKind.allDay]. Floating — no timezone.
    DateTime? localDate,

    /// Set when [kind] is [EventKind.timed].
    DateTime? instantUtc,

    /// IANA id of the zone the event was created in, so we can still show the
    /// original local time after the user has travelled.
    String? timeZone,
    Recurrence? recurrence,
    String? notes,
    @Default(DisplayFormat.auto) DisplayFormat displayFormat,
    @Default(false) bool workingDaysOnly,
    @Default(31) int workweek,
    @Default(<ReminderOffset>[]) List<ReminderOffset> reminders,
    @Default(false) bool isPinned,
    @Default(<String>[]) List<String> tagIds,

    /// Soft-delete tombstone. A deleted event is retained so the deletion can
    /// propagate to other devices (§6.3).
    DateTime? deletedAt,
    String? ownerId,

    /// Non-null once the event has been shared (§12).
    String? shareId,

    /// Set when the event came from a device calendar; cleared, not deleted,
    /// if the source event disappears (§22.5).
    String? sourceCalendarId,
    String? sourceEventId,
  }) = _Event;

  factory Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);

  bool get isDeleted => deletedAt != null;
  bool get isShared => shareId != null;
  bool get isRecurring => recurrence != null;

  /// Non-null only when the user asked for working-day counting.
  WorkweekMask? get workweekMask =>
      workingDaysOnly ? WorkweekMask(workweek) : null;
}

/// When a reminder fires, relative to the occurrence (§8.2).
enum ReminderKind { atTime, oneDayBefore, oneWeekBefore, custom }

@freezed
abstract class ReminderOffset with _$ReminderOffset {
  const ReminderOffset._();

  const factory ReminderOffset({
    required ReminderKind kind,

    /// Minutes before the occurrence. Only read when [kind] is
    /// [ReminderKind.custom]; premium.
    int? customMinutesBefore,
  }) = _ReminderOffset;

  factory ReminderOffset.fromJson(Map<String, dynamic> json) =>
      _$ReminderOffsetFromJson(json);

  Duration get leadTime => switch (kind) {
    ReminderKind.atTime => Duration.zero,
    ReminderKind.oneDayBefore => const Duration(days: 1),
    ReminderKind.oneWeekBefore => const Duration(days: 7),
    ReminderKind.custom => Duration(minutes: customMinutesBefore ?? 0),
  };
}
