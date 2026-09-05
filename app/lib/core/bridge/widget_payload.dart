import 'package:freezed_annotation/freezed_annotation.dart';

import '../../features/events/domain/event.dart';

part 'widget_payload.freezed.dart';
part 'widget_payload.g.dart';

/// Current version of the Dart↔native payload contract.
///
/// Bumped whenever the shape below changes; app and extensions ship in lockstep
/// (technical-design.md §18.2). Top-level rather than a static so the generated
/// default value resolves.
const int kWidgetPayloadVersion = 1;

/// The JSON contract between Dart and the native widget code
/// (technical-design.md §9.2).
///
/// Versioned, because a widget extension updated by the App Store may briefly
/// run against a payload written by an older app build, or vice versa. A reader
/// encountering a higher [v] than it understands renders a "please update
/// Sooner" state rather than crashing.
@freezed
abstract class WidgetPayload with _$WidgetPayload {
  const factory WidgetPayload({
    @Default(kWidgetPayloadVersion) int v,
    required DateTime writtenAt,
    required String locale,
    required List<WidgetPayloadEvent> events,
  }) = _WidgetPayload;

  factory WidgetPayload.fromJson(Map<String, dynamic> json) =>
      _$WidgetPayloadFromJson(json);

  /// See [kWidgetPayloadVersion].
  static const int currentVersion = kWidgetPayloadVersion;

  /// App Group storage is not a database — the widget only ever displays a
  /// handful of events (§9.2).
  static const int maxEvents = 20;

  /// So a user in many shares cannot crowd their own events off the widget
  /// (§9.7).
  static const int maxSharedEvents = 5;
}

@freezed
abstract class WidgetPayloadEvent with _$WidgetPayloadEvent {
  const factory WidgetPayloadEvent({
    required String id,
    required String title,
    required int colour,
    required EventKind kind,
    String? emoji,

    /// Absolute targets only — never a precomputed countdown value.
    ///
    /// If we wrote `daysLeft: 52`, the widget would display 52 forever until
    /// the app next ran. The widget must be able to derive the correct number
    /// itself at any future moment. This rule is absolute (§9.2, §9.7).
    String? targetLocalDate,
    DateTime? targetInstantUtc,
    @Default(DisplayFormat.auto) DisplayFormat displayFormat,
    @Default(false) bool workingDaysOnly,
    @Default(31) int workweek,
    @Default(false) bool shared,
  }) = _WidgetPayloadEvent;

  factory WidgetPayloadEvent.fromJson(Map<String, dynamic> json) =>
      _$WidgetPayloadEventFromJson(json);
}
