// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Event _$EventFromJson(Map<String, dynamic> json) => _Event(
  id: json['id'] as String,
  title: json['title'] as String,
  kind: $enumDecode(_$EventKindEnumMap, json['kind']),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  emoji: json['emoji'] as String?,
  colour: (json['colour'] as num?)?.toInt() ?? 0xFF2F6FED,
  localDate: json['local_date'] == null
      ? null
      : DateTime.parse(json['local_date'] as String),
  instantUtc: json['instant_utc'] == null
      ? null
      : DateTime.parse(json['instant_utc'] as String),
  timeZone: json['time_zone'] as String?,
  recurrence: json['recurrence'] == null
      ? null
      : Recurrence.fromJson(json['recurrence'] as Map<String, dynamic>),
  notes: json['notes'] as String?,
  displayFormat:
      $enumDecodeNullable(_$DisplayFormatEnumMap, json['display_format']) ??
      DisplayFormat.auto,
  workingDaysOnly: json['working_days_only'] as bool? ?? false,
  workweek: (json['workweek'] as num?)?.toInt() ?? 31,
  reminders:
      (json['reminders'] as List<dynamic>?)
          ?.map((e) => ReminderOffset.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ReminderOffset>[],
  isPinned: json['is_pinned'] as bool? ?? false,
  tagIds:
      (json['tag_ids'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
  ownerId: json['owner_id'] as String?,
  shareId: json['share_id'] as String?,
  sourceCalendarId: json['source_calendar_id'] as String?,
  sourceEventId: json['source_event_id'] as String?,
);

Map<String, dynamic> _$EventToJson(_Event instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'kind': _$EventKindEnumMap[instance.kind]!,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'emoji': ?instance.emoji,
  'colour': instance.colour,
  'local_date': ?instance.localDate?.toIso8601String(),
  'instant_utc': ?instance.instantUtc?.toIso8601String(),
  'time_zone': ?instance.timeZone,
  'recurrence': ?instance.recurrence?.toJson(),
  'notes': ?instance.notes,
  'display_format': _$DisplayFormatEnumMap[instance.displayFormat]!,
  'working_days_only': instance.workingDaysOnly,
  'workweek': instance.workweek,
  'reminders': instance.reminders.map((e) => e.toJson()).toList(),
  'is_pinned': instance.isPinned,
  'tag_ids': instance.tagIds,
  'deleted_at': ?instance.deletedAt?.toIso8601String(),
  'owner_id': ?instance.ownerId,
  'share_id': ?instance.shareId,
  'source_calendar_id': ?instance.sourceCalendarId,
  'source_event_id': ?instance.sourceEventId,
};

const _$EventKindEnumMap = {
  EventKind.allDay: 'allDay',
  EventKind.timed: 'timed',
};

const _$DisplayFormatEnumMap = {
  DisplayFormat.auto: 'auto',
  DisplayFormat.days: 'days',
  DisplayFormat.monthsDays: 'monthsDays',
  DisplayFormat.full: 'full',
  DisplayFormat.hms: 'hms',
};

_ReminderOffset _$ReminderOffsetFromJson(Map<String, dynamic> json) =>
    _ReminderOffset(
      kind: $enumDecode(_$ReminderKindEnumMap, json['kind']),
      customMinutesBefore: (json['custom_minutes_before'] as num?)?.toInt(),
    );

Map<String, dynamic> _$ReminderOffsetToJson(_ReminderOffset instance) =>
    <String, dynamic>{
      'kind': _$ReminderKindEnumMap[instance.kind]!,
      'custom_minutes_before': ?instance.customMinutesBefore,
    };

const _$ReminderKindEnumMap = {
  ReminderKind.atTime: 'atTime',
  ReminderKind.oneDayBefore: 'oneDayBefore',
  ReminderKind.oneWeekBefore: 'oneWeekBefore',
  ReminderKind.custom: 'custom',
};
