// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkRecord {

/// 記録の一意識別子（UUID）
 String get id;/// 作業内容カテゴリのID
/// WorkCategory の id を参照
 String get categoryId;/// 作業時間（秒単位）
/// 例: 1800 (30分), 3600 (1時間)
 int get duration;/// 記録の作成日時
 DateTime get timestamp;/// この記録で獲得したXP
 int get xpGained;/// 作業に関するメモ（オプション）
/// 例: "データベース最適化", "バグ修正"
 String? get memo;
/// Create a copy of WorkRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkRecordCopyWith<WorkRecord> get copyWith => _$WorkRecordCopyWithImpl<WorkRecord>(this as WorkRecord, _$identity);

  /// Serializes this WorkRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.xpGained, xpGained) || other.xpGained == xpGained)&&(identical(other.memo, memo) || other.memo == memo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,duration,timestamp,xpGained,memo);

@override
String toString() {
  return 'WorkRecord(id: $id, categoryId: $categoryId, duration: $duration, timestamp: $timestamp, xpGained: $xpGained, memo: $memo)';
}


}

/// @nodoc
abstract mixin class $WorkRecordCopyWith<$Res>  {
  factory $WorkRecordCopyWith(WorkRecord value, $Res Function(WorkRecord) _then) = _$WorkRecordCopyWithImpl;
@useResult
$Res call({
 String id, String categoryId, int duration, DateTime timestamp, int xpGained, String? memo
});




}
/// @nodoc
class _$WorkRecordCopyWithImpl<$Res>
    implements $WorkRecordCopyWith<$Res> {
  _$WorkRecordCopyWithImpl(this._self, this._then);

  final WorkRecord _self;
  final $Res Function(WorkRecord) _then;

/// Create a copy of WorkRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? categoryId = null,Object? duration = null,Object? timestamp = null,Object? xpGained = null,Object? memo = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,xpGained: null == xpGained ? _self.xpGained : xpGained // ignore: cast_nullable_to_non_nullable
as int,memo: freezed == memo ? _self.memo : memo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkRecord].
extension WorkRecordPatterns on WorkRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkRecord value)  $default,){
final _that = this;
switch (_that) {
case _WorkRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkRecord value)?  $default,){
final _that = this;
switch (_that) {
case _WorkRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String categoryId,  int duration,  DateTime timestamp,  int xpGained,  String? memo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkRecord() when $default != null:
return $default(_that.id,_that.categoryId,_that.duration,_that.timestamp,_that.xpGained,_that.memo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String categoryId,  int duration,  DateTime timestamp,  int xpGained,  String? memo)  $default,) {final _that = this;
switch (_that) {
case _WorkRecord():
return $default(_that.id,_that.categoryId,_that.duration,_that.timestamp,_that.xpGained,_that.memo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String categoryId,  int duration,  DateTime timestamp,  int xpGained,  String? memo)?  $default,) {final _that = this;
switch (_that) {
case _WorkRecord() when $default != null:
return $default(_that.id,_that.categoryId,_that.duration,_that.timestamp,_that.xpGained,_that.memo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkRecord implements WorkRecord {
  const _WorkRecord({required this.id, required this.categoryId, required this.duration, required this.timestamp, required this.xpGained, this.memo});
  factory _WorkRecord.fromJson(Map<String, dynamic> json) => _$WorkRecordFromJson(json);

/// 記録の一意識別子（UUID）
@override final  String id;
/// 作業内容カテゴリのID
/// WorkCategory の id を参照
@override final  String categoryId;
/// 作業時間（秒単位）
/// 例: 1800 (30分), 3600 (1時間)
@override final  int duration;
/// 記録の作成日時
@override final  DateTime timestamp;
/// この記録で獲得したXP
@override final  int xpGained;
/// 作業に関するメモ（オプション）
/// 例: "データベース最適化", "バグ修正"
@override final  String? memo;

/// Create a copy of WorkRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkRecordCopyWith<_WorkRecord> get copyWith => __$WorkRecordCopyWithImpl<_WorkRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.xpGained, xpGained) || other.xpGained == xpGained)&&(identical(other.memo, memo) || other.memo == memo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,categoryId,duration,timestamp,xpGained,memo);

@override
String toString() {
  return 'WorkRecord(id: $id, categoryId: $categoryId, duration: $duration, timestamp: $timestamp, xpGained: $xpGained, memo: $memo)';
}


}

/// @nodoc
abstract mixin class _$WorkRecordCopyWith<$Res> implements $WorkRecordCopyWith<$Res> {
  factory _$WorkRecordCopyWith(_WorkRecord value, $Res Function(_WorkRecord) _then) = __$WorkRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String categoryId, int duration, DateTime timestamp, int xpGained, String? memo
});




}
/// @nodoc
class __$WorkRecordCopyWithImpl<$Res>
    implements _$WorkRecordCopyWith<$Res> {
  __$WorkRecordCopyWithImpl(this._self, this._then);

  final _WorkRecord _self;
  final $Res Function(_WorkRecord) _then;

/// Create a copy of WorkRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? categoryId = null,Object? duration = null,Object? timestamp = null,Object? xpGained = null,Object? memo = freezed,}) {
  return _then(_WorkRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as int,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,xpGained: null == xpGained ? _self.xpGained : xpGained // ignore: cast_nullable_to_non_nullable
as int,memo: freezed == memo ? _self.memo : memo // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
