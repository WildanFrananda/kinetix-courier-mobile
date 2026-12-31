// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../models/notification/push_device_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PushDeviceSnapshot {

 PushRegistrationStatus get status; String? get currentToken; String? get registeredPrincipalId; String? get verificationExpiresAtIso; int? get retryAfterEpochSeconds;
/// Create a copy of PushDeviceSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushDeviceSnapshotCopyWith<PushDeviceSnapshot> get copyWith => _$PushDeviceSnapshotCopyWithImpl<PushDeviceSnapshot>(this as PushDeviceSnapshot, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushDeviceSnapshot&&(identical(other.status, status) || other.status == status)&&(identical(other.currentToken, currentToken) || other.currentToken == currentToken)&&(identical(other.registeredPrincipalId, registeredPrincipalId) || other.registeredPrincipalId == registeredPrincipalId)&&(identical(other.verificationExpiresAtIso, verificationExpiresAtIso) || other.verificationExpiresAtIso == verificationExpiresAtIso)&&(identical(other.retryAfterEpochSeconds, retryAfterEpochSeconds) || other.retryAfterEpochSeconds == retryAfterEpochSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,status,currentToken,registeredPrincipalId,verificationExpiresAtIso,retryAfterEpochSeconds);

@override
String toString() {
  return 'PushDeviceSnapshot(status: $status, currentToken: $currentToken, registeredPrincipalId: $registeredPrincipalId, verificationExpiresAtIso: $verificationExpiresAtIso, retryAfterEpochSeconds: $retryAfterEpochSeconds)';
}


}

/// @nodoc
abstract mixin class $PushDeviceSnapshotCopyWith<$Res>  {
  factory $PushDeviceSnapshotCopyWith(PushDeviceSnapshot value, $Res Function(PushDeviceSnapshot) _then) = _$PushDeviceSnapshotCopyWithImpl;
@useResult
$Res call({
 PushRegistrationStatus status, String? currentToken, String? registeredPrincipalId, String? verificationExpiresAtIso, int? retryAfterEpochSeconds
});




}
/// @nodoc
class _$PushDeviceSnapshotCopyWithImpl<$Res>
    implements $PushDeviceSnapshotCopyWith<$Res> {
  _$PushDeviceSnapshotCopyWithImpl(this._self, this._then);

  final PushDeviceSnapshot _self;
  final $Res Function(PushDeviceSnapshot) _then;

/// Create a copy of PushDeviceSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? currentToken = freezed,Object? registeredPrincipalId = freezed,Object? verificationExpiresAtIso = freezed,Object? retryAfterEpochSeconds = freezed,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PushRegistrationStatus,currentToken: freezed == currentToken ? _self.currentToken : currentToken // ignore: cast_nullable_to_non_nullable
as String?,registeredPrincipalId: freezed == registeredPrincipalId ? _self.registeredPrincipalId : registeredPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,verificationExpiresAtIso: freezed == verificationExpiresAtIso ? _self.verificationExpiresAtIso : verificationExpiresAtIso // ignore: cast_nullable_to_non_nullable
as String?,retryAfterEpochSeconds: freezed == retryAfterEpochSeconds ? _self.retryAfterEpochSeconds : retryAfterEpochSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PushDeviceSnapshot].
extension PushDeviceSnapshotPatterns on PushDeviceSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushDeviceSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushDeviceSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushDeviceSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _PushDeviceSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushDeviceSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _PushDeviceSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PushRegistrationStatus status,  String? currentToken,  String? registeredPrincipalId,  String? verificationExpiresAtIso,  int? retryAfterEpochSeconds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushDeviceSnapshot() when $default != null:
return $default(_that.status,_that.currentToken,_that.registeredPrincipalId,_that.verificationExpiresAtIso,_that.retryAfterEpochSeconds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PushRegistrationStatus status,  String? currentToken,  String? registeredPrincipalId,  String? verificationExpiresAtIso,  int? retryAfterEpochSeconds)  $default,) {final _that = this;
switch (_that) {
case _PushDeviceSnapshot():
return $default(_that.status,_that.currentToken,_that.registeredPrincipalId,_that.verificationExpiresAtIso,_that.retryAfterEpochSeconds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PushRegistrationStatus status,  String? currentToken,  String? registeredPrincipalId,  String? verificationExpiresAtIso,  int? retryAfterEpochSeconds)?  $default,) {final _that = this;
switch (_that) {
case _PushDeviceSnapshot() when $default != null:
return $default(_that.status,_that.currentToken,_that.registeredPrincipalId,_that.verificationExpiresAtIso,_that.retryAfterEpochSeconds);case _:
  return null;

}
}

}

/// @nodoc


class _PushDeviceSnapshot implements PushDeviceSnapshot {
  const _PushDeviceSnapshot({this.status = PushRegistrationStatus.unregistered, this.currentToken, this.registeredPrincipalId, this.verificationExpiresAtIso, this.retryAfterEpochSeconds});
  

@override@JsonKey() final  PushRegistrationStatus status;
@override final  String? currentToken;
@override final  String? registeredPrincipalId;
@override final  String? verificationExpiresAtIso;
@override final  int? retryAfterEpochSeconds;

/// Create a copy of PushDeviceSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushDeviceSnapshotCopyWith<_PushDeviceSnapshot> get copyWith => __$PushDeviceSnapshotCopyWithImpl<_PushDeviceSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushDeviceSnapshot&&(identical(other.status, status) || other.status == status)&&(identical(other.currentToken, currentToken) || other.currentToken == currentToken)&&(identical(other.registeredPrincipalId, registeredPrincipalId) || other.registeredPrincipalId == registeredPrincipalId)&&(identical(other.verificationExpiresAtIso, verificationExpiresAtIso) || other.verificationExpiresAtIso == verificationExpiresAtIso)&&(identical(other.retryAfterEpochSeconds, retryAfterEpochSeconds) || other.retryAfterEpochSeconds == retryAfterEpochSeconds));
}


@override
int get hashCode => Object.hash(runtimeType,status,currentToken,registeredPrincipalId,verificationExpiresAtIso,retryAfterEpochSeconds);

@override
String toString() {
  return 'PushDeviceSnapshot(status: $status, currentToken: $currentToken, registeredPrincipalId: $registeredPrincipalId, verificationExpiresAtIso: $verificationExpiresAtIso, retryAfterEpochSeconds: $retryAfterEpochSeconds)';
}


}

/// @nodoc
abstract mixin class _$PushDeviceSnapshotCopyWith<$Res> implements $PushDeviceSnapshotCopyWith<$Res> {
  factory _$PushDeviceSnapshotCopyWith(_PushDeviceSnapshot value, $Res Function(_PushDeviceSnapshot) _then) = __$PushDeviceSnapshotCopyWithImpl;
@override @useResult
$Res call({
 PushRegistrationStatus status, String? currentToken, String? registeredPrincipalId, String? verificationExpiresAtIso, int? retryAfterEpochSeconds
});




}
/// @nodoc
class __$PushDeviceSnapshotCopyWithImpl<$Res>
    implements _$PushDeviceSnapshotCopyWith<$Res> {
  __$PushDeviceSnapshotCopyWithImpl(this._self, this._then);

  final _PushDeviceSnapshot _self;
  final $Res Function(_PushDeviceSnapshot) _then;

/// Create a copy of PushDeviceSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? currentToken = freezed,Object? registeredPrincipalId = freezed,Object? verificationExpiresAtIso = freezed,Object? retryAfterEpochSeconds = freezed,}) {
  return _then(_PushDeviceSnapshot(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PushRegistrationStatus,currentToken: freezed == currentToken ? _self.currentToken : currentToken // ignore: cast_nullable_to_non_nullable
as String?,registeredPrincipalId: freezed == registeredPrincipalId ? _self.registeredPrincipalId : registeredPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,verificationExpiresAtIso: freezed == verificationExpiresAtIso ? _self.verificationExpiresAtIso : verificationExpiresAtIso // ignore: cast_nullable_to_non_nullable
as String?,retryAfterEpochSeconds: freezed == retryAfterEpochSeconds ? _self.retryAfterEpochSeconds : retryAfterEpochSeconds // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
