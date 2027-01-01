// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../models/notification/push_token_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PushTokenState {

 String? get currentToken; String? get registeredToken; String? get registeredPrincipalId; String? get pendingVerificationToken; String? get pendingVerificationPrincipalId; String? get pendingVerificationExpiresAtIso; String? get pendingChallengeNonce; String? get pendingChallengeExpiresAtIso; String? get lastRejectedNonce; String? get pendingForgetToken; String? get pendingForgetPrincipalId; int? get retryAfterEpochSeconds; bool get permissionRequestedOnce;
/// Create a copy of PushTokenState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PushTokenStateCopyWith<PushTokenState> get copyWith => _$PushTokenStateCopyWithImpl<PushTokenState>(this as PushTokenState, _$identity);

  /// Serializes this PushTokenState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PushTokenState&&(identical(other.currentToken, currentToken) || other.currentToken == currentToken)&&(identical(other.registeredToken, registeredToken) || other.registeredToken == registeredToken)&&(identical(other.registeredPrincipalId, registeredPrincipalId) || other.registeredPrincipalId == registeredPrincipalId)&&(identical(other.pendingVerificationToken, pendingVerificationToken) || other.pendingVerificationToken == pendingVerificationToken)&&(identical(other.pendingVerificationPrincipalId, pendingVerificationPrincipalId) || other.pendingVerificationPrincipalId == pendingVerificationPrincipalId)&&(identical(other.pendingVerificationExpiresAtIso, pendingVerificationExpiresAtIso) || other.pendingVerificationExpiresAtIso == pendingVerificationExpiresAtIso)&&(identical(other.pendingChallengeNonce, pendingChallengeNonce) || other.pendingChallengeNonce == pendingChallengeNonce)&&(identical(other.pendingChallengeExpiresAtIso, pendingChallengeExpiresAtIso) || other.pendingChallengeExpiresAtIso == pendingChallengeExpiresAtIso)&&(identical(other.lastRejectedNonce, lastRejectedNonce) || other.lastRejectedNonce == lastRejectedNonce)&&(identical(other.pendingForgetToken, pendingForgetToken) || other.pendingForgetToken == pendingForgetToken)&&(identical(other.pendingForgetPrincipalId, pendingForgetPrincipalId) || other.pendingForgetPrincipalId == pendingForgetPrincipalId)&&(identical(other.retryAfterEpochSeconds, retryAfterEpochSeconds) || other.retryAfterEpochSeconds == retryAfterEpochSeconds)&&(identical(other.permissionRequestedOnce, permissionRequestedOnce) || other.permissionRequestedOnce == permissionRequestedOnce));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currentToken,registeredToken,registeredPrincipalId,pendingVerificationToken,pendingVerificationPrincipalId,pendingVerificationExpiresAtIso,pendingChallengeNonce,pendingChallengeExpiresAtIso,lastRejectedNonce,pendingForgetToken,pendingForgetPrincipalId,retryAfterEpochSeconds,permissionRequestedOnce);

@override
String toString() {
  return 'PushTokenState(currentToken: $currentToken, registeredToken: $registeredToken, registeredPrincipalId: $registeredPrincipalId, pendingVerificationToken: $pendingVerificationToken, pendingVerificationPrincipalId: $pendingVerificationPrincipalId, pendingVerificationExpiresAtIso: $pendingVerificationExpiresAtIso, pendingChallengeNonce: $pendingChallengeNonce, pendingChallengeExpiresAtIso: $pendingChallengeExpiresAtIso, lastRejectedNonce: $lastRejectedNonce, pendingForgetToken: $pendingForgetToken, pendingForgetPrincipalId: $pendingForgetPrincipalId, retryAfterEpochSeconds: $retryAfterEpochSeconds, permissionRequestedOnce: $permissionRequestedOnce)';
}


}

/// @nodoc
abstract mixin class $PushTokenStateCopyWith<$Res>  {
  factory $PushTokenStateCopyWith(PushTokenState value, $Res Function(PushTokenState) _then) = _$PushTokenStateCopyWithImpl;
@useResult
$Res call({
 String? currentToken, String? registeredToken, String? registeredPrincipalId, String? pendingVerificationToken, String? pendingVerificationPrincipalId, String? pendingVerificationExpiresAtIso, String? pendingChallengeNonce, String? pendingChallengeExpiresAtIso, String? lastRejectedNonce, String? pendingForgetToken, String? pendingForgetPrincipalId, int? retryAfterEpochSeconds, bool permissionRequestedOnce
});




}
/// @nodoc
class _$PushTokenStateCopyWithImpl<$Res>
    implements $PushTokenStateCopyWith<$Res> {
  _$PushTokenStateCopyWithImpl(this._self, this._then);

  final PushTokenState _self;
  final $Res Function(PushTokenState) _then;

/// Create a copy of PushTokenState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentToken = freezed,Object? registeredToken = freezed,Object? registeredPrincipalId = freezed,Object? pendingVerificationToken = freezed,Object? pendingVerificationPrincipalId = freezed,Object? pendingVerificationExpiresAtIso = freezed,Object? pendingChallengeNonce = freezed,Object? pendingChallengeExpiresAtIso = freezed,Object? lastRejectedNonce = freezed,Object? pendingForgetToken = freezed,Object? pendingForgetPrincipalId = freezed,Object? retryAfterEpochSeconds = freezed,Object? permissionRequestedOnce = null,}) {
  return _then(_self.copyWith(
currentToken: freezed == currentToken ? _self.currentToken : currentToken // ignore: cast_nullable_to_non_nullable
as String?,registeredToken: freezed == registeredToken ? _self.registeredToken : registeredToken // ignore: cast_nullable_to_non_nullable
as String?,registeredPrincipalId: freezed == registeredPrincipalId ? _self.registeredPrincipalId : registeredPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,pendingVerificationToken: freezed == pendingVerificationToken ? _self.pendingVerificationToken : pendingVerificationToken // ignore: cast_nullable_to_non_nullable
as String?,pendingVerificationPrincipalId: freezed == pendingVerificationPrincipalId ? _self.pendingVerificationPrincipalId : pendingVerificationPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,pendingVerificationExpiresAtIso: freezed == pendingVerificationExpiresAtIso ? _self.pendingVerificationExpiresAtIso : pendingVerificationExpiresAtIso // ignore: cast_nullable_to_non_nullable
as String?,pendingChallengeNonce: freezed == pendingChallengeNonce ? _self.pendingChallengeNonce : pendingChallengeNonce // ignore: cast_nullable_to_non_nullable
as String?,pendingChallengeExpiresAtIso: freezed == pendingChallengeExpiresAtIso ? _self.pendingChallengeExpiresAtIso : pendingChallengeExpiresAtIso // ignore: cast_nullable_to_non_nullable
as String?,lastRejectedNonce: freezed == lastRejectedNonce ? _self.lastRejectedNonce : lastRejectedNonce // ignore: cast_nullable_to_non_nullable
as String?,pendingForgetToken: freezed == pendingForgetToken ? _self.pendingForgetToken : pendingForgetToken // ignore: cast_nullable_to_non_nullable
as String?,pendingForgetPrincipalId: freezed == pendingForgetPrincipalId ? _self.pendingForgetPrincipalId : pendingForgetPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,retryAfterEpochSeconds: freezed == retryAfterEpochSeconds ? _self.retryAfterEpochSeconds : retryAfterEpochSeconds // ignore: cast_nullable_to_non_nullable
as int?,permissionRequestedOnce: null == permissionRequestedOnce ? _self.permissionRequestedOnce : permissionRequestedOnce // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PushTokenState].
extension PushTokenStatePatterns on PushTokenState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PushTokenState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PushTokenState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PushTokenState value)  $default,){
final _that = this;
switch (_that) {
case _PushTokenState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PushTokenState value)?  $default,){
final _that = this;
switch (_that) {
case _PushTokenState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? currentToken,  String? registeredToken,  String? registeredPrincipalId,  String? pendingVerificationToken,  String? pendingVerificationPrincipalId,  String? pendingVerificationExpiresAtIso,  String? pendingChallengeNonce,  String? pendingChallengeExpiresAtIso,  String? lastRejectedNonce,  String? pendingForgetToken,  String? pendingForgetPrincipalId,  int? retryAfterEpochSeconds,  bool permissionRequestedOnce)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PushTokenState() when $default != null:
return $default(_that.currentToken,_that.registeredToken,_that.registeredPrincipalId,_that.pendingVerificationToken,_that.pendingVerificationPrincipalId,_that.pendingVerificationExpiresAtIso,_that.pendingChallengeNonce,_that.pendingChallengeExpiresAtIso,_that.lastRejectedNonce,_that.pendingForgetToken,_that.pendingForgetPrincipalId,_that.retryAfterEpochSeconds,_that.permissionRequestedOnce);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? currentToken,  String? registeredToken,  String? registeredPrincipalId,  String? pendingVerificationToken,  String? pendingVerificationPrincipalId,  String? pendingVerificationExpiresAtIso,  String? pendingChallengeNonce,  String? pendingChallengeExpiresAtIso,  String? lastRejectedNonce,  String? pendingForgetToken,  String? pendingForgetPrincipalId,  int? retryAfterEpochSeconds,  bool permissionRequestedOnce)  $default,) {final _that = this;
switch (_that) {
case _PushTokenState():
return $default(_that.currentToken,_that.registeredToken,_that.registeredPrincipalId,_that.pendingVerificationToken,_that.pendingVerificationPrincipalId,_that.pendingVerificationExpiresAtIso,_that.pendingChallengeNonce,_that.pendingChallengeExpiresAtIso,_that.lastRejectedNonce,_that.pendingForgetToken,_that.pendingForgetPrincipalId,_that.retryAfterEpochSeconds,_that.permissionRequestedOnce);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? currentToken,  String? registeredToken,  String? registeredPrincipalId,  String? pendingVerificationToken,  String? pendingVerificationPrincipalId,  String? pendingVerificationExpiresAtIso,  String? pendingChallengeNonce,  String? pendingChallengeExpiresAtIso,  String? lastRejectedNonce,  String? pendingForgetToken,  String? pendingForgetPrincipalId,  int? retryAfterEpochSeconds,  bool permissionRequestedOnce)?  $default,) {final _that = this;
switch (_that) {
case _PushTokenState() when $default != null:
return $default(_that.currentToken,_that.registeredToken,_that.registeredPrincipalId,_that.pendingVerificationToken,_that.pendingVerificationPrincipalId,_that.pendingVerificationExpiresAtIso,_that.pendingChallengeNonce,_that.pendingChallengeExpiresAtIso,_that.lastRejectedNonce,_that.pendingForgetToken,_that.pendingForgetPrincipalId,_that.retryAfterEpochSeconds,_that.permissionRequestedOnce);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PushTokenState implements PushTokenState {
  const _PushTokenState({this.currentToken, this.registeredToken, this.registeredPrincipalId, this.pendingVerificationToken, this.pendingVerificationPrincipalId, this.pendingVerificationExpiresAtIso, this.pendingChallengeNonce, this.pendingChallengeExpiresAtIso, this.lastRejectedNonce, this.pendingForgetToken, this.pendingForgetPrincipalId, this.retryAfterEpochSeconds, this.permissionRequestedOnce = false});
  factory _PushTokenState.fromJson(Map<String, dynamic> json) => _$PushTokenStateFromJson(json);

@override final  String? currentToken;
@override final  String? registeredToken;
@override final  String? registeredPrincipalId;
@override final  String? pendingVerificationToken;
@override final  String? pendingVerificationPrincipalId;
@override final  String? pendingVerificationExpiresAtIso;
@override final  String? pendingChallengeNonce;
@override final  String? pendingChallengeExpiresAtIso;
@override final  String? lastRejectedNonce;
@override final  String? pendingForgetToken;
@override final  String? pendingForgetPrincipalId;
@override final  int? retryAfterEpochSeconds;
@override@JsonKey() final  bool permissionRequestedOnce;

/// Create a copy of PushTokenState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PushTokenStateCopyWith<_PushTokenState> get copyWith => __$PushTokenStateCopyWithImpl<_PushTokenState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PushTokenStateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PushTokenState&&(identical(other.currentToken, currentToken) || other.currentToken == currentToken)&&(identical(other.registeredToken, registeredToken) || other.registeredToken == registeredToken)&&(identical(other.registeredPrincipalId, registeredPrincipalId) || other.registeredPrincipalId == registeredPrincipalId)&&(identical(other.pendingVerificationToken, pendingVerificationToken) || other.pendingVerificationToken == pendingVerificationToken)&&(identical(other.pendingVerificationPrincipalId, pendingVerificationPrincipalId) || other.pendingVerificationPrincipalId == pendingVerificationPrincipalId)&&(identical(other.pendingVerificationExpiresAtIso, pendingVerificationExpiresAtIso) || other.pendingVerificationExpiresAtIso == pendingVerificationExpiresAtIso)&&(identical(other.pendingChallengeNonce, pendingChallengeNonce) || other.pendingChallengeNonce == pendingChallengeNonce)&&(identical(other.pendingChallengeExpiresAtIso, pendingChallengeExpiresAtIso) || other.pendingChallengeExpiresAtIso == pendingChallengeExpiresAtIso)&&(identical(other.lastRejectedNonce, lastRejectedNonce) || other.lastRejectedNonce == lastRejectedNonce)&&(identical(other.pendingForgetToken, pendingForgetToken) || other.pendingForgetToken == pendingForgetToken)&&(identical(other.pendingForgetPrincipalId, pendingForgetPrincipalId) || other.pendingForgetPrincipalId == pendingForgetPrincipalId)&&(identical(other.retryAfterEpochSeconds, retryAfterEpochSeconds) || other.retryAfterEpochSeconds == retryAfterEpochSeconds)&&(identical(other.permissionRequestedOnce, permissionRequestedOnce) || other.permissionRequestedOnce == permissionRequestedOnce));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,currentToken,registeredToken,registeredPrincipalId,pendingVerificationToken,pendingVerificationPrincipalId,pendingVerificationExpiresAtIso,pendingChallengeNonce,pendingChallengeExpiresAtIso,lastRejectedNonce,pendingForgetToken,pendingForgetPrincipalId,retryAfterEpochSeconds,permissionRequestedOnce);

@override
String toString() {
  return 'PushTokenState(currentToken: $currentToken, registeredToken: $registeredToken, registeredPrincipalId: $registeredPrincipalId, pendingVerificationToken: $pendingVerificationToken, pendingVerificationPrincipalId: $pendingVerificationPrincipalId, pendingVerificationExpiresAtIso: $pendingVerificationExpiresAtIso, pendingChallengeNonce: $pendingChallengeNonce, pendingChallengeExpiresAtIso: $pendingChallengeExpiresAtIso, lastRejectedNonce: $lastRejectedNonce, pendingForgetToken: $pendingForgetToken, pendingForgetPrincipalId: $pendingForgetPrincipalId, retryAfterEpochSeconds: $retryAfterEpochSeconds, permissionRequestedOnce: $permissionRequestedOnce)';
}


}

/// @nodoc
abstract mixin class _$PushTokenStateCopyWith<$Res> implements $PushTokenStateCopyWith<$Res> {
  factory _$PushTokenStateCopyWith(_PushTokenState value, $Res Function(_PushTokenState) _then) = __$PushTokenStateCopyWithImpl;
@override @useResult
$Res call({
 String? currentToken, String? registeredToken, String? registeredPrincipalId, String? pendingVerificationToken, String? pendingVerificationPrincipalId, String? pendingVerificationExpiresAtIso, String? pendingChallengeNonce, String? pendingChallengeExpiresAtIso, String? lastRejectedNonce, String? pendingForgetToken, String? pendingForgetPrincipalId, int? retryAfterEpochSeconds, bool permissionRequestedOnce
});




}
/// @nodoc
class __$PushTokenStateCopyWithImpl<$Res>
    implements _$PushTokenStateCopyWith<$Res> {
  __$PushTokenStateCopyWithImpl(this._self, this._then);

  final _PushTokenState _self;
  final $Res Function(_PushTokenState) _then;

/// Create a copy of PushTokenState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentToken = freezed,Object? registeredToken = freezed,Object? registeredPrincipalId = freezed,Object? pendingVerificationToken = freezed,Object? pendingVerificationPrincipalId = freezed,Object? pendingVerificationExpiresAtIso = freezed,Object? pendingChallengeNonce = freezed,Object? pendingChallengeExpiresAtIso = freezed,Object? lastRejectedNonce = freezed,Object? pendingForgetToken = freezed,Object? pendingForgetPrincipalId = freezed,Object? retryAfterEpochSeconds = freezed,Object? permissionRequestedOnce = null,}) {
  return _then(_PushTokenState(
currentToken: freezed == currentToken ? _self.currentToken : currentToken // ignore: cast_nullable_to_non_nullable
as String?,registeredToken: freezed == registeredToken ? _self.registeredToken : registeredToken // ignore: cast_nullable_to_non_nullable
as String?,registeredPrincipalId: freezed == registeredPrincipalId ? _self.registeredPrincipalId : registeredPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,pendingVerificationToken: freezed == pendingVerificationToken ? _self.pendingVerificationToken : pendingVerificationToken // ignore: cast_nullable_to_non_nullable
as String?,pendingVerificationPrincipalId: freezed == pendingVerificationPrincipalId ? _self.pendingVerificationPrincipalId : pendingVerificationPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,pendingVerificationExpiresAtIso: freezed == pendingVerificationExpiresAtIso ? _self.pendingVerificationExpiresAtIso : pendingVerificationExpiresAtIso // ignore: cast_nullable_to_non_nullable
as String?,pendingChallengeNonce: freezed == pendingChallengeNonce ? _self.pendingChallengeNonce : pendingChallengeNonce // ignore: cast_nullable_to_non_nullable
as String?,pendingChallengeExpiresAtIso: freezed == pendingChallengeExpiresAtIso ? _self.pendingChallengeExpiresAtIso : pendingChallengeExpiresAtIso // ignore: cast_nullable_to_non_nullable
as String?,lastRejectedNonce: freezed == lastRejectedNonce ? _self.lastRejectedNonce : lastRejectedNonce // ignore: cast_nullable_to_non_nullable
as String?,pendingForgetToken: freezed == pendingForgetToken ? _self.pendingForgetToken : pendingForgetToken // ignore: cast_nullable_to_non_nullable
as String?,pendingForgetPrincipalId: freezed == pendingForgetPrincipalId ? _self.pendingForgetPrincipalId : pendingForgetPrincipalId // ignore: cast_nullable_to_non_nullable
as String?,retryAfterEpochSeconds: freezed == retryAfterEpochSeconds ? _self.retryAfterEpochSeconds : retryAfterEpochSeconds // ignore: cast_nullable_to_non_nullable
as int?,permissionRequestedOnce: null == permissionRequestedOnce ? _self.permissionRequestedOnce : permissionRequestedOnce // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
