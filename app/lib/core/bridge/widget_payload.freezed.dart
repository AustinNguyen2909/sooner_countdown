// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'widget_payload.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WidgetPayload {

 int get v; DateTime get writtenAt; String get locale; List<WidgetPayloadEvent> get events;
/// Create a copy of WidgetPayload
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WidgetPayloadCopyWith<WidgetPayload> get copyWith => _$WidgetPayloadCopyWithImpl<WidgetPayload>(this as WidgetPayload, _$identity);

  /// Serializes this WidgetPayload to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WidgetPayload;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WidgetPayload&&(identical(other.v, _this.v) || other.v == _this.v)&&(identical(other.writtenAt, _this.writtenAt) || other.writtenAt == _this.writtenAt)&&(identical(other.locale, _this.locale) || other.locale == _this.locale)&&const DeepCollectionEquality().equals(other.events, _this.events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WidgetPayload;
  return Object.hash(runtimeType,_this.v,_this.writtenAt,_this.locale,const DeepCollectionEquality().hash(_this.events));
}

@override
String toString() {
  final _this = this as WidgetPayload;
  return 'WidgetPayload(v: ${_this.v}, writtenAt: ${_this.writtenAt}, locale: ${_this.locale}, events: ${_this.events})';
}


}

/// @nodoc
abstract mixin class $WidgetPayloadCopyWith<$Res>  {
  factory $WidgetPayloadCopyWith(WidgetPayload value, $Res Function(WidgetPayload) _then) = _$WidgetPayloadCopyWithImpl;
@useResult
$Res call({
 int v, DateTime writtenAt, String locale, List<WidgetPayloadEvent> events
});




}
/// @nodoc
class _$WidgetPayloadCopyWithImpl<$Res>
    implements $WidgetPayloadCopyWith<$Res> {
  _$WidgetPayloadCopyWithImpl(this._self, this._then);

  final WidgetPayload _self;
  final $Res Function(WidgetPayload) _then;

/// Create a copy of WidgetPayload
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? v = null,Object? writtenAt = null,Object? locale = null,Object? events = null,}) {
  return _then(WidgetPayload(
v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as int,writtenAt: null == writtenAt ? _self.writtenAt : writtenAt // ignore: cast_nullable_to_non_nullable
as DateTime,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<WidgetPayloadEvent>,
  ));
}

}


/// Adds pattern-matching-related methods to [WidgetPayload].
extension WidgetPayloadPatterns on WidgetPayload {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WidgetPayload value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WidgetPayload() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WidgetPayload value)  $default,){
final _that = this;
switch (_that) {
case _WidgetPayload():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WidgetPayload value)?  $default,){
final _that = this;
switch (_that) {
case _WidgetPayload() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int v,  DateTime writtenAt,  String locale,  List<WidgetPayloadEvent> events)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WidgetPayload() when $default != null:
return $default(_that.v,_that.writtenAt,_that.locale,_that.events);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int v,  DateTime writtenAt,  String locale,  List<WidgetPayloadEvent> events)  $default,) {final _that = this;
switch (_that) {
case _WidgetPayload():
return $default(_that.v,_that.writtenAt,_that.locale,_that.events);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int v,  DateTime writtenAt,  String locale,  List<WidgetPayloadEvent> events)?  $default,) {final _that = this;
switch (_that) {
case _WidgetPayload() when $default != null:
return $default(_that.v,_that.writtenAt,_that.locale,_that.events);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WidgetPayload implements WidgetPayload {
  const _WidgetPayload({this.v = kWidgetPayloadVersion, required this.writtenAt, required this.locale, required  List<WidgetPayloadEvent> events}): _events = events;
  factory _WidgetPayload.fromJson(Map<String, dynamic> json) => _$WidgetPayloadFromJson(json);

@override@JsonKey() final  int v;
@override final  DateTime writtenAt;
@override final  String locale;
 final  List<WidgetPayloadEvent> _events;
@override List<WidgetPayloadEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}


/// Create a copy of WidgetPayload
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WidgetPayloadCopyWith<_WidgetPayload> get copyWith => __$WidgetPayloadCopyWithImpl<_WidgetPayload>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WidgetPayloadToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WidgetPayload&&(identical(other.v, v) || other.v == v)&&(identical(other.writtenAt, writtenAt) || other.writtenAt == writtenAt)&&(identical(other.locale, locale) || other.locale == locale)&&const DeepCollectionEquality().equals(other.events, _events));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,v,writtenAt,locale,const DeepCollectionEquality().hash(_events));
}

@override
String toString() {
    return 'WidgetPayload(v: $v, writtenAt: $writtenAt, locale: $locale, events: $events)';
}


}

/// @nodoc
abstract mixin class _$WidgetPayloadCopyWith<$Res> implements $WidgetPayloadCopyWith<$Res> {
  factory _$WidgetPayloadCopyWith(_WidgetPayload value, $Res Function(_WidgetPayload) _then) = __$WidgetPayloadCopyWithImpl;
@override @useResult
$Res call({
 int v, DateTime writtenAt, String locale, List<WidgetPayloadEvent> events
});




}
/// @nodoc
class __$WidgetPayloadCopyWithImpl<$Res>
    implements _$WidgetPayloadCopyWith<$Res> {
  __$WidgetPayloadCopyWithImpl(this._self, this._then);

  final _WidgetPayload _self;
  final $Res Function(_WidgetPayload) _then;

/// Create a copy of WidgetPayload
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? v = null,Object? writtenAt = null,Object? locale = null,Object? events = null,}) {
  return _then(_WidgetPayload(
v: null == v ? _self.v : v // ignore: cast_nullable_to_non_nullable
as int,writtenAt: null == writtenAt ? _self.writtenAt : writtenAt // ignore: cast_nullable_to_non_nullable
as DateTime,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<WidgetPayloadEvent>,
  ));
}


}


/// @nodoc
mixin _$WidgetPayloadEvent {

 String get id; String get title; int get colour; EventKind get kind; String? get emoji;/// Absolute targets only — never a precomputed countdown value.
///
/// If we wrote `daysLeft: 52`, the widget would display 52 forever until
/// the app next ran. The widget must be able to derive the correct number
/// itself at any future moment. This rule is absolute (§9.2, §9.7).
 String? get targetLocalDate; DateTime? get targetInstantUtc; DisplayFormat get displayFormat; bool get workingDaysOnly; int get workweek; bool get shared;
/// Create a copy of WidgetPayloadEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WidgetPayloadEventCopyWith<WidgetPayloadEvent> get copyWith => _$WidgetPayloadEventCopyWithImpl<WidgetPayloadEvent>(this as WidgetPayloadEvent, _$identity);

  /// Serializes this WidgetPayloadEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as WidgetPayloadEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WidgetPayloadEvent&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.colour, _this.colour) || other.colour == _this.colour)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.emoji, _this.emoji) || other.emoji == _this.emoji)&&(identical(other.targetLocalDate, _this.targetLocalDate) || other.targetLocalDate == _this.targetLocalDate)&&(identical(other.targetInstantUtc, _this.targetInstantUtc) || other.targetInstantUtc == _this.targetInstantUtc)&&(identical(other.displayFormat, _this.displayFormat) || other.displayFormat == _this.displayFormat)&&(identical(other.workingDaysOnly, _this.workingDaysOnly) || other.workingDaysOnly == _this.workingDaysOnly)&&(identical(other.workweek, _this.workweek) || other.workweek == _this.workweek)&&(identical(other.shared, _this.shared) || other.shared == _this.shared));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WidgetPayloadEvent;
  return Object.hash(runtimeType,_this.id,_this.title,_this.colour,_this.kind,_this.emoji,_this.targetLocalDate,_this.targetInstantUtc,_this.displayFormat,_this.workingDaysOnly,_this.workweek,_this.shared);
}

@override
String toString() {
  final _this = this as WidgetPayloadEvent;
  return 'WidgetPayloadEvent(id: ${_this.id}, title: ${_this.title}, colour: ${_this.colour}, kind: ${_this.kind}, emoji: ${_this.emoji}, targetLocalDate: ${_this.targetLocalDate}, targetInstantUtc: ${_this.targetInstantUtc}, displayFormat: ${_this.displayFormat}, workingDaysOnly: ${_this.workingDaysOnly}, workweek: ${_this.workweek}, shared: ${_this.shared})';
}


}

/// @nodoc
abstract mixin class $WidgetPayloadEventCopyWith<$Res>  {
  factory $WidgetPayloadEventCopyWith(WidgetPayloadEvent value, $Res Function(WidgetPayloadEvent) _then) = _$WidgetPayloadEventCopyWithImpl;
@useResult
$Res call({
 String id, String title, int colour, EventKind kind, String? emoji, String? targetLocalDate, DateTime? targetInstantUtc, DisplayFormat displayFormat, bool workingDaysOnly, int workweek, bool shared
});




}
/// @nodoc
class _$WidgetPayloadEventCopyWithImpl<$Res>
    implements $WidgetPayloadEventCopyWith<$Res> {
  _$WidgetPayloadEventCopyWithImpl(this._self, this._then);

  final WidgetPayloadEvent _self;
  final $Res Function(WidgetPayloadEvent) _then;

/// Create a copy of WidgetPayloadEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? colour = null,Object? kind = null,Object? emoji = freezed,Object? targetLocalDate = freezed,Object? targetInstantUtc = freezed,Object? displayFormat = null,Object? workingDaysOnly = null,Object? workweek = null,Object? shared = null,}) {
  return _then(WidgetPayloadEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,colour: null == colour ? _self.colour : colour // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EventKind,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,targetLocalDate: freezed == targetLocalDate ? _self.targetLocalDate : targetLocalDate // ignore: cast_nullable_to_non_nullable
as String?,targetInstantUtc: freezed == targetInstantUtc ? _self.targetInstantUtc : targetInstantUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,displayFormat: null == displayFormat ? _self.displayFormat : displayFormat // ignore: cast_nullable_to_non_nullable
as DisplayFormat,workingDaysOnly: null == workingDaysOnly ? _self.workingDaysOnly : workingDaysOnly // ignore: cast_nullable_to_non_nullable
as bool,workweek: null == workweek ? _self.workweek : workweek // ignore: cast_nullable_to_non_nullable
as int,shared: null == shared ? _self.shared : shared // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [WidgetPayloadEvent].
extension WidgetPayloadEventPatterns on WidgetPayloadEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WidgetPayloadEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WidgetPayloadEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WidgetPayloadEvent value)  $default,){
final _that = this;
switch (_that) {
case _WidgetPayloadEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WidgetPayloadEvent value)?  $default,){
final _that = this;
switch (_that) {
case _WidgetPayloadEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  int colour,  EventKind kind,  String? emoji,  String? targetLocalDate,  DateTime? targetInstantUtc,  DisplayFormat displayFormat,  bool workingDaysOnly,  int workweek,  bool shared)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WidgetPayloadEvent() when $default != null:
return $default(_that.id,_that.title,_that.colour,_that.kind,_that.emoji,_that.targetLocalDate,_that.targetInstantUtc,_that.displayFormat,_that.workingDaysOnly,_that.workweek,_that.shared);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  int colour,  EventKind kind,  String? emoji,  String? targetLocalDate,  DateTime? targetInstantUtc,  DisplayFormat displayFormat,  bool workingDaysOnly,  int workweek,  bool shared)  $default,) {final _that = this;
switch (_that) {
case _WidgetPayloadEvent():
return $default(_that.id,_that.title,_that.colour,_that.kind,_that.emoji,_that.targetLocalDate,_that.targetInstantUtc,_that.displayFormat,_that.workingDaysOnly,_that.workweek,_that.shared);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  int colour,  EventKind kind,  String? emoji,  String? targetLocalDate,  DateTime? targetInstantUtc,  DisplayFormat displayFormat,  bool workingDaysOnly,  int workweek,  bool shared)?  $default,) {final _that = this;
switch (_that) {
case _WidgetPayloadEvent() when $default != null:
return $default(_that.id,_that.title,_that.colour,_that.kind,_that.emoji,_that.targetLocalDate,_that.targetInstantUtc,_that.displayFormat,_that.workingDaysOnly,_that.workweek,_that.shared);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WidgetPayloadEvent implements WidgetPayloadEvent {
  const _WidgetPayloadEvent({required this.id, required this.title, required this.colour, required this.kind, this.emoji, this.targetLocalDate, this.targetInstantUtc, this.displayFormat = DisplayFormat.auto, this.workingDaysOnly = false, this.workweek = 31, this.shared = false});
  factory _WidgetPayloadEvent.fromJson(Map<String, dynamic> json) => _$WidgetPayloadEventFromJson(json);

@override final  String id;
@override final  String title;
@override final  int colour;
@override final  EventKind kind;
@override final  String? emoji;
/// Absolute targets only — never a precomputed countdown value.
///
/// If we wrote `daysLeft: 52`, the widget would display 52 forever until
/// the app next ran. The widget must be able to derive the correct number
/// itself at any future moment. This rule is absolute (§9.2, §9.7).
@override final  String? targetLocalDate;
@override final  DateTime? targetInstantUtc;
@override@JsonKey() final  DisplayFormat displayFormat;
@override@JsonKey() final  bool workingDaysOnly;
@override@JsonKey() final  int workweek;
@override@JsonKey() final  bool shared;

/// Create a copy of WidgetPayloadEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WidgetPayloadEventCopyWith<_WidgetPayloadEvent> get copyWith => __$WidgetPayloadEventCopyWithImpl<_WidgetPayloadEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WidgetPayloadEventToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WidgetPayloadEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.colour, colour) || other.colour == colour)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.emoji, emoji) || other.emoji == emoji)&&(identical(other.targetLocalDate, targetLocalDate) || other.targetLocalDate == targetLocalDate)&&(identical(other.targetInstantUtc, targetInstantUtc) || other.targetInstantUtc == targetInstantUtc)&&(identical(other.displayFormat, displayFormat) || other.displayFormat == displayFormat)&&(identical(other.workingDaysOnly, workingDaysOnly) || other.workingDaysOnly == workingDaysOnly)&&(identical(other.workweek, workweek) || other.workweek == workweek)&&(identical(other.shared, shared) || other.shared == shared));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,title,colour,kind,emoji,targetLocalDate,targetInstantUtc,displayFormat,workingDaysOnly,workweek,shared);
}

@override
String toString() {
    return 'WidgetPayloadEvent(id: $id, title: $title, colour: $colour, kind: $kind, emoji: $emoji, targetLocalDate: $targetLocalDate, targetInstantUtc: $targetInstantUtc, displayFormat: $displayFormat, workingDaysOnly: $workingDaysOnly, workweek: $workweek, shared: $shared)';
}


}

/// @nodoc
abstract mixin class _$WidgetPayloadEventCopyWith<$Res> implements $WidgetPayloadEventCopyWith<$Res> {
  factory _$WidgetPayloadEventCopyWith(_WidgetPayloadEvent value, $Res Function(_WidgetPayloadEvent) _then) = __$WidgetPayloadEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, int colour, EventKind kind, String? emoji, String? targetLocalDate, DateTime? targetInstantUtc, DisplayFormat displayFormat, bool workingDaysOnly, int workweek, bool shared
});




}
/// @nodoc
class __$WidgetPayloadEventCopyWithImpl<$Res>
    implements _$WidgetPayloadEventCopyWith<$Res> {
  __$WidgetPayloadEventCopyWithImpl(this._self, this._then);

  final _WidgetPayloadEvent _self;
  final $Res Function(_WidgetPayloadEvent) _then;

/// Create a copy of WidgetPayloadEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? colour = null,Object? kind = null,Object? emoji = freezed,Object? targetLocalDate = freezed,Object? targetInstantUtc = freezed,Object? displayFormat = null,Object? workingDaysOnly = null,Object? workweek = null,Object? shared = null,}) {
  return _then(_WidgetPayloadEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,colour: null == colour ? _self.colour : colour // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as EventKind,emoji: freezed == emoji ? _self.emoji : emoji // ignore: cast_nullable_to_non_nullable
as String?,targetLocalDate: freezed == targetLocalDate ? _self.targetLocalDate : targetLocalDate // ignore: cast_nullable_to_non_nullable
as String?,targetInstantUtc: freezed == targetInstantUtc ? _self.targetInstantUtc : targetInstantUtc // ignore: cast_nullable_to_non_nullable
as DateTime?,displayFormat: null == displayFormat ? _self.displayFormat : displayFormat // ignore: cast_nullable_to_non_nullable
as DisplayFormat,workingDaysOnly: null == workingDaysOnly ? _self.workingDaysOnly : workingDaysOnly // ignore: cast_nullable_to_non_nullable
as bool,workweek: null == workweek ? _self.workweek : workweek // ignore: cast_nullable_to_non_nullable
as int,shared: null == shared ? _self.shared : shared // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
