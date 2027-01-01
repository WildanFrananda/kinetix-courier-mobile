// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/notification/register_device_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RegisterDeviceResponse {

 bool get registered;@JsonKey(name: 'already_registered') bool? get alreadyRegistered; String? get state;@JsonKey(name: 'expires_at') String? get expiresAt;
/// Create a copy of RegisterDeviceResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RegisterDeviceResponseCopyWith<RegisterDeviceResponse> get copyWith => _$RegisterDeviceResponseCopyWithImpl<RegisterDeviceResponse>(this as RegisterDeviceResponse, _$identity);

  /// Serializes this RegisterDeviceResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RegisterDeviceResponse&&(identical(other.registered, registered) || other.registered == registered)&&(identical(other.alreadyRegistered, alreadyRegistered) || other.alreadyRegistered == alreadyRegistered)&&(identical(other.state, state) || other.state == state)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,registered,alreadyRegistered,state,expiresAt);

@override
String toString() {
  return 'RegisterDeviceResponse(registered: $registered, alreadyRegistered: $alreadyRegistered, state: $state, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $RegisterDeviceResponseCopyWith<$Res>  {
  factory $RegisterDeviceResponseCopyWith(RegisterDeviceResponse value, $Res Function(RegisterDeviceResponse) _then) = _$RegisterDeviceResponseCopyWithImpl;
@useResult
$Res call({
 bool registered,@JsonKey(name: 'already_registered') bool? alreadyRegistered, String? state,@JsonKey(name: 'expires_at') String? expiresAt
});




}
/// @nodoc
class _$RegisterDeviceResponseCopyWithImpl<$Res>
    implements $RegisterDeviceResponseCopyWith<$Res> {
  _$RegisterDeviceResponseCopyWithImpl(this._self, this._then);

  final RegisterDeviceResponse _self;
  final $Res Function(RegisterDeviceResponse) _then;

/// Create a copy of RegisterDeviceResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? registered = null,Object? alreadyRegistered = freezed,Object? state = freezed,Object? expiresAt = freezed,}) {
  return _then(_self.copyWith(
registered: null == registered ? _self.registered : registered // ignore: cast_nullable_to_non_nullable
as bool,alreadyRegistered: freezed == alreadyRegistered ? _self.alreadyRegistered : alreadyRegistered // ignore: cast_nullable_to_non_nullable
as bool?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RegisterDeviceResponse].
extension RegisterDeviceResponsePatterns on RegisterDeviceResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RegisterDeviceResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RegisterDeviceResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RegisterDeviceResponse value)  $default,){
final _that = this;
switch (_that) {
case _RegisterDeviceResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RegisterDeviceResponse value)?  $default,){
final _that = this;
switch (_that) {
case _RegisterDeviceResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool registered, @JsonKey(name: 'already_registered')  bool? alreadyRegistered,  String? state, @JsonKey(name: 'expires_at')  String? expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RegisterDeviceResponse() when $default != null:
return $default(_that.registered,_that.alreadyRegistered,_that.state,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool registered, @JsonKey(name: 'already_registered')  bool? alreadyRegistered,  String? state, @JsonKey(name: 'expires_at')  String? expiresAt)  $default,) {final _that = this;
switch (_that) {
case _RegisterDeviceResponse():
return $default(_that.registered,_that.alreadyRegistered,_that.state,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool registered, @JsonKey(name: 'already_registered')  bool? alreadyRegistered,  String? state, @JsonKey(name: 'expires_at')  String? expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _RegisterDeviceResponse() when $default != null:
return $default(_that.registered,_that.alreadyRegistered,_that.state,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RegisterDeviceResponse implements RegisterDeviceResponse {
  const _RegisterDeviceResponse({required this.registered, @JsonKey(name: 'already_registered') this.alreadyRegistered, this.state, @JsonKey(name: 'expires_at') this.expiresAt});
  factory _RegisterDeviceResponse.fromJson(Map<String, dynamic> json) => _$RegisterDeviceResponseFromJson(json);

@override final  bool registered;
@override@JsonKey(name: 'already_registered') final  bool? alreadyRegistered;
@override final  String? state;
@override@JsonKey(name: 'expires_at') final  String? expiresAt;

/// Create a copy of RegisterDeviceResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RegisterDeviceResponseCopyWith<_RegisterDeviceResponse> get copyWith => __$RegisterDeviceResponseCopyWithImpl<_RegisterDeviceResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RegisterDeviceResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _RegisterDeviceResponse&&(identical(other.registered, registered) || other.registered == registered)&&(identical(other.alreadyRegistered, alreadyRegistered) || other.alreadyRegistered == alreadyRegistered)&&(identical(other.state, state) || other.state == state)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,registered,alreadyRegistered,state,expiresAt);

@override
String toString() {
  return 'RegisterDeviceResponse(registered: $registered, alreadyRegistered: $alreadyRegistered, state: $state, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$RegisterDeviceResponseCopyWith<$Res> implements $RegisterDeviceResponseCopyWith<$Res> {
  factory _$RegisterDeviceResponseCopyWith(_RegisterDeviceResponse value, $Res Function(_RegisterDeviceResponse) _then) = __$RegisterDeviceResponseCopyWithImpl;
@override @useResult
$Res call({
 bool registered,@JsonKey(name: 'already_registered') bool? alreadyRegistered, String? state,@JsonKey(name: 'expires_at') String? expiresAt
});




}
/// @nodoc
class __$RegisterDeviceResponseCopyWithImpl<$Res>
    implements _$RegisterDeviceResponseCopyWith<$Res> {
  __$RegisterDeviceResponseCopyWithImpl(this._self, this._then);

  final _RegisterDeviceResponse _self;
  final $Res Function(_RegisterDeviceResponse) _then;

/// Create a copy of RegisterDeviceResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? registered = null,Object? alreadyRegistered = freezed,Object? state = freezed,Object? expiresAt = freezed,}) {
  return _then(_RegisterDeviceResponse(
registered: null == registered ? _self.registered : registered // ignore: cast_nullable_to_non_nullable
as bool,alreadyRegistered: freezed == alreadyRegistered ? _self.alreadyRegistered : alreadyRegistered // ignore: cast_nullable_to_non_nullable
as bool?,state: freezed == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String?,expiresAt: freezed == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
