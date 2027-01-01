// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/notification/forget_device_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ForgetDeviceRequest {

@JsonKey(name: 'device_token') String get deviceToken;
/// Create a copy of ForgetDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForgetDeviceRequestCopyWith<ForgetDeviceRequest> get copyWith => _$ForgetDeviceRequestCopyWithImpl<ForgetDeviceRequest>(this as ForgetDeviceRequest, _$identity);

  /// Serializes this ForgetDeviceRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ForgetDeviceRequest&&(identical(other.deviceToken, deviceToken) || other.deviceToken == deviceToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceToken);

@override
String toString() {
  return 'ForgetDeviceRequest(deviceToken: $deviceToken)';
}


}

/// @nodoc
abstract mixin class $ForgetDeviceRequestCopyWith<$Res>  {
  factory $ForgetDeviceRequestCopyWith(ForgetDeviceRequest value, $Res Function(ForgetDeviceRequest) _then) = _$ForgetDeviceRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'device_token') String deviceToken
});




}
/// @nodoc
class _$ForgetDeviceRequestCopyWithImpl<$Res>
    implements $ForgetDeviceRequestCopyWith<$Res> {
  _$ForgetDeviceRequestCopyWithImpl(this._self, this._then);

  final ForgetDeviceRequest _self;
  final $Res Function(ForgetDeviceRequest) _then;

/// Create a copy of ForgetDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceToken = null,}) {
  return _then(_self.copyWith(
deviceToken: null == deviceToken ? _self.deviceToken : deviceToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ForgetDeviceRequest].
extension ForgetDeviceRequestPatterns on ForgetDeviceRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ForgetDeviceRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ForgetDeviceRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ForgetDeviceRequest value)  $default,){
final _that = this;
switch (_that) {
case _ForgetDeviceRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ForgetDeviceRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ForgetDeviceRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_token')  String deviceToken)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ForgetDeviceRequest() when $default != null:
return $default(_that.deviceToken);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_token')  String deviceToken)  $default,) {final _that = this;
switch (_that) {
case _ForgetDeviceRequest():
return $default(_that.deviceToken);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'device_token')  String deviceToken)?  $default,) {final _that = this;
switch (_that) {
case _ForgetDeviceRequest() when $default != null:
return $default(_that.deviceToken);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ForgetDeviceRequest implements ForgetDeviceRequest {
  const _ForgetDeviceRequest({@JsonKey(name: 'device_token') required this.deviceToken});
  factory _ForgetDeviceRequest.fromJson(Map<String, dynamic> json) => _$ForgetDeviceRequestFromJson(json);

@override@JsonKey(name: 'device_token') final  String deviceToken;

/// Create a copy of ForgetDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ForgetDeviceRequestCopyWith<_ForgetDeviceRequest> get copyWith => __$ForgetDeviceRequestCopyWithImpl<_ForgetDeviceRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ForgetDeviceRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ForgetDeviceRequest&&(identical(other.deviceToken, deviceToken) || other.deviceToken == deviceToken));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceToken);

@override
String toString() {
  return 'ForgetDeviceRequest(deviceToken: $deviceToken)';
}


}

/// @nodoc
abstract mixin class _$ForgetDeviceRequestCopyWith<$Res> implements $ForgetDeviceRequestCopyWith<$Res> {
  factory _$ForgetDeviceRequestCopyWith(_ForgetDeviceRequest value, $Res Function(_ForgetDeviceRequest) _then) = __$ForgetDeviceRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'device_token') String deviceToken
});




}
/// @nodoc
class __$ForgetDeviceRequestCopyWithImpl<$Res>
    implements _$ForgetDeviceRequestCopyWith<$Res> {
  __$ForgetDeviceRequestCopyWithImpl(this._self, this._then);

  final _ForgetDeviceRequest _self;
  final $Res Function(_ForgetDeviceRequest) _then;

/// Create a copy of ForgetDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceToken = null,}) {
  return _then(_ForgetDeviceRequest(
deviceToken: null == deviceToken ? _self.deviceToken : deviceToken // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
