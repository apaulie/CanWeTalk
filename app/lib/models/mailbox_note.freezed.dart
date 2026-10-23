// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'mailbox_note.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MailboxNote {

 String get id; String get pairId; String get senderId; String get recipientId; String get body; MailboxNoteStatus get status; DateTime? get deliverAt; DateTime? get deliveredAt; DateTime? get createdAt;
/// Create a copy of MailboxNote
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MailboxNoteCopyWith<MailboxNote> get copyWith => _$MailboxNoteCopyWithImpl<MailboxNote>(this as MailboxNote, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MailboxNote;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MailboxNote&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.pairId, _this.pairId) || other.pairId == _this.pairId)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.deliverAt, _this.deliverAt) || other.deliverAt == _this.deliverAt)&&(identical(other.deliveredAt, _this.deliveredAt) || other.deliveredAt == _this.deliveredAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as MailboxNote;
  return Object.hash(runtimeType,_this.id,_this.pairId,_this.senderId,_this.recipientId,_this.body,_this.status,_this.deliverAt,_this.deliveredAt,_this.createdAt);
}

@override
String toString() {
  final _this = this as MailboxNote;
  return 'MailboxNote(id: ${_this.id}, pairId: ${_this.pairId}, senderId: ${_this.senderId}, recipientId: ${_this.recipientId}, body: ${_this.body}, status: ${_this.status}, deliverAt: ${_this.deliverAt}, deliveredAt: ${_this.deliveredAt}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $MailboxNoteCopyWith<$Res>  {
  factory $MailboxNoteCopyWith(MailboxNote value, $Res Function(MailboxNote) _then) = _$MailboxNoteCopyWithImpl;
@useResult
$Res call({
 String id, String pairId, String senderId, String recipientId, String body, MailboxNoteStatus status, DateTime? deliverAt, DateTime? deliveredAt, DateTime? createdAt
});




}
/// @nodoc
class _$MailboxNoteCopyWithImpl<$Res>
    implements $MailboxNoteCopyWith<$Res> {
  _$MailboxNoteCopyWithImpl(this._self, this._then);

  final MailboxNote _self;
  final $Res Function(MailboxNote) _then;

/// Create a copy of MailboxNote
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? pairId = null,Object? senderId = null,Object? recipientId = null,Object? body = null,Object? status = null,Object? deliverAt = freezed,Object? deliveredAt = freezed,Object? createdAt = freezed,}) {
  return _then(MailboxNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pairId: null == pairId ? _self.pairId : pairId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MailboxNoteStatus,deliverAt: freezed == deliverAt ? _self.deliverAt : deliverAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [MailboxNote].
extension MailboxNotePatterns on MailboxNote {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MailboxNote value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MailboxNote() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MailboxNote value)  $default,){
final _that = this;
switch (_that) {
case _MailboxNote():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MailboxNote value)?  $default,){
final _that = this;
switch (_that) {
case _MailboxNote() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String pairId,  String senderId,  String recipientId,  String body,  MailboxNoteStatus status,  DateTime? deliverAt,  DateTime? deliveredAt,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MailboxNote() when $default != null:
return $default(_that.id,_that.pairId,_that.senderId,_that.recipientId,_that.body,_that.status,_that.deliverAt,_that.deliveredAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String pairId,  String senderId,  String recipientId,  String body,  MailboxNoteStatus status,  DateTime? deliverAt,  DateTime? deliveredAt,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _MailboxNote():
return $default(_that.id,_that.pairId,_that.senderId,_that.recipientId,_that.body,_that.status,_that.deliverAt,_that.deliveredAt,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String pairId,  String senderId,  String recipientId,  String body,  MailboxNoteStatus status,  DateTime? deliverAt,  DateTime? deliveredAt,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _MailboxNote() when $default != null:
return $default(_that.id,_that.pairId,_that.senderId,_that.recipientId,_that.body,_that.status,_that.deliverAt,_that.deliveredAt,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _MailboxNote implements MailboxNote {
  const _MailboxNote({required this.id, required this.pairId, required this.senderId, required this.recipientId, required this.body, required this.status, this.deliverAt, this.deliveredAt, this.createdAt});
  

@override final  String id;
@override final  String pairId;
@override final  String senderId;
@override final  String recipientId;
@override final  String body;
@override final  MailboxNoteStatus status;
@override final  DateTime? deliverAt;
@override final  DateTime? deliveredAt;
@override final  DateTime? createdAt;

/// Create a copy of MailboxNote
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MailboxNoteCopyWith<_MailboxNote> get copyWith => __$MailboxNoteCopyWithImpl<_MailboxNote>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MailboxNote&&(identical(other.id, id) || other.id == id)&&(identical(other.pairId, pairId) || other.pairId == pairId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.body, body) || other.body == body)&&(identical(other.status, status) || other.status == status)&&(identical(other.deliverAt, deliverAt) || other.deliverAt == deliverAt)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,pairId,senderId,recipientId,body,status,deliverAt,deliveredAt,createdAt);
}

@override
String toString() {
    return 'MailboxNote(id: $id, pairId: $pairId, senderId: $senderId, recipientId: $recipientId, body: $body, status: $status, deliverAt: $deliverAt, deliveredAt: $deliveredAt, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$MailboxNoteCopyWith<$Res> implements $MailboxNoteCopyWith<$Res> {
  factory _$MailboxNoteCopyWith(_MailboxNote value, $Res Function(_MailboxNote) _then) = __$MailboxNoteCopyWithImpl;
@override @useResult
$Res call({
 String id, String pairId, String senderId, String recipientId, String body, MailboxNoteStatus status, DateTime? deliverAt, DateTime? deliveredAt, DateTime? createdAt
});




}
/// @nodoc
class __$MailboxNoteCopyWithImpl<$Res>
    implements _$MailboxNoteCopyWith<$Res> {
  __$MailboxNoteCopyWithImpl(this._self, this._then);

  final _MailboxNote _self;
  final $Res Function(_MailboxNote) _then;

/// Create a copy of MailboxNote
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? pairId = null,Object? senderId = null,Object? recipientId = null,Object? body = null,Object? status = null,Object? deliverAt = freezed,Object? deliveredAt = freezed,Object? createdAt = freezed,}) {
  return _then(_MailboxNote(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pairId: null == pairId ? _self.pairId : pairId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MailboxNoteStatus,deliverAt: freezed == deliverAt ? _self.deliverAt : deliverAt // ignore: cast_nullable_to_non_nullable
as DateTime?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
