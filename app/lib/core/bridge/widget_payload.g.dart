// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'widget_payload.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WidgetPayload _$WidgetPayloadFromJson(Map<String, dynamic> json) =>
    _WidgetPayload(
      v: (json['v'] as num?)?.toInt() ?? kWidgetPayloadVersion,
      writtenAt: DateTime.parse(json['written_at'] as String),
      locale: json['locale'] as String,
      events: (json['events'] as List<dynamic>)
          .map((e) => WidgetPayloadEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$WidgetPayloadToJson(_WidgetPayload instance) =>
    <String, dynamic>{
      'v': instance.v,
      'written_at': instance.writtenAt.toIso8601String(),
      'locale': instance.locale,
      'events': instance.events.map((e) => e.toJson()).toList(),
    };

_WidgetPayloadEvent _$WidgetPayloadEventFromJson(Map<String, dynamic> json) =>
    _WidgetPayloadEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      colour: (json['colour'] as num).toInt(),
      kind: $enumDecode(_$EventKindEnumMap, json['kind']),
      emoji: json['emoji'] as String?,
      targetLocalDate: json['target_local_date'] as String?,
      targetInstantUtc: json['target_instant_utc'] == null
          ? null
          : DateTime.parse(json['target_instant_utc'] as String),
      displayFormat:
          $enumDecodeNullable(_$DisplayFormatEnumMap, json['display_format']) ??
          DisplayFormat.auto,
      workingDaysOnly: json['working_days_only'] as bool? ?? false,
      workweek: (json['workweek'] as num?)?.toInt() ?? 31,
      shared: json['shared'] as bool? ?? false,
    );

Map<String, dynamic> _$WidgetPayloadEventToJson(_WidgetPayloadEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'colour': instance.colour,
      'kind': _$EventKindEnumMap[instance.kind]!,
      'emoji': ?instance.emoji,
      'target_local_date': ?instance.targetLocalDate,
      'target_instant_utc': ?instance.targetInstantUtc?.toIso8601String(),
      'display_format': _$DisplayFormatEnumMap[instance.displayFormat]!,
      'working_days_only': instance.workingDaysOnly,
      'workweek': instance.workweek,
      'shared': instance.shared,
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
