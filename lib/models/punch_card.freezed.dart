// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'punch_card.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PunchCardSlot {

 String get badgeId; BadgeType get badgeType; BadgeRank get rank; DateTime get acquiredDate;
/// Create a copy of PunchCardSlot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PunchCardSlotCopyWith<PunchCardSlot> get copyWith => _$PunchCardSlotCopyWithImpl<PunchCardSlot>(this as PunchCardSlot, _$identity);

  /// Serializes this PunchCardSlot to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PunchCardSlot&&(identical(other.badgeId, badgeId) || other.badgeId == badgeId)&&(identical(other.badgeType, badgeType) || other.badgeType == badgeType)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.acquiredDate, acquiredDate) || other.acquiredDate == acquiredDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,badgeId,badgeType,rank,acquiredDate);

@override
String toString() {
  return 'PunchCardSlot(badgeId: $badgeId, badgeType: $badgeType, rank: $rank, acquiredDate: $acquiredDate)';
}


}

/// @nodoc
abstract mixin class $PunchCardSlotCopyWith<$Res>  {
  factory $PunchCardSlotCopyWith(PunchCardSlot value, $Res Function(PunchCardSlot) _then) = _$PunchCardSlotCopyWithImpl;
@useResult
$Res call({
 String badgeId, BadgeType badgeType, BadgeRank rank, DateTime acquiredDate
});




}
/// @nodoc
class _$PunchCardSlotCopyWithImpl<$Res>
    implements $PunchCardSlotCopyWith<$Res> {
  _$PunchCardSlotCopyWithImpl(this._self, this._then);

  final PunchCardSlot _self;
  final $Res Function(PunchCardSlot) _then;

/// Create a copy of PunchCardSlot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? badgeId = null,Object? badgeType = null,Object? rank = null,Object? acquiredDate = null,}) {
  return _then(_self.copyWith(
badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,badgeType: null == badgeType ? _self.badgeType : badgeType // ignore: cast_nullable_to_non_nullable
as BadgeType,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as BadgeRank,acquiredDate: null == acquiredDate ? _self.acquiredDate : acquiredDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [PunchCardSlot].
extension PunchCardSlotPatterns on PunchCardSlot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PunchCardSlot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PunchCardSlot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PunchCardSlot value)  $default,){
final _that = this;
switch (_that) {
case _PunchCardSlot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PunchCardSlot value)?  $default,){
final _that = this;
switch (_that) {
case _PunchCardSlot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String badgeId,  BadgeType badgeType,  BadgeRank rank,  DateTime acquiredDate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PunchCardSlot() when $default != null:
return $default(_that.badgeId,_that.badgeType,_that.rank,_that.acquiredDate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String badgeId,  BadgeType badgeType,  BadgeRank rank,  DateTime acquiredDate)  $default,) {final _that = this;
switch (_that) {
case _PunchCardSlot():
return $default(_that.badgeId,_that.badgeType,_that.rank,_that.acquiredDate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String badgeId,  BadgeType badgeType,  BadgeRank rank,  DateTime acquiredDate)?  $default,) {final _that = this;
switch (_that) {
case _PunchCardSlot() when $default != null:
return $default(_that.badgeId,_that.badgeType,_that.rank,_that.acquiredDate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PunchCardSlot implements PunchCardSlot {
  const _PunchCardSlot({required this.badgeId, required this.badgeType, required this.rank, required this.acquiredDate});
  factory _PunchCardSlot.fromJson(Map<String, dynamic> json) => _$PunchCardSlotFromJson(json);

@override final  String badgeId;
@override final  BadgeType badgeType;
@override final  BadgeRank rank;
@override final  DateTime acquiredDate;

/// Create a copy of PunchCardSlot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PunchCardSlotCopyWith<_PunchCardSlot> get copyWith => __$PunchCardSlotCopyWithImpl<_PunchCardSlot>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PunchCardSlotToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PunchCardSlot&&(identical(other.badgeId, badgeId) || other.badgeId == badgeId)&&(identical(other.badgeType, badgeType) || other.badgeType == badgeType)&&(identical(other.rank, rank) || other.rank == rank)&&(identical(other.acquiredDate, acquiredDate) || other.acquiredDate == acquiredDate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,badgeId,badgeType,rank,acquiredDate);

@override
String toString() {
  return 'PunchCardSlot(badgeId: $badgeId, badgeType: $badgeType, rank: $rank, acquiredDate: $acquiredDate)';
}


}

/// @nodoc
abstract mixin class _$PunchCardSlotCopyWith<$Res> implements $PunchCardSlotCopyWith<$Res> {
  factory _$PunchCardSlotCopyWith(_PunchCardSlot value, $Res Function(_PunchCardSlot) _then) = __$PunchCardSlotCopyWithImpl;
@override @useResult
$Res call({
 String badgeId, BadgeType badgeType, BadgeRank rank, DateTime acquiredDate
});




}
/// @nodoc
class __$PunchCardSlotCopyWithImpl<$Res>
    implements _$PunchCardSlotCopyWith<$Res> {
  __$PunchCardSlotCopyWithImpl(this._self, this._then);

  final _PunchCardSlot _self;
  final $Res Function(_PunchCardSlot) _then;

/// Create a copy of PunchCardSlot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? badgeId = null,Object? badgeType = null,Object? rank = null,Object? acquiredDate = null,}) {
  return _then(_PunchCardSlot(
badgeId: null == badgeId ? _self.badgeId : badgeId // ignore: cast_nullable_to_non_nullable
as String,badgeType: null == badgeType ? _self.badgeType : badgeType // ignore: cast_nullable_to_non_nullable
as BadgeType,rank: null == rank ? _self.rank : rank // ignore: cast_nullable_to_non_nullable
as BadgeRank,acquiredDate: null == acquiredDate ? _self.acquiredDate : acquiredDate // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}


/// @nodoc
mixin _$PunchCard {

 DateTime get weekStartDate; List<PunchCardSlot> get slots; int get filledCount;
/// Create a copy of PunchCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PunchCardCopyWith<PunchCard> get copyWith => _$PunchCardCopyWithImpl<PunchCard>(this as PunchCard, _$identity);

  /// Serializes this PunchCard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PunchCard&&(identical(other.weekStartDate, weekStartDate) || other.weekStartDate == weekStartDate)&&const DeepCollectionEquality().equals(other.slots, slots)&&(identical(other.filledCount, filledCount) || other.filledCount == filledCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,weekStartDate,const DeepCollectionEquality().hash(slots),filledCount);

@override
String toString() {
  return 'PunchCard(weekStartDate: $weekStartDate, slots: $slots, filledCount: $filledCount)';
}


}

/// @nodoc
abstract mixin class $PunchCardCopyWith<$Res>  {
  factory $PunchCardCopyWith(PunchCard value, $Res Function(PunchCard) _then) = _$PunchCardCopyWithImpl;
@useResult
$Res call({
 DateTime weekStartDate, List<PunchCardSlot> slots, int filledCount
});




}
/// @nodoc
class _$PunchCardCopyWithImpl<$Res>
    implements $PunchCardCopyWith<$Res> {
  _$PunchCardCopyWithImpl(this._self, this._then);

  final PunchCard _self;
  final $Res Function(PunchCard) _then;

/// Create a copy of PunchCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? weekStartDate = null,Object? slots = null,Object? filledCount = null,}) {
  return _then(_self.copyWith(
weekStartDate: null == weekStartDate ? _self.weekStartDate : weekStartDate // ignore: cast_nullable_to_non_nullable
as DateTime,slots: null == slots ? _self.slots : slots // ignore: cast_nullable_to_non_nullable
as List<PunchCardSlot>,filledCount: null == filledCount ? _self.filledCount : filledCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PunchCard].
extension PunchCardPatterns on PunchCard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PunchCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PunchCard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PunchCard value)  $default,){
final _that = this;
switch (_that) {
case _PunchCard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PunchCard value)?  $default,){
final _that = this;
switch (_that) {
case _PunchCard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime weekStartDate,  List<PunchCardSlot> slots,  int filledCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PunchCard() when $default != null:
return $default(_that.weekStartDate,_that.slots,_that.filledCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime weekStartDate,  List<PunchCardSlot> slots,  int filledCount)  $default,) {final _that = this;
switch (_that) {
case _PunchCard():
return $default(_that.weekStartDate,_that.slots,_that.filledCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime weekStartDate,  List<PunchCardSlot> slots,  int filledCount)?  $default,) {final _that = this;
switch (_that) {
case _PunchCard() when $default != null:
return $default(_that.weekStartDate,_that.slots,_that.filledCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PunchCard implements PunchCard {
  const _PunchCard({required this.weekStartDate, required final  List<PunchCardSlot> slots, required this.filledCount}): _slots = slots;
  factory _PunchCard.fromJson(Map<String, dynamic> json) => _$PunchCardFromJson(json);

@override final  DateTime weekStartDate;
 final  List<PunchCardSlot> _slots;
@override List<PunchCardSlot> get slots {
  if (_slots is EqualUnmodifiableListView) return _slots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_slots);
}

@override final  int filledCount;

/// Create a copy of PunchCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PunchCardCopyWith<_PunchCard> get copyWith => __$PunchCardCopyWithImpl<_PunchCard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PunchCardToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PunchCard&&(identical(other.weekStartDate, weekStartDate) || other.weekStartDate == weekStartDate)&&const DeepCollectionEquality().equals(other._slots, _slots)&&(identical(other.filledCount, filledCount) || other.filledCount == filledCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,weekStartDate,const DeepCollectionEquality().hash(_slots),filledCount);

@override
String toString() {
  return 'PunchCard(weekStartDate: $weekStartDate, slots: $slots, filledCount: $filledCount)';
}


}

/// @nodoc
abstract mixin class _$PunchCardCopyWith<$Res> implements $PunchCardCopyWith<$Res> {
  factory _$PunchCardCopyWith(_PunchCard value, $Res Function(_PunchCard) _then) = __$PunchCardCopyWithImpl;
@override @useResult
$Res call({
 DateTime weekStartDate, List<PunchCardSlot> slots, int filledCount
});




}
/// @nodoc
class __$PunchCardCopyWithImpl<$Res>
    implements _$PunchCardCopyWith<$Res> {
  __$PunchCardCopyWithImpl(this._self, this._then);

  final _PunchCard _self;
  final $Res Function(_PunchCard) _then;

/// Create a copy of PunchCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? weekStartDate = null,Object? slots = null,Object? filledCount = null,}) {
  return _then(_PunchCard(
weekStartDate: null == weekStartDate ? _self.weekStartDate : weekStartDate // ignore: cast_nullable_to_non_nullable
as DateTime,slots: null == slots ? _self._slots : slots // ignore: cast_nullable_to_non_nullable
as List<PunchCardSlot>,filledCount: null == filledCount ? _self.filledCount : filledCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
