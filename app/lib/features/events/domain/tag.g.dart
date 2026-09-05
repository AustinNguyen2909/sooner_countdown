// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tag.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Tag _$TagFromJson(Map<String, dynamic> json) => _Tag(
  id: json['id'] as String,
  name: json['name'] as String,
  colour: (json['colour'] as num?)?.toInt() ?? 0xFF8E8E93,
  ownerId: json['owner_id'] as String?,
  deletedAt: json['deleted_at'] == null
      ? null
      : DateTime.parse(json['deleted_at'] as String),
);

Map<String, dynamic> _$TagToJson(_Tag instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'colour': instance.colour,
  'owner_id': ?instance.ownerId,
  'deleted_at': ?instance.deletedAt?.toIso8601String(),
};
