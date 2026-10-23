// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pair.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PairMember {

 String get userId; String get displayName; bool get canView; bool get readReceipts; DateTime? get joinedAt; DateTime? get lastReadAt;
/// Create a copy of PairMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairMemberCopyWith<PairMember> get copyWith => _$PairMemberCopyWithImpl<PairMember>(this as PairMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PairMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PairMember&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.canView, _this.canView) || other.canView == _this.canView)&&(identical(other.readReceipts, _this.readReceipts) || other.readReceipts == _this.readReceipts)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.lastReadAt, _this.lastReadAt) || other.lastReadAt == _this.lastReadAt));
}


@override
int get hashCode {
  final _this = this as PairMember;
  return Object.hash(runtimeType,_this.userId,_this.displayName,_this.canView,_this.readReceipts,_this.joinedAt,_this.lastReadAt);
}

@override
String toString() {
  final _this = this as PairMember;
  return 'PairMember(userId: ${_this.userId}, displayName: ${_this.displayName}, canView: ${_this.canView}, readReceipts: ${_this.readReceipts}, joinedAt: ${_this.joinedAt}, lastReadAt: ${_this.lastReadAt})';
}


}

/// @nodoc
abstract mixin class $PairMemberCopyWith<$Res>  {
  factory $PairMemberCopyWith(PairMember value, $Res Function(PairMember) _then) = _$PairMemberCopyWithImpl;
@useResult
$Res call({
 String userId, String displayName, bool canView, bool readReceipts, DateTime? joinedAt, DateTime? lastReadAt
});




}
/// @nodoc
class _$PairMemberCopyWithImpl<$Res>
    implements $PairMemberCopyWith<$Res> {
  _$PairMemberCopyWithImpl(this._self, this._then);

  final PairMember _self;
  final $Res Function(PairMember) _then;

/// Create a copy of PairMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? displayName = null,Object? canView = null,Object? readReceipts = null,Object? joinedAt = freezed,Object? lastReadAt = freezed,}) {
  return _then(PairMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,canView: null == canView ? _self.canView : canView // ignore: cast_nullable_to_non_nullable
as bool,readReceipts: null == readReceipts ? _self.readReceipts : readReceipts // ignore: cast_nullable_to_non_nullable
as bool,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastReadAt: freezed == lastReadAt ? _self.lastReadAt : lastReadAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PairMember].
extension PairMemberPatterns on PairMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PairMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PairMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PairMember value)  $default,){
final _that = this;
switch (_that) {
case _PairMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PairMember value)?  $default,){
final _that = this;
switch (_that) {
case _PairMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String displayName,  bool canView,  bool readReceipts,  DateTime? joinedAt,  DateTime? lastReadAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PairMember() when $default != null:
return $default(_that.userId,_that.displayName,_that.canView,_that.readReceipts,_that.joinedAt,_that.lastReadAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String displayName,  bool canView,  bool readReceipts,  DateTime? joinedAt,  DateTime? lastReadAt)  $default,) {final _that = this;
switch (_that) {
case _PairMember():
return $default(_that.userId,_that.displayName,_that.canView,_that.readReceipts,_that.joinedAt,_that.lastReadAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String displayName,  bool canView,  bool readReceipts,  DateTime? joinedAt,  DateTime? lastReadAt)?  $default,) {final _that = this;
switch (_that) {
case _PairMember() when $default != null:
return $default(_that.userId,_that.displayName,_that.canView,_that.readReceipts,_that.joinedAt,_that.lastReadAt);case _:
  return null;

}
}

}

/// @nodoc


class _PairMember implements PairMember {
  const _PairMember({required this.userId, required this.displayName, required this.canView, required this.readReceipts, this.joinedAt, this.lastReadAt});
  

@override final  String userId;
@override final  String displayName;
@override final  bool canView;
@override final  bool readReceipts;
@override final  DateTime? joinedAt;
@override final  DateTime? lastReadAt;

/// Create a copy of PairMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairMemberCopyWith<_PairMember> get copyWith => __$PairMemberCopyWithImpl<_PairMember>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PairMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.canView, canView) || other.canView == canView)&&(identical(other.readReceipts, readReceipts) || other.readReceipts == readReceipts)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.lastReadAt, lastReadAt) || other.lastReadAt == lastReadAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,displayName,canView,readReceipts,joinedAt,lastReadAt);
}

@override
String toString() {
    return 'PairMember(userId: $userId, displayName: $displayName, canView: $canView, readReceipts: $readReceipts, joinedAt: $joinedAt, lastReadAt: $lastReadAt)';
}


}

/// @nodoc
abstract mixin class _$PairMemberCopyWith<$Res> implements $PairMemberCopyWith<$Res> {
  factory _$PairMemberCopyWith(_PairMember value, $Res Function(_PairMember) _then) = __$PairMemberCopyWithImpl;
@override @useResult
$Res call({
 String userId, String displayName, bool canView, bool readReceipts, DateTime? joinedAt, DateTime? lastReadAt
});




}
/// @nodoc
class __$PairMemberCopyWithImpl<$Res>
    implements _$PairMemberCopyWith<$Res> {
  __$PairMemberCopyWithImpl(this._self, this._then);

  final _PairMember _self;
  final $Res Function(_PairMember) _then;

/// Create a copy of PairMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? displayName = null,Object? canView = null,Object? readReceipts = null,Object? joinedAt = freezed,Object? lastReadAt = freezed,}) {
  return _then(_PairMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,canView: null == canView ? _self.canView : canView // ignore: cast_nullable_to_non_nullable
as bool,readReceipts: null == readReceipts ? _self.readReceipts : readReceipts // ignore: cast_nullable_to_non_nullable
as bool,joinedAt: freezed == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastReadAt: freezed == lastReadAt ? _self.lastReadAt : lastReadAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$Pair {

 String get id; PairStatus get status; Map<String, PairMember> get members; DateTime? get createdAt; DateTime? get endedAt; String? get endedBy;
/// Create a copy of Pair
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PairCopyWith<Pair> get copyWith => _$PairCopyWithImpl<Pair>(this as Pair, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Pair;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Pair&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.members, _this.members)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt)&&(identical(other.endedBy, _this.endedBy) || other.endedBy == _this.endedBy));
}


@override
int get hashCode {
  final _this = this as Pair;
  return Object.hash(runtimeType,_this.id,_this.status,const DeepCollectionEquality().hash(_this.members),_this.createdAt,_this.endedAt,_this.endedBy);
}

@override
String toString() {
  final _this = this as Pair;
  return 'Pair(id: ${_this.id}, status: ${_this.status}, members: ${_this.members}, createdAt: ${_this.createdAt}, endedAt: ${_this.endedAt}, endedBy: ${_this.endedBy})';
}


}

/// @nodoc
abstract mixin class $PairCopyWith<$Res>  {
  factory $PairCopyWith(Pair value, $Res Function(Pair) _then) = _$PairCopyWithImpl;
@useResult
$Res call({
 String id, PairStatus status, Map<String, PairMember> members, DateTime? createdAt, DateTime? endedAt, String? endedBy
});




}
/// @nodoc
class _$PairCopyWithImpl<$Res>
    implements $PairCopyWith<$Res> {
  _$PairCopyWithImpl(this._self, this._then);

  final Pair _self;
  final $Res Function(Pair) _then;

/// Create a copy of Pair
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? members = null,Object? createdAt = freezed,Object? endedAt = freezed,Object? endedBy = freezed,}) {
  return _then(Pair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PairStatus,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as Map<String, PairMember>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedBy: freezed == endedBy ? _self.endedBy : endedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Pair].
extension PairPatterns on Pair {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Pair value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Pair() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Pair value)  $default,){
final _that = this;
switch (_that) {
case _Pair():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Pair value)?  $default,){
final _that = this;
switch (_that) {
case _Pair() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  PairStatus status,  Map<String, PairMember> members,  DateTime? createdAt,  DateTime? endedAt,  String? endedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Pair() when $default != null:
return $default(_that.id,_that.status,_that.members,_that.createdAt,_that.endedAt,_that.endedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  PairStatus status,  Map<String, PairMember> members,  DateTime? createdAt,  DateTime? endedAt,  String? endedBy)  $default,) {final _that = this;
switch (_that) {
case _Pair():
return $default(_that.id,_that.status,_that.members,_that.createdAt,_that.endedAt,_that.endedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  PairStatus status,  Map<String, PairMember> members,  DateTime? createdAt,  DateTime? endedAt,  String? endedBy)?  $default,) {final _that = this;
switch (_that) {
case _Pair() when $default != null:
return $default(_that.id,_that.status,_that.members,_that.createdAt,_that.endedAt,_that.endedBy);case _:
  return null;

}
}

}

/// @nodoc


class _Pair extends Pair {
  const _Pair({required this.id, required this.status, required  Map<String, PairMember> members, this.createdAt, this.endedAt, this.endedBy}): _members = members,super._();
  

@override final  String id;
@override final  PairStatus status;
 final  Map<String, PairMember> _members;
@override Map<String, PairMember> get members {
  if (_members is EqualUnmodifiableMapView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_members);
}

@override final  DateTime? createdAt;
@override final  DateTime? endedAt;
@override final  String? endedBy;

/// Create a copy of Pair
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PairCopyWith<_Pair> get copyWith => __$PairCopyWithImpl<_Pair>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Pair&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.members, _members)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.endedBy, endedBy) || other.endedBy == endedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,status,const DeepCollectionEquality().hash(_members),createdAt,endedAt,endedBy);
}

@override
String toString() {
    return 'Pair(id: $id, status: $status, members: $members, createdAt: $createdAt, endedAt: $endedAt, endedBy: $endedBy)';
}


}

/// @nodoc
abstract mixin class _$PairCopyWith<$Res> implements $PairCopyWith<$Res> {
  factory _$PairCopyWith(_Pair value, $Res Function(_Pair) _then) = __$PairCopyWithImpl;
@override @useResult
$Res call({
 String id, PairStatus status, Map<String, PairMember> members, DateTime? createdAt, DateTime? endedAt, String? endedBy
});




}
/// @nodoc
class __$PairCopyWithImpl<$Res>
    implements _$PairCopyWith<$Res> {
  __$PairCopyWithImpl(this._self, this._then);

  final _Pair _self;
  final $Res Function(_Pair) _then;

/// Create a copy of Pair
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? members = null,Object? createdAt = freezed,Object? endedAt = freezed,Object? endedBy = freezed,}) {
  return _then(_Pair(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PairStatus,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as Map<String, PairMember>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedBy: freezed == endedBy ? _self.endedBy : endedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
