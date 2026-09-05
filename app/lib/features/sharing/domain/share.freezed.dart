// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'share.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Share {

 String get id; String get eventId; String get ownerId; String get joinCode; DateTime get createdAt; DateTime? get revokedAt; List<ShareMember> get members;
/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareCopyWith<Share> get copyWith => _$ShareCopyWithImpl<Share>(this as Share, _$identity);

  /// Serializes this Share to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Share;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Share&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.eventId, _this.eventId) || other.eventId == _this.eventId)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.joinCode, _this.joinCode) || other.joinCode == _this.joinCode)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.revokedAt, _this.revokedAt) || other.revokedAt == _this.revokedAt)&&const DeepCollectionEquality().equals(other.members, _this.members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Share;
  return Object.hash(runtimeType,_this.id,_this.eventId,_this.ownerId,_this.joinCode,_this.createdAt,_this.revokedAt,const DeepCollectionEquality().hash(_this.members));
}

@override
String toString() {
  final _this = this as Share;
  return 'Share(id: ${_this.id}, eventId: ${_this.eventId}, ownerId: ${_this.ownerId}, joinCode: ${_this.joinCode}, createdAt: ${_this.createdAt}, revokedAt: ${_this.revokedAt}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $ShareCopyWith<$Res>  {
  factory $ShareCopyWith(Share value, $Res Function(Share) _then) = _$ShareCopyWithImpl;
@useResult
$Res call({
 String id, String eventId, String ownerId, String joinCode, DateTime createdAt, DateTime? revokedAt, List<ShareMember> members
});




}
/// @nodoc
class _$ShareCopyWithImpl<$Res>
    implements $ShareCopyWith<$Res> {
  _$ShareCopyWithImpl(this._self, this._then);

  final Share _self;
  final $Res Function(Share) _then;

/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? eventId = null,Object? ownerId = null,Object? joinCode = null,Object? createdAt = null,Object? revokedAt = freezed,Object? members = null,}) {
  return _then(Share(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,joinCode: null == joinCode ? _self.joinCode : joinCode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<ShareMember>,
  ));
}

}


/// Adds pattern-matching-related methods to [Share].
extension SharePatterns on Share {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Share value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Share() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Share value)  $default,){
final _that = this;
switch (_that) {
case _Share():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Share value)?  $default,){
final _that = this;
switch (_that) {
case _Share() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String eventId,  String ownerId,  String joinCode,  DateTime createdAt,  DateTime? revokedAt,  List<ShareMember> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Share() when $default != null:
return $default(_that.id,_that.eventId,_that.ownerId,_that.joinCode,_that.createdAt,_that.revokedAt,_that.members);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String eventId,  String ownerId,  String joinCode,  DateTime createdAt,  DateTime? revokedAt,  List<ShareMember> members)  $default,) {final _that = this;
switch (_that) {
case _Share():
return $default(_that.id,_that.eventId,_that.ownerId,_that.joinCode,_that.createdAt,_that.revokedAt,_that.members);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String eventId,  String ownerId,  String joinCode,  DateTime createdAt,  DateTime? revokedAt,  List<ShareMember> members)?  $default,) {final _that = this;
switch (_that) {
case _Share() when $default != null:
return $default(_that.id,_that.eventId,_that.ownerId,_that.joinCode,_that.createdAt,_that.revokedAt,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Share extends Share {
  const _Share({required this.id, required this.eventId, required this.ownerId, required this.joinCode, required this.createdAt, this.revokedAt,  List<ShareMember> members = const <ShareMember>[]}): _members = members,super._();
  factory _Share.fromJson(Map<String, dynamic> json) => _$ShareFromJson(json);

@override final  String id;
@override final  String eventId;
@override final  String ownerId;
@override final  String joinCode;
@override final  DateTime createdAt;
@override final  DateTime? revokedAt;
 final  List<ShareMember> _members;
@override@JsonKey() List<ShareMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShareCopyWith<_Share> get copyWith => __$ShareCopyWithImpl<_Share>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShareToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Share&&(identical(other.id, id) || other.id == id)&&(identical(other.eventId, eventId) || other.eventId == eventId)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.joinCode, joinCode) || other.joinCode == joinCode)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.revokedAt, revokedAt) || other.revokedAt == revokedAt)&&const DeepCollectionEquality().equals(other.members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,eventId,ownerId,joinCode,createdAt,revokedAt,const DeepCollectionEquality().hash(_members));
}

@override
String toString() {
    return 'Share(id: $id, eventId: $eventId, ownerId: $ownerId, joinCode: $joinCode, createdAt: $createdAt, revokedAt: $revokedAt, members: $members)';
}


}

/// @nodoc
abstract mixin class _$ShareCopyWith<$Res> implements $ShareCopyWith<$Res> {
  factory _$ShareCopyWith(_Share value, $Res Function(_Share) _then) = __$ShareCopyWithImpl;
@override @useResult
$Res call({
 String id, String eventId, String ownerId, String joinCode, DateTime createdAt, DateTime? revokedAt, List<ShareMember> members
});




}
/// @nodoc
class __$ShareCopyWithImpl<$Res>
    implements _$ShareCopyWith<$Res> {
  __$ShareCopyWithImpl(this._self, this._then);

  final _Share _self;
  final $Res Function(_Share) _then;

/// Create a copy of Share
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? eventId = null,Object? ownerId = null,Object? joinCode = null,Object? createdAt = null,Object? revokedAt = freezed,Object? members = null,}) {
  return _then(_Share(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,eventId: null == eventId ? _self.eventId : eventId // ignore: cast_nullable_to_non_nullable
as String,ownerId: null == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String,joinCode: null == joinCode ? _self.joinCode : joinCode // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,revokedAt: freezed == revokedAt ? _self.revokedAt : revokedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<ShareMember>,
  ));
}


}


/// @nodoc
mixin _$ShareMember {

 String get shareId; String get userId; String? get displayName;/// A single emoji. Reactions are last-write-wins per member (§12.4).
 String? get reaction; DateTime? get joinedAt;
/// Create a copy of ShareMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShareMemberCopyWith<ShareMember> get copyWith => _$ShareMemberCopyWithImpl<ShareMember>(this as ShareMember, _$identity);

  /// Serializes this ShareMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ShareMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ShareMember&&(identical(other.shareId, _this.shareId) || other.shareId == _this.shareId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.reaction, _this.reaction) || other.reaction == _this.reaction)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ShareMember;
  return Object.hash(runtimeType,_this.shareId,_this.userId,_this.displayName,_this.reaction,_this.joinedAt);
}

@override
String toString() {
  final _this = this as ShareMember;
  return 'ShareMember(shareId: ${_this.shareId}, userId: ${_this.userId}, displayName: ${_this.displayName}, reaction: ${_this.reaction}, joinedAt: ${_this.joinedAt})';
}


}

/// @nodoc
abstract mixin class $ShareMemberCopyWith<$Res>  {
  factory $ShareMemberCopyWith(ShareMember value, $Res Function(ShareMember) _then) = _$ShareMemberCopyWithImpl;
@useResult
$Res call({
 String shareId, String userId, String? displayName, String? reaction, DateTime? joinedAt
});




}
/// @nodoc
class _$ShareMemberCopyWithImpl<$Res>
    implements $ShareMemberCopyWith<$Res> {
  _$ShareMemberCopyWithImpl(this._self, this._then);

  final ShareMember _self;
  final $Res Function(ShareMember) _then;

/// Create a copy of ShareMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shareId = null,Object? userId = null,Object? displayName = freezed,Object? reaction = freezed,Object? joinedAt = freezed,}) {
  return _then(ShareMember(
shareId: null == shareId ? _self.shareId : shareId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,reaction: freezed == reaction ? _self.reaction : reaction // ignore: cast_nullable_to_non_nullable
as String?,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ShareMember].
extension ShareMemberPatterns on ShareMember {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ShareMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ShareMember() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ShareMember value)  $default,){
final _that = this;
switch (_that) {
case _ShareMember():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ShareMember value)?  $default,){
final _that = this;
switch (_that) {
case _ShareMember() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String shareId,  String userId,  String? displayName,  String? reaction,  DateTime? joinedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ShareMember() when $default != null:
return $default(_that.shareId,_that.userId,_that.displayName,_that.reaction,_that.joinedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String shareId,  String userId,  String? displayName,  String? reaction,  DateTime? joinedAt)  $default,) {final _that = this;
switch (_that) {
case _ShareMember():
return $default(_that.shareId,_that.userId,_that.displayName,_that.reaction,_that.joinedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String shareId,  String userId,  String? displayName,  String? reaction,  DateTime? joinedAt)?  $default,) {final _that = this;
switch (_that) {
case _ShareMember() when $default != null:
return $default(_that.shareId,_that.userId,_that.displayName,_that.reaction,_that.joinedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ShareMember implements ShareMember {
  const _ShareMember({required this.shareId, required this.userId, this.displayName, this.reaction, this.joinedAt});
  factory _ShareMember.fromJson(Map<String, dynamic> json) => _$ShareMemberFromJson(json);

@override final  String shareId;
@override final  String userId;
@override final  String? displayName;
/// A single emoji. Reactions are last-write-wins per member (§12.4).
@override final  String? reaction;
@override final  DateTime? joinedAt;

/// Create a copy of ShareMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShareMemberCopyWith<_ShareMember> get copyWith => __$ShareMemberCopyWithImpl<_ShareMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShareMemberToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ShareMember&&(identical(other.shareId, shareId) || other.shareId == shareId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.reaction, reaction) || other.reaction == reaction)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,shareId,userId,displayName,reaction,joinedAt);
}

@override
String toString() {
    return 'ShareMember(shareId: $shareId, userId: $userId, displayName: $displayName, reaction: $reaction, joinedAt: $joinedAt)';
}


}

/// @nodoc
abstract mixin class _$ShareMemberCopyWith<$Res> implements $ShareMemberCopyWith<$Res> {
  factory _$ShareMemberCopyWith(_ShareMember value, $Res Function(_ShareMember) _then) = __$ShareMemberCopyWithImpl;
@override @useResult
$Res call({
 String shareId, String userId, String? displayName, String? reaction, DateTime? joinedAt
});




}
/// @nodoc
class __$ShareMemberCopyWithImpl<$Res>
    implements _$ShareMemberCopyWith<$Res> {
  __$ShareMemberCopyWithImpl(this._self, this._then);

  final _ShareMember _self;
  final $Res Function(_ShareMember) _then;

/// Create a copy of ShareMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shareId = null,Object? userId = null,Object? displayName = freezed,Object? reaction = freezed,Object? joinedAt = freezed,}) {
  return _then(_ShareMember(
shareId: null == shareId ? _self.shareId : shareId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,reaction: freezed == reaction ? _self.reaction : reaction // ignore: cast_nullable_to_non_nullable
as String?,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
