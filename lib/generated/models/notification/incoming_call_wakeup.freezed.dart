// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../models/notification/incoming_call_wakeup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IncomingCallWakeup {

 CallWakeupKind get kind; String get callId; String get conversationId; String get orderNumber; String get callerPrincipalId; int get expiresAtEpochMillis;
/// Create a copy of IncomingCallWakeup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncomingCallWakeupCopyWith<IncomingCallWakeup> get copyWith => _$IncomingCallWakeupCopyWithImpl<IncomingCallWakeup>(this as IncomingCallWakeup, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingCallWakeup&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.callId, callId) || other.callId == callId)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.callerPrincipalId, callerPrincipalId) || other.callerPrincipalId == callerPrincipalId)&&(identical(other.expiresAtEpochMillis, expiresAtEpochMillis) || other.expiresAtEpochMillis == expiresAtEpochMillis));
}


@override
int get hashCode => Object.hash(runtimeType,kind,callId,conversationId,orderNumber,callerPrincipalId,expiresAtEpochMillis);

@override
String toString() {
  return 'IncomingCallWakeup(kind: $kind, callId: $callId, conversationId: $conversationId, orderNumber: $orderNumber, callerPrincipalId: $callerPrincipalId, expiresAtEpochMillis: $expiresAtEpochMillis)';
}


}

/// @nodoc
abstract mixin class $IncomingCallWakeupCopyWith<$Res>  {
  factory $IncomingCallWakeupCopyWith(IncomingCallWakeup value, $Res Function(IncomingCallWakeup) _then) = _$IncomingCallWakeupCopyWithImpl;
@useResult
$Res call({
 CallWakeupKind kind, String callId, String conversationId, String orderNumber, String callerPrincipalId, int expiresAtEpochMillis
});




}
/// @nodoc
class _$IncomingCallWakeupCopyWithImpl<$Res>
    implements $IncomingCallWakeupCopyWith<$Res> {
  _$IncomingCallWakeupCopyWithImpl(this._self, this._then);

  final IncomingCallWakeup _self;
  final $Res Function(IncomingCallWakeup) _then;

/// Create a copy of IncomingCallWakeup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? callId = null,Object? conversationId = null,Object? orderNumber = null,Object? callerPrincipalId = null,Object? expiresAtEpochMillis = null,}) {
  return _then(_self.copyWith(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CallWakeupKind,callId: null == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String,conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,callerPrincipalId: null == callerPrincipalId ? _self.callerPrincipalId : callerPrincipalId // ignore: cast_nullable_to_non_nullable
as String,expiresAtEpochMillis: null == expiresAtEpochMillis ? _self.expiresAtEpochMillis : expiresAtEpochMillis // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [IncomingCallWakeup].
extension IncomingCallWakeupPatterns on IncomingCallWakeup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IncomingCallWakeup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IncomingCallWakeup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IncomingCallWakeup value)  $default,){
final _that = this;
switch (_that) {
case _IncomingCallWakeup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IncomingCallWakeup value)?  $default,){
final _that = this;
switch (_that) {
case _IncomingCallWakeup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CallWakeupKind kind,  String callId,  String conversationId,  String orderNumber,  String callerPrincipalId,  int expiresAtEpochMillis)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IncomingCallWakeup() when $default != null:
return $default(_that.kind,_that.callId,_that.conversationId,_that.orderNumber,_that.callerPrincipalId,_that.expiresAtEpochMillis);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CallWakeupKind kind,  String callId,  String conversationId,  String orderNumber,  String callerPrincipalId,  int expiresAtEpochMillis)  $default,) {final _that = this;
switch (_that) {
case _IncomingCallWakeup():
return $default(_that.kind,_that.callId,_that.conversationId,_that.orderNumber,_that.callerPrincipalId,_that.expiresAtEpochMillis);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CallWakeupKind kind,  String callId,  String conversationId,  String orderNumber,  String callerPrincipalId,  int expiresAtEpochMillis)?  $default,) {final _that = this;
switch (_that) {
case _IncomingCallWakeup() when $default != null:
return $default(_that.kind,_that.callId,_that.conversationId,_that.orderNumber,_that.callerPrincipalId,_that.expiresAtEpochMillis);case _:
  return null;

}
}

}

/// @nodoc


class _IncomingCallWakeup extends IncomingCallWakeup {
  const _IncomingCallWakeup({required this.kind, required this.callId, required this.conversationId, required this.orderNumber, required this.callerPrincipalId, required this.expiresAtEpochMillis}): super._();
  

@override final  CallWakeupKind kind;
@override final  String callId;
@override final  String conversationId;
@override final  String orderNumber;
@override final  String callerPrincipalId;
@override final  int expiresAtEpochMillis;

/// Create a copy of IncomingCallWakeup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IncomingCallWakeupCopyWith<_IncomingCallWakeup> get copyWith => __$IncomingCallWakeupCopyWithImpl<_IncomingCallWakeup>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IncomingCallWakeup&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.callId, callId) || other.callId == callId)&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.callerPrincipalId, callerPrincipalId) || other.callerPrincipalId == callerPrincipalId)&&(identical(other.expiresAtEpochMillis, expiresAtEpochMillis) || other.expiresAtEpochMillis == expiresAtEpochMillis));
}


@override
int get hashCode => Object.hash(runtimeType,kind,callId,conversationId,orderNumber,callerPrincipalId,expiresAtEpochMillis);

@override
String toString() {
  return 'IncomingCallWakeup(kind: $kind, callId: $callId, conversationId: $conversationId, orderNumber: $orderNumber, callerPrincipalId: $callerPrincipalId, expiresAtEpochMillis: $expiresAtEpochMillis)';
}


}

/// @nodoc
abstract mixin class _$IncomingCallWakeupCopyWith<$Res> implements $IncomingCallWakeupCopyWith<$Res> {
  factory _$IncomingCallWakeupCopyWith(_IncomingCallWakeup value, $Res Function(_IncomingCallWakeup) _then) = __$IncomingCallWakeupCopyWithImpl;
@override @useResult
$Res call({
 CallWakeupKind kind, String callId, String conversationId, String orderNumber, String callerPrincipalId, int expiresAtEpochMillis
});




}
/// @nodoc
class __$IncomingCallWakeupCopyWithImpl<$Res>
    implements _$IncomingCallWakeupCopyWith<$Res> {
  __$IncomingCallWakeupCopyWithImpl(this._self, this._then);

  final _IncomingCallWakeup _self;
  final $Res Function(_IncomingCallWakeup) _then;

/// Create a copy of IncomingCallWakeup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? callId = null,Object? conversationId = null,Object? orderNumber = null,Object? callerPrincipalId = null,Object? expiresAtEpochMillis = null,}) {
  return _then(_IncomingCallWakeup(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as CallWakeupKind,callId: null == callId ? _self.callId : callId // ignore: cast_nullable_to_non_nullable
as String,conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,orderNumber: null == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String,callerPrincipalId: null == callerPrincipalId ? _self.callerPrincipalId : callerPrincipalId // ignore: cast_nullable_to_non_nullable
as String,expiresAtEpochMillis: null == expiresAtEpochMillis ? _self.expiresAtEpochMillis : expiresAtEpochMillis // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
