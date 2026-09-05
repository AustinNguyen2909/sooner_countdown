import 'package:freezed_annotation/freezed_annotation.dart';

part 'feedback_ticket.freezed.dart';
part 'feedback_ticket.g.dart';

/// Matches the `feedback_category` Postgres enum.
enum FeedbackCategory {
  bug,
  widgetNotUpdating,
  notificationMissed,
  billing,
  featureRequest,
  other;

  /// The enum labels are snake_case on the wire.
  String get wireName => switch (this) {
    FeedbackCategory.bug => 'bug',
    FeedbackCategory.widgetNotUpdating => 'widget_not_updating',
    FeedbackCategory.notificationMissed => 'notification_missed',
    FeedbackCategory.billing => 'billing',
    FeedbackCategory.featureRequest => 'feature_request',
    FeedbackCategory.other => 'other',
  };
}

/// Auto-attached diagnostics (technical-design.md §14.2).
///
/// **Counts, versions, permission states and error codes only.** No event
/// titles, no notes, no tag names, no email unless the user typed one, no
/// advertising identifier. The payload is shown to the user before submission —
/// if we would be uncomfortable showing it, it does not belong in here.
///
/// Every field below is either a number, a boolean, an enum, or a value the
/// platform already knows about itself. Adding a free-text field here needs a
/// second pair of eyes.
@freezed
abstract class Diagnostics with _$Diagnostics {
  const factory Diagnostics({
    required String appVersion,
    required String build,
    required String platform,
    required String osVersion,
    required String deviceModel,
    required String manufacturer,
    required String locale,
    required String timeZone,
    required String notificationPermission,
    required String exactAlarmPermission,
    required bool batteryOptimisationExempt,
    required int widgetsInstalled,
    required int eventCount,
    required bool premium,
    DateTime? lastSyncAt,
    String? lastSyncError,
    int? pendingSyncOperations,
    int? remindersRequested,
    int? remindersScheduled,
  }) = _Diagnostics;

  factory Diagnostics.fromJson(Map<String, dynamic> json) =>
      _$DiagnosticsFromJson(json);
}

/// A ticket as the client submits it.
@freezed
abstract class FeedbackTicket with _$FeedbackTicket {
  const factory FeedbackTicket({
    required FeedbackCategory category,
    required String message,
    required Diagnostics diagnostics,

    /// Only if the user volunteered it (§16).
    String? email,
    String? attachmentPath,
  }) = _FeedbackTicket;

  factory FeedbackTicket.fromJson(Map<String, dynamic> json) =>
      _$FeedbackTicketFromJson(json);

  /// Matches the Postgres check constraint.
  static const int maxMessageLength = 4000;
}
