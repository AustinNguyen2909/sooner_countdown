// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'share.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Share _$ShareFromJson(Map<String, dynamic> json) => _Share(
  id: json['id'] as String,
  eventId: json['event_id'] as String,
  ownerId: json['owner_id'] as String,
  joinCode: json['join_code'] as String,
  createdAt: DateTime.parse(json['created_at'] as String),
  revokedAt: json['revoked_at'] == null
      ? null
      : DateTime.parse(json['revoked_at'] as String),
  members:
      (json['members'] as List<dynamic>?)
          ?.map((e) => ShareMember.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ShareMember>[],
);

Map<String, dynamic> _$ShareToJson(_Share instance) => <String, dynamic>{
  'id': instance.id,
  'event_id': instance.eventId,
  'owner_id': instance.ownerId,
  'join_code': instance.joinCode,
  'created_at': instance.createdAt.toIso8601String(),
  'revoked_at': ?instance.revokedAt?.toIso8601String(),
  'members': instance.members.map((e) => e.toJson()).toList(),
};

_ShareMember _$ShareMemberFromJson(Map<String, dynamic> json) => _ShareMember(
  shareId: json['share_id'] as String,
  userId: json['user_id'] as String,
  displayName: json['display_name'] as String?,
  reaction: json['reaction'] as String?,
  joinedAt: json['joined_at'] == null
      ? null
      : DateTime.parse(json['joined_at'] as String),
);

Map<String, dynamic> _$ShareMemberToJson(_ShareMember instance) =>
    <String, dynamic>{
      'share_id': instance.shareId,
      'user_id': instance.userId,
      'display_name': ?instance.displayName,
      'reaction': ?instance.reaction,
      'joined_at': ?instance.joinedAt?.toIso8601String(),
    };
