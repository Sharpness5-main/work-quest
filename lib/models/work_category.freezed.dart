// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'work_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$WorkCategory {

/// カテゴリの一意識別子（UUID）
 String get id;/// カテゴリの名前
/// 例："プログラミング", "デザイン"
 String get name;/// カテゴリが作成された日時
 DateTime get createdAt;
/// Create a copy of WorkCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WorkCategoryCopyWith<WorkCategory> get copyWith => _$WorkCategoryCopyWithImpl<WorkCategory>(this as WorkCategory, _$identity);

  /// Serializes this WorkCategory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WorkCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,createdAt);

@override
String toString() {
  return 'WorkCategory(id: $id, name: $name, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $WorkCategoryCopyWith<$Res>  {
  factory $WorkCategoryCopyWith(WorkCategory value, $Res Function(WorkCategory) _then) = _$WorkCategoryCopyWithImpl;
@useResult
$Res call({
 String id, String name, DateTime createdAt
});




}
/// @nodoc
class _$WorkCategoryCopyWithImpl<$Res>
    implements $WorkCategoryCopyWith<$Res> {
  _$WorkCategoryCopyWithImpl(this._self, this._then);

  final WorkCategory _self;
  final $Res Function(WorkCategory) _then;

/// Create a copy of WorkCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [WorkCategory].
extension WorkCategoryPatterns on WorkCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WorkCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WorkCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WorkCategory value)  $default,){
final _that = this;
switch (_that) {
case _WorkCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WorkCategory value)?  $default,){
final _that = this;
switch (_that) {
case _WorkCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WorkCategory() when $default != null:
return $default(_that.id,_that.name,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _WorkCategory():
return $default(_that.id,_that.name,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _WorkCategory() when $default != null:
return $default(_that.id,_that.name,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _WorkCategory implements WorkCategory {
  const _WorkCategory({required this.id, required this.name, required this.createdAt});
  factory _WorkCategory.fromJson(Map<String, dynamic> json) => _$WorkCategoryFromJson(json);

/// カテゴリの一意識別子（UUID）
@override final  String id;
/// カテゴリの名前
/// 例："プログラミング", "デザイン"
@override final  String name;
/// カテゴリが作成された日時
@override final  DateTime createdAt;

/// Create a copy of WorkCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WorkCategoryCopyWith<_WorkCategory> get copyWith => __$WorkCategoryCopyWithImpl<_WorkCategory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$WorkCategoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _WorkCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,createdAt);

@override
String toString() {
  return 'WorkCategory(id: $id, name: $name, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$WorkCategoryCopyWith<$Res> implements $WorkCategoryCopyWith<$Res> {
  factory _$WorkCategoryCopyWith(_WorkCategory value, $Res Function(_WorkCategory) _then) = __$WorkCategoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, DateTime createdAt
});




}
/// @nodoc
class __$WorkCategoryCopyWithImpl<$Res>
    implements _$WorkCategoryCopyWith<$Res> {
  __$WorkCategoryCopyWithImpl(this._self, this._then);

  final _WorkCategory _self;
  final $Res Function(_WorkCategory) _then;

/// Create a copy of WorkCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = null,}) {
  return _then(_WorkCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
