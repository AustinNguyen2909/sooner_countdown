// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Recurrence _$RecurrenceFromJson(Map<String, dynamic> json) => _Recurrence(
  freq: $enumDecode(_$RecurrenceFreqEnumMap, json['freq']),
  interval: (json['interval'] as num?)?.toInt() ?? 1,
  byMonthDay: (json['by_month_day'] as num?)?.toInt(),
  byMonth: (json['by_month'] as num?)?.toInt(),
  byWeekday: (json['by_weekday'] as num?)?.toInt(),
);

Map<String, dynamic> _$RecurrenceToJson(_Recurrence instance) =>
    <String, dynamic>{
      'freq': _$RecurrenceFreqEnumMap[instance.freq]!,
      'interval': instance.interval,
      'by_month_day': ?instance.byMonthDay,
      'by_month': ?instance.byMonth,
      'by_weekday': ?instance.byWeekday,
    };

const _$RecurrenceFreqEnumMap = {
  RecurrenceFreq.daily: 'daily',
  RecurrenceFreq.weekly: 'weekly',
  RecurrenceFreq.monthly: 'monthly',
  RecurrenceFreq.yearly: 'yearly',
};
