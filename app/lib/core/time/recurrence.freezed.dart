// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recurrence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Recurrence {

 RecurrenceFreq get freq; int get interval;/// Day of month, 1–31. Meaningful for `monthly` and `yearly`.
 int? get byMonthDay;/// Month, 1–12. Meaningful for `yearly`.
 int? get byMonth;/// Single weekday ([DateTime.monday] … [DateTime.sunday]) for `weekly`.
 int? get byWeekday;
/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecurrenceCopyWith<Recurrence> get copyWith => _$RecurrenceCopyWithImpl<Recurrence>(this as Recurrence, _$identity);

  /// Serializes this Recurrence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Recurrence;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Recurrence&&(identical(other.freq, _this.freq) || other.freq == _this.freq)&&(identical(other.interval, _this.interval) || other.interval == _this.interval)&&(identical(other.byMonthDay, _this.byMonthDay) || other.byMonthDay == _this.byMonthDay)&&(identical(other.byMonth, _this.byMonth) || other.byMonth == _this.byMonth)&&(identical(other.byWeekday, _this.byWeekday) || other.byWeekday == _this.byWeekday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Recurrence;
  return Object.hash(runtimeType,_this.freq,_this.interval,_this.byMonthDay,_this.byMonth,_this.byWeekday);
}

@override
String toString() {
  final _this = this as Recurrence;
  return 'Recurrence(freq: ${_this.freq}, interval: ${_this.interval}, byMonthDay: ${_this.byMonthDay}, byMonth: ${_this.byMonth}, byWeekday: ${_this.byWeekday})';
}


}

/// @nodoc
abstract mixin class $RecurrenceCopyWith<$Res>  {
  factory $RecurrenceCopyWith(Recurrence value, $Res Function(Recurrence) _then) = _$RecurrenceCopyWithImpl;
@useResult
$Res call({
 RecurrenceFreq freq, int interval, int? byMonthDay, int? byMonth, int? byWeekday
});




}
/// @nodoc
class _$RecurrenceCopyWithImpl<$Res>
    implements $RecurrenceCopyWith<$Res> {
  _$RecurrenceCopyWithImpl(this._self, this._then);

  final Recurrence _self;
  final $Res Function(Recurrence) _then;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? freq = null,Object? interval = null,Object? byMonthDay = freezed,Object? byMonth = freezed,Object? byWeekday = freezed,}) {
  return _then(Recurrence(
freq: null == freq ? _self.freq : freq // ignore: cast_nullable_to_non_nullable
as RecurrenceFreq,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,byMonthDay: freezed == byMonthDay ? _self.byMonthDay : byMonthDay // ignore: cast_nullable_to_non_nullable
as int?,byMonth: freezed == byMonth ? _self.byMonth : byMonth // ignore: cast_nullable_to_non_nullable
as int?,byWeekday: freezed == byWeekday ? _self.byWeekday : byWeekday // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [Recurrence].
extension RecurrencePatterns on Recurrence {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Recurrence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Recurrence value)  $default,){
final _that = this;
switch (_that) {
case _Recurrence():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Recurrence value)?  $default,){
final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RecurrenceFreq freq,  int interval,  int? byMonthDay,  int? byMonth,  int? byWeekday)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
return $default(_that.freq,_that.interval,_that.byMonthDay,_that.byMonth,_that.byWeekday);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RecurrenceFreq freq,  int interval,  int? byMonthDay,  int? byMonth,  int? byWeekday)  $default,) {final _that = this;
switch (_that) {
case _Recurrence():
return $default(_that.freq,_that.interval,_that.byMonthDay,_that.byMonth,_that.byWeekday);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RecurrenceFreq freq,  int interval,  int? byMonthDay,  int? byMonth,  int? byWeekday)?  $default,) {final _that = this;
switch (_that) {
case _Recurrence() when $default != null:
return $default(_that.freq,_that.interval,_that.byMonthDay,_that.byMonth,_that.byWeekday);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Recurrence implements Recurrence {
  const _Recurrence({required this.freq, this.interval = 1, this.byMonthDay, this.byMonth, this.byWeekday});
  factory _Recurrence.fromJson(Map<String, dynamic> json) => _$RecurrenceFromJson(json);

@override final  RecurrenceFreq freq;
@override@JsonKey() final  int interval;
/// Day of month, 1–31. Meaningful for `monthly` and `yearly`.
@override final  int? byMonthDay;
/// Month, 1–12. Meaningful for `yearly`.
@override final  int? byMonth;
/// Single weekday ([DateTime.monday] … [DateTime.sunday]) for `weekly`.
@override final  int? byWeekday;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecurrenceCopyWith<_Recurrence> get copyWith => __$RecurrenceCopyWithImpl<_Recurrence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RecurrenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Recurrence&&(identical(other.freq, freq) || other.freq == freq)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.byMonthDay, byMonthDay) || other.byMonthDay == byMonthDay)&&(identical(other.byMonth, byMonth) || other.byMonth == byMonth)&&(identical(other.byWeekday, byWeekday) || other.byWeekday == byWeekday));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,freq,interval,byMonthDay,byMonth,byWeekday);
}

@override
String toString() {
    return 'Recurrence(freq: $freq, interval: $interval, byMonthDay: $byMonthDay, byMonth: $byMonth, byWeekday: $byWeekday)';
}


}

/// @nodoc
abstract mixin class _$RecurrenceCopyWith<$Res> implements $RecurrenceCopyWith<$Res> {
  factory _$RecurrenceCopyWith(_Recurrence value, $Res Function(_Recurrence) _then) = __$RecurrenceCopyWithImpl;
@override @useResult
$Res call({
 RecurrenceFreq freq, int interval, int? byMonthDay, int? byMonth, int? byWeekday
});




}
/// @nodoc
class __$RecurrenceCopyWithImpl<$Res>
    implements _$RecurrenceCopyWith<$Res> {
  __$RecurrenceCopyWithImpl(this._self, this._then);

  final _Recurrence _self;
  final $Res Function(_Recurrence) _then;

/// Create a copy of Recurrence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? freq = null,Object? interval = null,Object? byMonthDay = freezed,Object? byMonth = freezed,Object? byWeekday = freezed,}) {
  return _then(_Recurrence(
freq: null == freq ? _self.freq : freq // ignore: cast_nullable_to_non_nullable
as RecurrenceFreq,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as int,byMonthDay: freezed == byMonthDay ? _self.byMonthDay : byMonthDay // ignore: cast_nullable_to_non_nullable
as int?,byMonth: freezed == byMonth ? _self.byMonth : byMonth // ignore: cast_nullable_to_non_nullable
as int?,byWeekday: freezed == byWeekday ? _self.byWeekday : byWeekday // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
