// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/notification/verify_device_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VerifyDeviceRequest {

@JsonKey(name: 'device_token') String get deviceToken; String get nonce;
/// Create a copy of VerifyDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VerifyDeviceRequestCopyWith<VerifyDeviceRequest> get copyWith => _$VerifyDeviceRequestCopyWithImpl<VerifyDeviceRequest>(this as VerifyDeviceRequest, _$identity);

  /// Serializes this VerifyDeviceRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VerifyDeviceRequest&&(identical(other.deviceToken, deviceToken) || other.deviceToken == deviceToken)&&(identical(other.nonce, nonce) || other.nonce == nonce));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceToken,nonce);

@override
String toString() {
  return 'VerifyDeviceRequest(deviceToken: $deviceToken, nonce: $nonce)';
}


}

/// @nodoc
abstract mixin class $VerifyDeviceRequestCopyWith<$Res>  {
  factory $VerifyDeviceRequestCopyWith(VerifyDeviceRequest value, $Res Function(VerifyDeviceRequest) _then) = _$VerifyDeviceRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'device_token') String deviceToken, String nonce
});




}
/// @nodoc
class _$VerifyDeviceRequestCopyWithImpl<$Res>
    implements $VerifyDeviceRequestCopyWith<$Res> {
  _$VerifyDeviceRequestCopyWithImpl(this._self, this._then);

  final VerifyDeviceRequest _self;
  final $Res Function(VerifyDeviceRequest) _then;

/// Create a copy of VerifyDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceToken = null,Object? nonce = null,}) {
  return _then(_self.copyWith(
deviceToken: null == deviceToken ? _self.deviceToken : deviceToken // ignore: cast_nullable_to_non_nullable
as String,nonce: null == nonce ? _self.nonce : nonce // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [VerifyDeviceRequest].
extension VerifyDeviceRequestPatterns on VerifyDeviceRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VerifyDeviceRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VerifyDeviceRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VerifyDeviceRequest value)  $default,){
final _that = this;
switch (_that) {
case _VerifyDeviceRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VerifyDeviceRequest value)?  $default,){
final _that = this;
switch (_that) {
case _VerifyDeviceRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_token')  String deviceToken,  String nonce)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VerifyDeviceRequest() when $default != null:
return $default(_that.deviceToken,_that.nonce);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_token')  String deviceToken,  String nonce)  $default,) {final _that = this;
switch (_that) {
case _VerifyDeviceRequest():
return $default(_that.deviceToken,_that.nonce);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'device_token')  String deviceToken,  String nonce)?  $default,) {final _that = this;
switch (_that) {
case _VerifyDeviceRequest() when $default != null:
return $default(_that.deviceToken,_that.nonce);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VerifyDeviceRequest implements VerifyDeviceRequest {
  const _VerifyDeviceRequest({@JsonKey(name: 'device_token') required this.deviceToken, required this.nonce});
  factory _VerifyDeviceRequest.fromJson(Map<String, dynamic> json) => _$VerifyDeviceRequestFromJson(json);

@override@JsonKey(name: 'device_token') final  String deviceToken;
@override final  String nonce;

/// Create a copy of VerifyDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VerifyDeviceRequestCopyWith<_VerifyDeviceRequest> get copyWith => __$VerifyDeviceRequestCopyWithImpl<_VerifyDeviceRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VerifyDeviceRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VerifyDeviceRequest&&(identical(other.deviceToken, deviceToken) || other.deviceToken == deviceToken)&&(identical(other.nonce, nonce) || other.nonce == nonce));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceToken,nonce);

@override
String toString() {
  return 'VerifyDeviceRequest(deviceToken: $deviceToken, nonce: $nonce)';
}


}

/// @nodoc
abstract mixin class _$VerifyDeviceRequestCopyWith<$Res> implements $VerifyDeviceRequestCopyWith<$Res> {
  factory _$VerifyDeviceRequestCopyWith(_VerifyDeviceRequest value, $Res Function(_VerifyDeviceRequest) _then) = __$VerifyDeviceRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'device_token') String deviceToken, String nonce
});




}
/// @nodoc
class __$VerifyDeviceRequestCopyWithImpl<$Res>
    implements _$VerifyDeviceRequestCopyWith<$Res> {
  __$VerifyDeviceRequestCopyWithImpl(this._self, this._then);

  final _VerifyDeviceRequest _self;
  final $Res Function(_VerifyDeviceRequest) _then;

/// Create a copy of VerifyDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceToken = null,Object? nonce = null,}) {
  return _then(_VerifyDeviceRequest(
deviceToken: null == deviceToken ? _self.deviceToken : deviceToken // ignore: cast_nullable_to_non_nullable
as String,nonce: null == nonce ? _self.nonce : nonce // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
