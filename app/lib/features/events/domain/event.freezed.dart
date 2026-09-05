// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Event {

/// UUID v7 — client-generated and time-ordered, which keeps index locality
/// on sync (§4.1).
 String get id; String get title; EventKind get kind; DateTime get createdAt; DateTime get updatedAt; String? get emoji;/// ARGB.
 int get colour;/// Set when [kind] is [EventKind.allDay]. Floating — no timezone.
 DateTime? get localDate;/// Set when [kind] is [EventKind.timed].
 DateTime? get instantUtc;/// IANA id of the zone the event was created in, so we can still show the
/// original local time after the user has travelled.
 String? get timeZone; Recurrence? get recurrence; String? get notes; DisplayFormat get displayFormat; bool get workingDaysOnly; int get workweek; List<ReminderOffset> get reminders; bool get isPinned; List<String> get tagIds;/// Soft-delete tombstone. A deleted event is retained so the deletion can
/// propagate to other devices (§6.3).
 DateTime? get deletedAt; String? get ownerId;/// Non-null once the event has been shared (§12).
 String? get shareId;/// Set when the event came from a device calendar; cleared, not deleted,
/// if the source event disappears (§22.5).
 String? get sourceCalendarId; String? get sourceEventId;
/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EventCopyWith<Event> get copyWith => _$EventCopyWithImpl<Event>(this as Event, _$identity);

  /// Serializes this Event to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Event;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Event&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.colour, _this.colour) || other.colour == _this.colour)&&(identical(other.localDate, _this.localDate) || other.localDate == _this.localDate)&&(identical(other.instantUtc, _this.instantUtc) || other.instantUtc == _this.instantUtc)&&(identical(other.timeZone, _this.timeZone) || other.timeZone == _this.timeZone)&&(identical(other.recurrence, _this.recurrence) || other.recurrence == _this.recurrence)&&(identical(other.notes, _this.notes) || other.notes == _this.notes)&&(identical(other.displayFormat, _this.displayFormat) || other.displayFormat == _this.displayFormat)&&(identical(other.workingDaysOnly, _this.workingDaysOnly) || other.workingDaysOnly == _this.workingDaysOnly)&&(identical(other.workweek, _this.workweek) || other.workweek == _this.workweek)&&const DeepCollectionEquality().equals(other.reminders, _this.reminders)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned)&&const DeepCollectionEquality().equals(other.tagIds, _this.tagIds)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt)&&(identical(other.ownerId, _this.ownerId) || other.ownerId == _this.ownerId)&&(identical(other.shareId, _this.shareId) || other.shareId == _this.shareId)&&(identical(other.sourceCalendarId, _this.sourceCalendarId) || other.sourceCalendarId == _this.sourceCalendarId)&&(identical(other.sourceEventId, _this.sourceEventId) || other.sourceEventId == _this.sourceEventId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Event;
  return Object.hashAll([runtimeType,_this.id,_this.title,_this.kind,_this.createdAt,_this.updatedAt,_this.emoji,_this.colour,_this.localDate,_this.instantUtc,_this.timeZone,_this.recurrence,_this.notes,_this.displayFormat,_this.workingDaysOnly,_this.workweek,const DeepCollectionEquality().hash(_this.reminders),_this.isPinned,const DeepCollectionEquality().hash(_this.tagIds),_this.deletedAt,_this.ownerId,_this.shareId,_this.sourceCalendarId,_this.sourceEventId]);
}

@override
String toString() {
  final _this = this as Event;
  return 'Event(id: ${_this.id}, title: ${_this.title}, kind: ${_this.kind}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, emoji: ${_this.emoji}, colour: ${_this.colour}, localDate: ${_this.localDate}, instantUtc: ${_this.instantUtc}, timeZone: ${_this.timeZone}, recurrence: ${_this.recurrence}, notes: ${_this.notes}, displayFormat: ${_this.displayFormat}, workingDaysOnly: ${_this.workingDaysOnly}, workweek: ${_this.workweek}, reminders: ${_this.reminders}, isPinned: ${_this.isPinned}, tagIds: ${_this.tagIds}, deletedAt: ${_this.deletedAt}, ownerId: ${_this.ownerId}, shareId: ${_this.shareId}, sourceCalendarId: ${_this.sourceCalendarId}, sourceEventId: ${_this.sourceEventId})';
}


}

/// @nodoc
abstract mixin class $EventCopyWith<$Res>  {
  factory $EventCopyWith(Event value, $Res Function(Event) _then) = _$EventCopyWithImpl;
@useResult
$Res call({
 String id, String title, EventKind kind, DateTime createdAt, DateTime updatedAt, String? emoji, int colour, DateTime? localDate, DateTime? instantUtc, String? timeZone, Recurrence? recurrence, String? notes, DisplayFormat displayFormat, bool workingDaysOnly, int workweek, List<ReminderOffset> reminders, bool isPinned, List<String> tagIds, DateTime? deletedAt, String? ownerId, String? shareId, String? sourceCalendarId, String? sourceEventId
});


$RecurrenceCopyWith<$Res>? get recurrence;

}
/// @nodoc
class _$EventCopyWithImpl<$Res>
    implements $EventCopyWith<$Res> {
  _$EventCopyWithImpl(this._self, this._then);

  final Event _self;
  final $Res Function(Event) _then;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? createdAt = null,Object? updatedAt = null,Object? emoji = freezed,Object? colour = null,Object? localDate = freezed,Object? instantUtc = freezed,Object? timeZone = freezed,Object? recurrence = freezed,Object? notes = freezed,Object? displayFormat = null,Object? workingDaysOnly = null,Object? workweek = null,Object? reminders = null,Object? isPinned = null,Object? tagIds = null,Object? deletedAt = freezed,Object? ownerId = freezed,Object? shareId = freezed,Object? sourceCalendarId = freezed,Object? sourceEventId = freezed,}) {
  return _then(Event(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EventKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,colour: null == colour ? _self.colour : colour // ignore: cast_nullable_to_non_nullable
as int,localDate: freezed == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as DateTime?,instantUtc: freezed == instantUtc ? _self.instantUtc : instantUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,timeZone: freezed == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String?,recurrence: freezed == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as Recurrence?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,displayFormat: null == displayFormat ? _self.displayFormat : displayFormat // ignore: cast_nullable_to_non_nullable
as DisplayFormat,workingDaysOnly: null == workingDaysOnly ? _self.workingDaysOnly : workingDaysOnly // ignore: cast_nullable_to_non_nullable
as bool,workweek: null == workweek ? _self.workweek : workweek // ignore: cast_nullable_to_non_nullable
as int,reminders: null == reminders ? _self.reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<ReminderOffset>,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,tagIds: null == tagIds ? _self.tagIds : tagIds // ignore: cast_nullable_to_non_nullable
as List<String>,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,shareId: freezed == shareId ? _self.shareId : shareId // ignore: cast_nullable_to_non_nullable
as String?,sourceCalendarId: freezed == sourceCalendarId ? _self.sourceCalendarId : sourceCalendarId // ignore: cast_nullable_to_non_nullable
as String?,sourceEventId: freezed == sourceEventId ? _self.sourceEventId : sourceEventId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<$Res>? get recurrence {
    if (_self.recurrence == null) {
    return null;
  }

  return $RecurrenceCopyWith<$Res>(_self.recurrence!, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}


/// Adds pattern-matching-related methods to [Event].
extension EventPatterns on Event {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Event value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Event() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Event value)  $default,){
final _that = this;
switch (_that) {
case _Event():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Event value)?  $default,){
final _that = this;
switch (_that) {
case _Event() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  EventKind kind,  DateTime createdAt,  DateTime updatedAt,  String? emoji,  int colour,  DateTime? localDate,  DateTime? instantUtc,  String? timeZone,  Recurrence? recurrence,  String? notes,  DisplayFormat displayFormat,  bool workingDaysOnly,  int workweek,  List<ReminderOffset> reminders,  bool isPinned,  List<String> tagIds,  DateTime? deletedAt,  String? ownerId,  String? shareId,  String? sourceCalendarId,  String? sourceEventId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Event() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.createdAt,_that.updatedAt,_that.emoji,_that.colour,_that.localDate,_that.instantUtc,_that.timeZone,_that.recurrence,_that.notes,_that.displayFormat,_that.workingDaysOnly,_that.workweek,_that.reminders,_that.isPinned,_that.tagIds,_that.deletedAt,_that.ownerId,_that.shareId,_that.sourceCalendarId,_that.sourceEventId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  EventKind kind,  DateTime createdAt,  DateTime updatedAt,  String? emoji,  int colour,  DateTime? localDate,  DateTime? instantUtc,  String? timeZone,  Recurrence? recurrence,  String? notes,  DisplayFormat displayFormat,  bool workingDaysOnly,  int workweek,  List<ReminderOffset> reminders,  bool isPinned,  List<String> tagIds,  DateTime? deletedAt,  String? ownerId,  String? shareId,  String? sourceCalendarId,  String? sourceEventId)  $default,) {final _that = this;
switch (_that) {
case _Event():
return $default(_that.id,_that.title,_that.kind,_that.createdAt,_that.updatedAt,_that.emoji,_that.colour,_that.localDate,_that.instantUtc,_that.timeZone,_that.recurrence,_that.notes,_that.displayFormat,_that.workingDaysOnly,_that.workweek,_that.reminders,_that.isPinned,_that.tagIds,_that.deletedAt,_that.ownerId,_that.shareId,_that.sourceCalendarId,_that.sourceEventId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  EventKind kind,  DateTime createdAt,  DateTime updatedAt,  String? emoji,  int colour,  DateTime? localDate,  DateTime? instantUtc,  String? timeZone,  Recurrence? recurrence,  String? notes,  DisplayFormat displayFormat,  bool workingDaysOnly,  int workweek,  List<ReminderOffset> reminders,  bool isPinned,  List<String> tagIds,  DateTime? deletedAt,  String? ownerId,  String? shareId,  String? sourceCalendarId,  String? sourceEventId)?  $default,) {final _that = this;
switch (_that) {
case _Event() when $default != null:
return $default(_that.id,_that.title,_that.kind,_that.createdAt,_that.updatedAt,_that.emoji,_that.colour,_that.localDate,_that.instantUtc,_that.timeZone,_that.recurrence,_that.notes,_that.displayFormat,_that.workingDaysOnly,_that.workweek,_that.reminders,_that.isPinned,_that.tagIds,_that.deletedAt,_that.ownerId,_that.shareId,_that.sourceCalendarId,_that.sourceEventId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Event extends Event {
  const _Event({required this.id, required this.title, required this.kind, required this.createdAt, required this.updatedAt, this.emoji, this.colour = 0xFF2F6FED, this.localDate, this.instantUtc, this.timeZone, this.recurrence, this.notes, this.displayFormat = DisplayFormat.auto, this.workingDaysOnly = false, this.workweek = 31,  List<ReminderOffset> reminders = const <ReminderOffset>[], this.isPinned = false,  List<String> tagIds = const <String>[], this.deletedAt, this.ownerId, this.shareId, this.sourceCalendarId, this.sourceEventId}): _reminders = reminders,_tagIds = tagIds,super._();
  factory _Event.fromJson(Map<String, dynamic> json) => _$EventFromJson(json);

/// UUID v7 — client-generated and time-ordered, which keeps index locality
/// on sync (§4.1).
@override final  String id;
@override final  String title;
@override final  EventKind kind;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? emoji;
/// ARGB.
@override@JsonKey() final  int colour;
/// Set when [kind] is [EventKind.allDay]. Floating — no timezone.
@override final  DateTime? localDate;
/// Set when [kind] is [EventKind.timed].
@override final  DateTime? instantUtc;
/// IANA id of the zone the event was created in, so we can still show the
/// original local time after the user has travelled.
@override final  String? timeZone;
@override final  Recurrence? recurrence;
@override final  String? notes;
@override@JsonKey() final  DisplayFormat displayFormat;
@override@JsonKey() final  bool workingDaysOnly;
@override@JsonKey() final  int workweek;
 final  List<ReminderOffset> _reminders;
@override@JsonKey() List<ReminderOffset> get reminders {
  if (_reminders is EqualUnmodifiableListView) return _reminders;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reminders);
}

@override@JsonKey() final  bool isPinned;
 final  List<String> _tagIds;
@override@JsonKey() List<String> get tagIds {
  if (_tagIds is EqualUnmodifiableListView) return _tagIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tagIds);
}

/// Soft-delete tombstone. A deleted event is retained so the deletion can
/// propagate to other devices (§6.3).
@override final  DateTime? deletedAt;
@override final  String? ownerId;
/// Non-null once the event has been shared (§12).
@override final  String? shareId;
/// Set when the event came from a device calendar; cleared, not deleted,
/// if the source event disappears (§22.5).
@override final  String? sourceCalendarId;
@override final  String? sourceEventId;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EventCopyWith<_Event> get copyWith => __$EventCopyWithImpl<_Event>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Event&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.colour, colour) || other.colour == colour)&&(identical(other.localDate, localDate) || other.localDate == localDate)&&(identical(other.instantUtc, instantUtc) || other.instantUtc == instantUtc)&&(identical(other.timeZone, timeZone) || other.timeZone == timeZone)&&(identical(other.recurrence, recurrence) || other.recurrence == recurrence)&&(identical(other.notes, notes) || other.notes == notes)&&(identical(other.displayFormat, displayFormat) || other.displayFormat == displayFormat)&&(identical(other.workingDaysOnly, workingDaysOnly) || other.workingDaysOnly == workingDaysOnly)&&(identical(other.workweek, workweek) || other.workweek == workweek)&&const DeepCollectionEquality().equals(other.reminders, _reminders)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&const DeepCollectionEquality().equals(other.tagIds, _tagIds)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt)&&(identical(other.ownerId, ownerId) || other.ownerId == ownerId)&&(identical(other.shareId, shareId) || other.shareId == shareId)&&(identical(other.sourceCalendarId, sourceCalendarId) || other.sourceCalendarId == sourceCalendarId)&&(identical(other.sourceEventId, sourceEventId) || other.sourceEventId == sourceEventId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,title,kind,createdAt,updatedAt,emoji,colour,localDate,instantUtc,timeZone,recurrence,notes,displayFormat,workingDaysOnly,workweek,const DeepCollectionEquality().hash(_reminders),isPinned,const DeepCollectionEquality().hash(_tagIds),deletedAt,ownerId,shareId,sourceCalendarId,sourceEventId]);
}

@override
String toString() {
    return 'Event(id: $id, title: $title, kind: $kind, createdAt: $createdAt, updatedAt: $updatedAt, emoji: $emoji, colour: $colour, localDate: $localDate, instantUtc: $instantUtc, timeZone: $timeZone, recurrence: $recurrence, notes: $notes, displayFormat: $displayFormat, workingDaysOnly: $workingDaysOnly, workweek: $workweek, reminders: $reminders, isPinned: $isPinned, tagIds: $tagIds, deletedAt: $deletedAt, ownerId: $ownerId, shareId: $shareId, sourceCalendarId: $sourceCalendarId, sourceEventId: $sourceEventId)';
}


}

/// @nodoc
abstract mixin class _$EventCopyWith<$Res> implements $EventCopyWith<$Res> {
  factory _$EventCopyWith(_Event value, $Res Function(_Event) _then) = __$EventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, EventKind kind, DateTime createdAt, DateTime updatedAt, String? emoji, int colour, DateTime? localDate, DateTime? instantUtc, String? timeZone, Recurrence? recurrence, String? notes, DisplayFormat displayFormat, bool workingDaysOnly, int workweek, List<ReminderOffset> reminders, bool isPinned, List<String> tagIds, DateTime? deletedAt, String? ownerId, String? shareId, String? sourceCalendarId, String? sourceEventId
});


@override $RecurrenceCopyWith<$Res>? get recurrence;

}
/// @nodoc
class __$EventCopyWithImpl<$Res>
    implements _$EventCopyWith<$Res> {
  __$EventCopyWithImpl(this._self, this._then);

  final _Event _self;
  final $Res Function(_Event) _then;

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? kind = null,Object? createdAt = null,Object? updatedAt = null,Object? emoji = freezed,Object? colour = null,Object? localDate = freezed,Object? instantUtc = freezed,Object? timeZone = freezed,Object? recurrence = freezed,Object? notes = freezed,Object? displayFormat = null,Object? workingDaysOnly = null,Object? workweek = null,Object? reminders = null,Object? isPinned = null,Object? tagIds = null,Object? deletedAt = freezed,Object? ownerId = freezed,Object? shareId = freezed,Object? sourceCalendarId = freezed,Object? sourceEventId = freezed,}) {
  return _then(_Event(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EventKind,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,colour: null == colour ? _self.colour : colour // ignore: cast_nullable_to_non_nullable
as int,localDate: freezed == localDate ? _self.localDate : localDate // ignore: cast_nullable_to_non_nullable
as DateTime?,instantUtc: freezed == instantUtc ? _self.instantUtc : instantUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,timeZone: freezed == timeZone ? _self.timeZone : timeZone // ignore: cast_nullable_to_non_nullable
as String?,recurrence: freezed == recurrence ? _self.recurrence : recurrence // ignore: cast_nullable_to_non_nullable
as Recurrence?,notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as String?,displayFormat: null == displayFormat ? _self.displayFormat : displayFormat // ignore: cast_nullable_to_non_nullable
as DisplayFormat,workingDaysOnly: null == workingDaysOnly ? _self.workingDaysOnly : workingDaysOnly // ignore: cast_nullable_to_non_nullable
as bool,workweek: null == workweek ? _self.workweek : workweek // ignore: cast_nullable_to_non_nullable
as int,reminders: null == reminders ? _self._reminders : reminders // ignore: cast_nullable_to_non_nullable
as List<ReminderOffset>,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,tagIds: null == tagIds ? _self._tagIds : tagIds // ignore: cast_nullable_to_non_nullable
as List<String>,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,ownerId: freezed == ownerId ? _self.ownerId : ownerId // ignore: cast_nullable_to_non_nullable
as String?,shareId: freezed == shareId ? _self.shareId : shareId // ignore: cast_nullable_to_non_nullable
as String?,sourceCalendarId: freezed == sourceCalendarId ? _self.sourceCalendarId : sourceCalendarId // ignore: cast_nullable_to_non_nullable
as String?,sourceEventId: freezed == sourceEventId ? _self.sourceEventId : sourceEventId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of Event
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<$Res>? get recurrence {
    if (_self.recurrence == null) {
    return null;
  }

  return $RecurrenceCopyWith<$Res>(_self.recurrence!, (value) {
    return _then(_self.copyWith(recurrence: value));
  });
}
}


/// @nodoc
mixin _$ReminderOffset {

 ReminderKind get kind;/// Minutes before the occurrence. Only read when [kind] is
/// [ReminderKind.custom]; premium.
 int? get customMinutesBefore;
/// Create a copy of ReminderOffset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReminderOffsetCopyWith<ReminderOffset> get copyWith => _$ReminderOffsetCopyWithImpl<ReminderOffset>(this as ReminderOffset, _$identity);

  /// Serializes this ReminderOffset to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReminderOffset;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReminderOffset&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.customMinutesBefore, _this.customMinutesBefore) || other.customMinutesBefore == _this.customMinutesBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReminderOffset;
  return Object.hash(runtimeType,_this.kind,_this.customMinutesBefore);
}

@override
String toString() {
  final _this = this as ReminderOffset;
  return 'ReminderOffset(kind: ${_this.kind}, customMinutesBefore: ${_this.customMinutesBefore})';
}


}

/// @nodoc
abstract mixin class $ReminderOffsetCopyWith<$Res>  {
  factory $ReminderOffsetCopyWith(ReminderOffset value, $Res Function(ReminderOffset) _then) = _$ReminderOffsetCopyWithImpl;
@useResult
$Res call({
 ReminderKind kind, int? customMinutesBefore
});




}
/// @nodoc
class _$ReminderOffsetCopyWithImpl<$Res>
    implements $ReminderOffsetCopyWith<$Res> {
  _$ReminderOffsetCopyWithImpl(this._self, this._then);

  final ReminderOffset _self;
  final $Res Function(ReminderOffset) _then;

/// Create a copy of ReminderOffset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? customMinutesBefore = freezed,}) {
  return _then(ReminderOffset(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ReminderKind,customMinutesBefore: freezed == customMinutesBefore ? _self.customMinutesBefore : customMinutesBefore // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [ReminderOffset].
extension ReminderOffsetPatterns on ReminderOffset {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReminderOffset value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReminderOffset() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReminderOffset value)  $default,){
final _that = this;
switch (_that) {
case _ReminderOffset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReminderOffset value)?  $default,){
final _that = this;
switch (_that) {
case _ReminderOffset() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReminderKind kind,  int? customMinutesBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReminderOffset() when $default != null:
return $default(_that.kind,_that.customMinutesBefore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReminderKind kind,  int? customMinutesBefore)  $default,) {final _that = this;
switch (_that) {
case _ReminderOffset():
return $default(_that.kind,_that.customMinutesBefore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReminderKind kind,  int? customMinutesBefore)?  $default,) {final _that = this;
switch (_that) {
case _ReminderOffset() when $default != null:
return $default(_that.kind,_that.customMinutesBefore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReminderOffset extends ReminderOffset {
  const _ReminderOffset({required this.kind, this.customMinutesBefore}): super._();
  factory _ReminderOffset.fromJson(Map<String, dynamic> json) => _$ReminderOffsetFromJson(json);

@override final  ReminderKind kind;
/// Minutes before the occurrence. Only read when [kind] is
/// [ReminderKind.custom]; premium.
@override final  int? customMinutesBefore;

/// Create a copy of ReminderOffset
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReminderOffsetCopyWith<_ReminderOffset> get copyWith => __$ReminderOffsetCopyWithImpl<_ReminderOffset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReminderOffsetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReminderOffset&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.customMinutesBefore, customMinutesBefore) || other.customMinutesBefore == customMinutesBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,customMinutesBefore);
}

@override
String toString() {
    return 'ReminderOffset(kind: $kind, customMinutesBefore: $customMinutesBefore)';
}


}

/// @nodoc
abstract mixin class _$ReminderOffsetCopyWith<$Res> implements $ReminderOffsetCopyWith<$Res> {
  factory _$ReminderOffsetCopyWith(_ReminderOffset value, $Res Function(_ReminderOffset) _then) = __$ReminderOffsetCopyWithImpl;
@override @useResult
$Res call({
 ReminderKind kind, int? customMinutesBefore
});




}
/// @nodoc
class __$ReminderOffsetCopyWithImpl<$Res>
    implements _$ReminderOffsetCopyWith<$Res> {
  __$ReminderOffsetCopyWithImpl(this._self, this._then);

  final _ReminderOffset _self;
  final $Res Function(_ReminderOffset) _then;

/// Create a copy of ReminderOffset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? customMinutesBefore = freezed,}) {
  return _then(_ReminderOffset(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ReminderKind,customMinutesBefore: freezed == customMinutesBefore ? _self.customMinutesBefore : customMinutesBefore // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
