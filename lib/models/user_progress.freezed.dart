// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_progress.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UserProgress {

/// Total experience points accumulated by the user.
 int get xp;/// The user's current level, derived from their accumulated experience.
 int get level;/// Number of consecutive days the user has worked (streak counter).
 int get consecutiveDays;/// Cumulative amount of time the user has spent working, in seconds.
 int get totalWorkTime;/// Date and time of the user's most recent work session.
 DateTime get lastWorkDate;
/// Create a copy of UserProgress
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProgressCopyWith<UserProgress> get copyWith => _$UserProgressCopyWithImpl<UserProgress>(this as UserProgress, _$identity);

  /// Serializes this UserProgress to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProgress&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.level, level) || other.level == level)&&(identical(other.consecutiveDays, consecutiveDays) || other.consecutiveDays == consecutiveDays)&&(identical(other.totalWorkTime, totalWorkTime) || other.totalWorkTime == totalWorkTime)&&(identical(other.lastWorkDate, lastWorkDate) || other.lastWorkDate == lastWorkDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,xp,level,consecutiveDays,totalWorkTime,lastWorkDate);

@override
String toString() {
  return 'UserProgress(xp: $xp, level: $level, consecutiveDays: $consecutiveDays, totalWorkTime: $totalWorkTime, lastWorkDate: $lastWorkDate)';
}


}

/// @nodoc
abstract mixin class $UserProgressCopyWith<$Res>  {
  factory $UserProgressCopyWith(UserProgress value, $Res Function(UserProgress) _then) = _$UserProgressCopyWithImpl;
@useResult
$Res call({
 int xp, int level, int consecutiveDays, int totalWorkTime, DateTime lastWorkDate
});




}
/// @nodoc
class _$UserProgressCopyWithImpl<$Res>
    implements $UserProgressCopyWith<$Res> {
  _$UserProgressCopyWithImpl(this._self, this._then);

  final UserProgress _self;
  final $Res Function(UserProgress) _then;

/// Create a copy of UserProgress
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? xp = null,Object? level = null,Object? consecutiveDays = null,Object? totalWorkTime = null,Object? lastWorkDate = null,}) {
  return _then(_self.copyWith(
xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,consecutiveDays: null == consecutiveDays ? _self.consecutiveDays : consecutiveDays // ignore: cast_nullable_to_non_nullable
as int,totalWorkTime: null == totalWorkTime ? _self.totalWorkTime : totalWorkTime // ignore: cast_nullable_to_non_nullable
as int,lastWorkDate: null == lastWorkDate ? _self.lastWorkDate : lastWorkDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProgress].
extension UserProgressPatterns on UserProgress {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProgress value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProgress() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProgress value)  $default,){
final _that = this;
switch (_that) {
case _UserProgress():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProgress value)?  $default,){
final _that = this;
switch (_that) {
case _UserProgress() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int xp,  int level,  int consecutiveDays,  int totalWorkTime,  DateTime lastWorkDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProgress() when $default != null:
return $default(_that.xp,_that.level,_that.consecutiveDays,_that.totalWorkTime,_that.lastWorkDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int xp,  int level,  int consecutiveDays,  int totalWorkTime,  DateTime lastWorkDate)  $default,) {final _that = this;
switch (_that) {
case _UserProgress():
return $default(_that.xp,_that.level,_that.consecutiveDays,_that.totalWorkTime,_that.lastWorkDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int xp,  int level,  int consecutiveDays,  int totalWorkTime,  DateTime lastWorkDate)?  $default,) {final _that = this;
switch (_that) {
case _UserProgress() when $default != null:
return $default(_that.xp,_that.level,_that.consecutiveDays,_that.totalWorkTime,_that.lastWorkDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UserProgress implements UserProgress {
  const _UserProgress({required this.xp, required this.level, required this.consecutiveDays, required this.totalWorkTime, required this.lastWorkDate});
  factory _UserProgress.fromJson(Map<String, dynamic> json) => _$UserProgressFromJson(json);

/// Total experience points accumulated by the user.
@override final  int xp;
/// The user's current level, derived from their accumulated experience.
@override final  int level;
/// Number of consecutive days the user has worked (streak counter).
@override final  int consecutiveDays;
/// Cumulative amount of time the user has spent working, in seconds.
@override final  int totalWorkTime;
/// Date and time of the user's most recent work session.
@override final  DateTime lastWorkDate;

/// Create a copy of UserProgress
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProgressCopyWith<_UserProgress> get copyWith => __$UserProgressCopyWithImpl<_UserProgress>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UserProgressToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProgress&&(identical(other.xp, xp) || other.xp == xp)&&(identical(other.level, level) || other.level == level)&&(identical(other.consecutiveDays, consecutiveDays) || other.consecutiveDays == consecutiveDays)&&(identical(other.totalWorkTime, totalWorkTime) || other.totalWorkTime == totalWorkTime)&&(identical(other.lastWorkDate, lastWorkDate) || other.lastWorkDate == lastWorkDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,xp,level,consecutiveDays,totalWorkTime,lastWorkDate);

@override
String toString() {
  return 'UserProgress(xp: $xp, level: $level, consecutiveDays: $consecutiveDays, totalWorkTime: $totalWorkTime, lastWorkDate: $lastWorkDate)';
}


}

/// @nodoc
abstract mixin class _$UserProgressCopyWith<$Res> implements $UserProgressCopyWith<$Res> {
  factory _$UserProgressCopyWith(_UserProgress value, $Res Function(_UserProgress) _then) = __$UserProgressCopyWithImpl;
@override @useResult
$Res call({
 int xp, int level, int consecutiveDays, int totalWorkTime, DateTime lastWorkDate
});




}
/// @nodoc
class __$UserProgressCopyWithImpl<$Res>
    implements _$UserProgressCopyWith<$Res> {
  __$UserProgressCopyWithImpl(this._self, this._then);

  final _UserProgress _self;
  final $Res Function(_UserProgress) _then;

/// Create a copy of UserProgress
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? xp = null,Object? level = null,Object? consecutiveDays = null,Object? totalWorkTime = null,Object? lastWorkDate = null,}) {
  return _then(_UserProgress(
xp: null == xp ? _self.xp : xp // ignore: cast_nullable_to_non_nullable
as int,level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as int,consecutiveDays: null == consecutiveDays ? _self.consecutiveDays : consecutiveDays // ignore: cast_nullable_to_non_nullable
as int,totalWorkTime: null == totalWorkTime ? _self.totalWorkTime : totalWorkTime // ignore: cast_nullable_to_non_nullable
as int,lastWorkDate: null == lastWorkDate ? _self.lastWorkDate : lastWorkDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
