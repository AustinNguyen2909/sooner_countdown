// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'feedback_ticket.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Diagnostics _$DiagnosticsFromJson(Map<String, dynamic> json) => _Diagnostics(
  appVersion: json['app_version'] as String,
  build: json['build'] as String,
  platform: json['platform'] as String,
  osVersion: json['os_version'] as String,
  deviceModel: json['device_model'] as String,
  manufacturer: json['manufacturer'] as String,
  locale: json['locale'] as String,
  timeZone: json['time_zone'] as String,
  notificationPermission: json['notification_permission'] as String,
  exactAlarmPermission: json['exact_alarm_permission'] as String,
  batteryOptimisationExempt: json['battery_optimisation_exempt'] as bool,
  widgetsInstalled: (json['widgets_installed'] as num).toInt(),
  eventCount: (json['event_count'] as num).toInt(),
  premium: json['premium'] as bool,
  lastSyncAt: json['last_sync_at'] == null
      ? null
      : DateTime.parse(json['last_sync_at'] as String),
  lastSyncError: json['last_sync_error'] as String?,
  pendingSyncOperations: (json['pending_sync_operations'] as num?)?.toInt(),
  remindersRequested: (json['reminders_requested'] as num?)?.toInt(),
  remindersScheduled: (json['reminders_scheduled'] as num?)?.toInt(),
);

Map<String, dynamic> _$DiagnosticsToJson(_Diagnostics instance) =>
    <String, dynamic>{
      'app_version': instance.appVersion,
      'build': instance.build,
      'platform': instance.platform,
      'os_version': instance.osVersion,
      'device_model': instance.deviceModel,
      'manufacturer': instance.manufacturer,
      'locale': instance.locale,
      'time_zone': instance.timeZone,
      'notification_permission': instance.notificationPermission,
      'exact_alarm_permission': instance.exactAlarmPermission,
      'battery_optimisation_exempt': instance.batteryOptimisationExempt,
      'widgets_installed': instance.widgetsInstalled,
      'event_count': instance.eventCount,
      'premium': instance.premium,
      'last_sync_at': ?instance.lastSyncAt?.toIso8601String(),
      'last_sync_error': ?instance.lastSyncError,
      'pending_sync_operations': ?instance.pendingSyncOperations,
      'reminders_requested': ?instance.remindersRequested,
      'reminders_scheduled': ?instance.remindersScheduled,
    };

_FeedbackTicket _$FeedbackTicketFromJson(Map<String, dynamic> json) =>
    _FeedbackTicket(
      category: $enumDecode(_$FeedbackCategoryEnumMap, json['category']),
      message: json['message'] as String,
      diagnostics: Diagnostics.fromJson(
        json['diagnostics'] as Map<String, dynamic>,
      ),
      email: json['email'] as String?,
      attachmentPath: json['attachment_path'] as String?,
    );

Map<String, dynamic> _$FeedbackTicketToJson(_FeedbackTicket instance) =>
    <String, dynamic>{
      'category': _$FeedbackCategoryEnumMap[instance.category]!,
      'message': instance.message,
      'diagnostics': instance.diagnostics.toJson(),
      'email': ?instance.email,
      'attachment_path': ?instance.attachmentPath,
    };

const _$FeedbackCategoryEnumMap = {
  FeedbackCategory.bug: 'bug',
  FeedbackCategory.widgetNotUpdating: 'widgetNotUpdating',
  FeedbackCategory.notificationMissed: 'notificationMissed',
  FeedbackCategory.billing: 'billing',
  FeedbackCategory.featureRequest: 'featureRequest',
  FeedbackCategory.other: 'other',
};
