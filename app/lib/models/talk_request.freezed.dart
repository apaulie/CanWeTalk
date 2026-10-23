// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'talk_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TalkRequest {

 String get id; String get pairId; String get senderId; String get recipientId; TalkUrgency get urgency; TalkRequestStatus get status; String? get topicTag; String? get note; List<DateTime> get proposedSlots; TalkResponseType? get responseType; DateTime? get chosenSlot; int? get needTimeHours; DateTime? get followUpAt; DateTime? get respondedAt; DateTime? get createdAt; DateTime? get expiresAt;
/// Create a copy of TalkRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TalkRequestCopyWith<TalkRequest> get copyWith => _$TalkRequestCopyWithImpl<TalkRequest>(this as TalkRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TalkRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TalkRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.pairId, _this.pairId) || other.pairId == _this.pairId)&&(identical(other.senderId, _this.senderId) || other.senderId == _this.senderId)&&(identical(other.recipientId, _this.recipientId) || other.recipientId == _this.recipientId)&&(identical(other.urgency, _this.urgency) || other.urgency == _this.urgency)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.topicTag, _this.topicTag) || other.topicTag == _this.topicTag)&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.proposedSlots, _this.proposedSlots)&&(identical(other.responseType, _this.responseType) || other.responseType == _this.responseType)&&(identical(other.chosenSlot, _this.chosenSlot) || other.chosenSlot == _this.chosenSlot)&&(identical(other.needTimeHours, _this.needTimeHours) || other.needTimeHours == _this.needTimeHours)&&(identical(other.followUpAt, _this.followUpAt) || other.followUpAt == _this.followUpAt)&&(identical(other.respondedAt, _this.respondedAt) || other.respondedAt == _this.respondedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}


@override
int get hashCode {
  final _this = this as TalkRequest;
  return Object.hash(runtimeType,_this.id,_this.pairId,_this.senderId,_this.recipientId,_this.urgency,_this.status,_this.topicTag,_this.note,const DeepCollectionEquality().hash(_this.proposedSlots),_this.responseType,_this.chosenSlot,_this.needTimeHours,_this.followUpAt,_this.respondedAt,_this.createdAt,_this.expiresAt);
}

@override
String toString() {
  final _this = this as TalkRequest;
  return 'TalkRequest(id: ${_this.id}, pairId: ${_this.pairId}, senderId: ${_this.senderId}, recipientId: ${_this.recipientId}, urgency: ${_this.urgency}, status: ${_this.status}, topicTag: ${_this.topicTag}, note: ${_this.note}, proposedSlots: ${_this.proposedSlots}, responseType: ${_this.responseType}, chosenSlot: ${_this.chosenSlot}, needTimeHours: ${_this.needTimeHours}, followUpAt: ${_this.followUpAt}, respondedAt: ${_this.respondedAt}, createdAt: ${_this.createdAt}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $TalkRequestCopyWith<$Res>  {
  factory $TalkRequestCopyWith(TalkRequest value, $Res Function(TalkRequest) _then) = _$TalkRequestCopyWithImpl;
@useResult
$Res call({
 String id, String pairId, String senderId, String recipientId, TalkUrgency urgency, TalkRequestStatus status, String? topicTag, String? note, List<DateTime> proposedSlots, TalkResponseType? responseType, DateTime? chosenSlot, int? needTimeHours, DateTime? followUpAt, DateTime? respondedAt, DateTime? createdAt, DateTime? expiresAt
});




}
/// @nodoc
class _$TalkRequestCopyWithImpl<$Res>
    implements $TalkRequestCopyWith<$Res> {
  _$TalkRequestCopyWithImpl(this._self, this._then);

  final TalkRequest _self;
  final $Res Function(TalkRequest) _then;

/// Create a copy of TalkRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? pairId = null,Object? senderId = null,Object? recipientId = null,Object? urgency = null,Object? status = null,Object? topicTag = freezed,Object? note = freezed,Object? proposedSlots = null,Object? responseType = freezed,Object? chosenSlot = freezed,Object? needTimeHours = freezed,Object? followUpAt = freezed,Object? respondedAt = freezed,Object? createdAt = freezed,Object? expiresAt = freezed,}) {
  return _then(TalkRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pairId: null == pairId ? _self.pairId : pairId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,urgency: null == urgency ? _self.urgency : urgency // ignore: cast_nullable_to_non_nullable
as TalkUrgency,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TalkRequestStatus,topicTag: freezed == topicTag ? _self.topicTag : topicTag // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,proposedSlots: null == proposedSlots ? _self.proposedSlots : proposedSlots // ignore: cast_nullable_to_non_nullable
as List<DateTime>,responseType: freezed == responseType ? _self.responseType : responseType // ignore: cast_nullable_to_non_nullable
as TalkResponseType?,chosenSlot: freezed == chosenSlot ? _self.chosenSlot : chosenSlot // ignore: cast_nullable_to_non_nullable
as DateTime?,needTimeHours: freezed == needTimeHours ? _self.needTimeHours : needTimeHours // ignore: cast_nullable_to_non_nullable
as int?,followUpAt: freezed == followUpAt ? _self.followUpAt : followUpAt // ignore: cast_nullable_to_non_nullable
as DateTime?,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TalkRequest].
extension TalkRequestPatterns on TalkRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TalkRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TalkRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TalkRequest value)  $default,){
final _that = this;
switch (_that) {
case _TalkRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TalkRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TalkRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String pairId,  String senderId,  String recipientId,  TalkUrgency urgency,  TalkRequestStatus status,  String? topicTag,  String? note,  List<DateTime> proposedSlots,  TalkResponseType? responseType,  DateTime? chosenSlot,  int? needTimeHours,  DateTime? followUpAt,  DateTime? respondedAt,  DateTime? createdAt,  DateTime? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TalkRequest() when $default != null:
return $default(_that.id,_that.pairId,_that.senderId,_that.recipientId,_that.urgency,_that.status,_that.topicTag,_that.note,_that.proposedSlots,_that.responseType,_that.chosenSlot,_that.needTimeHours,_that.followUpAt,_that.respondedAt,_that.createdAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String pairId,  String senderId,  String recipientId,  TalkUrgency urgency,  TalkRequestStatus status,  String? topicTag,  String? note,  List<DateTime> proposedSlots,  TalkResponseType? responseType,  DateTime? chosenSlot,  int? needTimeHours,  DateTime? followUpAt,  DateTime? respondedAt,  DateTime? createdAt,  DateTime? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _TalkRequest():
return $default(_that.id,_that.pairId,_that.senderId,_that.recipientId,_that.urgency,_that.status,_that.topicTag,_that.note,_that.proposedSlots,_that.responseType,_that.chosenSlot,_that.needTimeHours,_that.followUpAt,_that.respondedAt,_that.createdAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String pairId,  String senderId,  String recipientId,  TalkUrgency urgency,  TalkRequestStatus status,  String? topicTag,  String? note,  List<DateTime> proposedSlots,  TalkResponseType? responseType,  DateTime? chosenSlot,  int? needTimeHours,  DateTime? followUpAt,  DateTime? respondedAt,  DateTime? createdAt,  DateTime? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _TalkRequest() when $default != null:
return $default(_that.id,_that.pairId,_that.senderId,_that.recipientId,_that.urgency,_that.status,_that.topicTag,_that.note,_that.proposedSlots,_that.responseType,_that.chosenSlot,_that.needTimeHours,_that.followUpAt,_that.respondedAt,_that.createdAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc


class _TalkRequest implements TalkRequest {
  const _TalkRequest({required this.id, required this.pairId, required this.senderId, required this.recipientId, required this.urgency, required this.status, this.topicTag, this.note,  List<DateTime> proposedSlots = const [], this.responseType, this.chosenSlot, this.needTimeHours, this.followUpAt, this.respondedAt, this.createdAt, this.expiresAt}): _proposedSlots = proposedSlots;
  

@override final  String id;
@override final  String pairId;
@override final  String senderId;
@override final  String recipientId;
@override final  TalkUrgency urgency;
@override final  TalkRequestStatus status;
@override final  String? topicTag;
@override final  String? note;
 final  List<DateTime> _proposedSlots;
@override@JsonKey() List<DateTime> get proposedSlots {
  if (_proposedSlots is EqualUnmodifiableListView) return _proposedSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_proposedSlots);
}

@override final  TalkResponseType? responseType;
@override final  DateTime? chosenSlot;
@override final  int? needTimeHours;
@override final  DateTime? followUpAt;
@override final  DateTime? respondedAt;
@override final  DateTime? createdAt;
@override final  DateTime? expiresAt;

/// Create a copy of TalkRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TalkRequestCopyWith<_TalkRequest> get copyWith => __$TalkRequestCopyWithImpl<_TalkRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TalkRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.pairId, pairId) || other.pairId == pairId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.recipientId, recipientId) || other.recipientId == recipientId)&&(identical(other.urgency, urgency) || other.urgency == urgency)&&(identical(other.status, status) || other.status == status)&&(identical(other.topicTag, topicTag) || other.topicTag == topicTag)&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.proposedSlots, _proposedSlots)&&(identical(other.responseType, responseType) || other.responseType == responseType)&&(identical(other.chosenSlot, chosenSlot) || other.chosenSlot == chosenSlot)&&(identical(other.needTimeHours, needTimeHours) || other.needTimeHours == needTimeHours)&&(identical(other.followUpAt, followUpAt) || other.followUpAt == followUpAt)&&(identical(other.respondedAt, respondedAt) || other.respondedAt == respondedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,pairId,senderId,recipientId,urgency,status,topicTag,note,const DeepCollectionEquality().hash(_proposedSlots),responseType,chosenSlot,needTimeHours,followUpAt,respondedAt,createdAt,expiresAt);
}

@override
String toString() {
    return 'TalkRequest(id: $id, pairId: $pairId, senderId: $senderId, recipientId: $recipientId, urgency: $urgency, status: $status, topicTag: $topicTag, note: $note, proposedSlots: $proposedSlots, responseType: $responseType, chosenSlot: $chosenSlot, needTimeHours: $needTimeHours, followUpAt: $followUpAt, respondedAt: $respondedAt, createdAt: $createdAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$TalkRequestCopyWith<$Res> implements $TalkRequestCopyWith<$Res> {
  factory _$TalkRequestCopyWith(_TalkRequest value, $Res Function(_TalkRequest) _then) = __$TalkRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String pairId, String senderId, String recipientId, TalkUrgency urgency, TalkRequestStatus status, String? topicTag, String? note, List<DateTime> proposedSlots, TalkResponseType? responseType, DateTime? chosenSlot, int? needTimeHours, DateTime? followUpAt, DateTime? respondedAt, DateTime? createdAt, DateTime? expiresAt
});




}
/// @nodoc
class __$TalkRequestCopyWithImpl<$Res>
    implements _$TalkRequestCopyWith<$Res> {
  __$TalkRequestCopyWithImpl(this._self, this._then);

  final _TalkRequest _self;
  final $Res Function(_TalkRequest) _then;

/// Create a copy of TalkRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? pairId = null,Object? senderId = null,Object? recipientId = null,Object? urgency = null,Object? status = null,Object? topicTag = freezed,Object? note = freezed,Object? proposedSlots = null,Object? responseType = freezed,Object? chosenSlot = freezed,Object? needTimeHours = freezed,Object? followUpAt = freezed,Object? respondedAt = freezed,Object? createdAt = freezed,Object? expiresAt = freezed,}) {
  return _then(_TalkRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,pairId: null == pairId ? _self.pairId : pairId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,recipientId: null == recipientId ? _self.recipientId : recipientId // ignore: cast_nullable_to_non_nullable
as String,urgency: null == urgency ? _self.urgency : urgency // ignore: cast_nullable_to_non_nullable
as TalkUrgency,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TalkRequestStatus,topicTag: freezed == topicTag ? _self.topicTag : topicTag // ignore: cast_nullable_to_non_nullable
as String?,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,proposedSlots: null == proposedSlots ? _self._proposedSlots : proposedSlots // ignore: cast_nullable_to_non_nullable
as List<DateTime>,responseType: freezed == responseType ? _self.responseType : responseType // ignore: cast_nullable_to_non_nullable
as TalkResponseType?,chosenSlot: freezed == chosenSlot ? _self.chosenSlot : chosenSlot // ignore: cast_nullable_to_non_nullable
as DateTime?,needTimeHours: freezed == needTimeHours ? _self.needTimeHours : needTimeHours // ignore: cast_nullable_to_non_nullable
as int?,followUpAt: freezed == followUpAt ? _self.followUpAt : followUpAt // ignore: cast_nullable_to_non_nullable
as DateTime?,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
