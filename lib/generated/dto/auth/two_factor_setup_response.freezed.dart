// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/auth/two_factor_setup_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorSetupResponse {

 String get twoFactorSecret; String get qrCodeUrl; bool get enabled;
/// Create a copy of TwoFactorSetupResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorSetupResponseCopyWith<TwoFactorSetupResponse> get copyWith => _$TwoFactorSetupResponseCopyWithImpl<TwoFactorSetupResponse>(this as TwoFactorSetupResponse, _$identity);

  /// Serializes this TwoFactorSetupResponse to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorSetupResponse&&(identical(other.twoFactorSecret, twoFactorSecret) || other.twoFactorSecret == twoFactorSecret)&&(identical(other.qrCodeUrl, qrCodeUrl) || other.qrCodeUrl == qrCodeUrl)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,twoFactorSecret,qrCodeUrl,enabled);

@override
String toString() {
  return 'TwoFactorSetupResponse(twoFactorSecret: $twoFactorSecret, qrCodeUrl: $qrCodeUrl, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class $TwoFactorSetupResponseCopyWith<$Res>  {
  factory $TwoFactorSetupResponseCopyWith(TwoFactorSetupResponse value, $Res Function(TwoFactorSetupResponse) _then) = _$TwoFactorSetupResponseCopyWithImpl;
@useResult
$Res call({
 String twoFactorSecret, String qrCodeUrl, bool enabled
});




}
/// @nodoc
class _$TwoFactorSetupResponseCopyWithImpl<$Res>
    implements $TwoFactorSetupResponseCopyWith<$Res> {
  _$TwoFactorSetupResponseCopyWithImpl(this._self, this._then);

  final TwoFactorSetupResponse _self;
  final $Res Function(TwoFactorSetupResponse) _then;

/// Create a copy of TwoFactorSetupResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? twoFactorSecret = null,Object? qrCodeUrl = null,Object? enabled = null,}) {
  return _then(_self.copyWith(
twoFactorSecret: null == twoFactorSecret ? _self.twoFactorSecret : twoFactorSecret // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: null == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorSetupResponse].
extension TwoFactorSetupResponsePatterns on TwoFactorSetupResponse {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorSetupResponse value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorSetupResponse() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorSetupResponse value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorSetupResponse():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorSetupResponse value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorSetupResponse() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String twoFactorSecret,  String qrCodeUrl,  bool enabled)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorSetupResponse() when $default != null:
return $default(_that.twoFactorSecret,_that.qrCodeUrl,_that.enabled);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String twoFactorSecret,  String qrCodeUrl,  bool enabled)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorSetupResponse():
return $default(_that.twoFactorSecret,_that.qrCodeUrl,_that.enabled);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String twoFactorSecret,  String qrCodeUrl,  bool enabled)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorSetupResponse() when $default != null:
return $default(_that.twoFactorSecret,_that.qrCodeUrl,_that.enabled);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorSetupResponse extends TwoFactorSetupResponse {
  const _TwoFactorSetupResponse({required this.twoFactorSecret, required this.qrCodeUrl, required this.enabled}): super._();
  factory _TwoFactorSetupResponse.fromJson(Map<String, dynamic> json) => _$TwoFactorSetupResponseFromJson(json);

@override final  String twoFactorSecret;
@override final  String qrCodeUrl;
@override final  bool enabled;

/// Create a copy of TwoFactorSetupResponse
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorSetupResponseCopyWith<_TwoFactorSetupResponse> get copyWith => __$TwoFactorSetupResponseCopyWithImpl<_TwoFactorSetupResponse>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorSetupResponseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorSetupResponse&&(identical(other.twoFactorSecret, twoFactorSecret) || other.twoFactorSecret == twoFactorSecret)&&(identical(other.qrCodeUrl, qrCodeUrl) || other.qrCodeUrl == qrCodeUrl)&&(identical(other.enabled, enabled) || other.enabled == enabled));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,twoFactorSecret,qrCodeUrl,enabled);

@override
String toString() {
  return 'TwoFactorSetupResponse(twoFactorSecret: $twoFactorSecret, qrCodeUrl: $qrCodeUrl, enabled: $enabled)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorSetupResponseCopyWith<$Res> implements $TwoFactorSetupResponseCopyWith<$Res> {
  factory _$TwoFactorSetupResponseCopyWith(_TwoFactorSetupResponse value, $Res Function(_TwoFactorSetupResponse) _then) = __$TwoFactorSetupResponseCopyWithImpl;
@override @useResult
$Res call({
 String twoFactorSecret, String qrCodeUrl, bool enabled
});




}
/// @nodoc
class __$TwoFactorSetupResponseCopyWithImpl<$Res>
    implements _$TwoFactorSetupResponseCopyWith<$Res> {
  __$TwoFactorSetupResponseCopyWithImpl(this._self, this._then);

  final _TwoFactorSetupResponse _self;
  final $Res Function(_TwoFactorSetupResponse) _then;

/// Create a copy of TwoFactorSetupResponse
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? twoFactorSecret = null,Object? qrCodeUrl = null,Object? enabled = null,}) {
  return _then(_TwoFactorSetupResponse(
twoFactorSecret: null == twoFactorSecret ? _self.twoFactorSecret : twoFactorSecret // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: null == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
