// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../models/auth/two_factor_setup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorSetup {

 String get secret; String get qrCodeUrl;
/// Create a copy of TwoFactorSetup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorSetupCopyWith<TwoFactorSetup> get copyWith => _$TwoFactorSetupCopyWithImpl<TwoFactorSetup>(this as TwoFactorSetup, _$identity);

  /// Serializes this TwoFactorSetup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorSetup&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.qrCodeUrl, qrCodeUrl) || other.qrCodeUrl == qrCodeUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,secret,qrCodeUrl);

@override
String toString() {
  return 'TwoFactorSetup(secret: $secret, qrCodeUrl: $qrCodeUrl)';
}


}

/// @nodoc
abstract mixin class $TwoFactorSetupCopyWith<$Res>  {
  factory $TwoFactorSetupCopyWith(TwoFactorSetup value, $Res Function(TwoFactorSetup) _then) = _$TwoFactorSetupCopyWithImpl;
@useResult
$Res call({
 String secret, String qrCodeUrl
});




}
/// @nodoc
class _$TwoFactorSetupCopyWithImpl<$Res>
    implements $TwoFactorSetupCopyWith<$Res> {
  _$TwoFactorSetupCopyWithImpl(this._self, this._then);

  final TwoFactorSetup _self;
  final $Res Function(TwoFactorSetup) _then;

/// Create a copy of TwoFactorSetup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? secret = null,Object? qrCodeUrl = null,}) {
  return _then(_self.copyWith(
secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: null == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorSetup].
extension TwoFactorSetupPatterns on TwoFactorSetup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorSetup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorSetup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorSetup value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorSetup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorSetup value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorSetup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String secret,  String qrCodeUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorSetup() when $default != null:
return $default(_that.secret,_that.qrCodeUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String secret,  String qrCodeUrl)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorSetup():
return $default(_that.secret,_that.qrCodeUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String secret,  String qrCodeUrl)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorSetup() when $default != null:
return $default(_that.secret,_that.qrCodeUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorSetup implements TwoFactorSetup {
  const _TwoFactorSetup({required this.secret, required this.qrCodeUrl});
  factory _TwoFactorSetup.fromJson(Map<String, dynamic> json) => _$TwoFactorSetupFromJson(json);

@override final  String secret;
@override final  String qrCodeUrl;

/// Create a copy of TwoFactorSetup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorSetupCopyWith<_TwoFactorSetup> get copyWith => __$TwoFactorSetupCopyWithImpl<_TwoFactorSetup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorSetupToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorSetup&&(identical(other.secret, secret) || other.secret == secret)&&(identical(other.qrCodeUrl, qrCodeUrl) || other.qrCodeUrl == qrCodeUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,secret,qrCodeUrl);

@override
String toString() {
  return 'TwoFactorSetup(secret: $secret, qrCodeUrl: $qrCodeUrl)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorSetupCopyWith<$Res> implements $TwoFactorSetupCopyWith<$Res> {
  factory _$TwoFactorSetupCopyWith(_TwoFactorSetup value, $Res Function(_TwoFactorSetup) _then) = __$TwoFactorSetupCopyWithImpl;
@override @useResult
$Res call({
 String secret, String qrCodeUrl
});




}
/// @nodoc
class __$TwoFactorSetupCopyWithImpl<$Res>
    implements _$TwoFactorSetupCopyWith<$Res> {
  __$TwoFactorSetupCopyWithImpl(this._self, this._then);

  final _TwoFactorSetup _self;
  final $Res Function(_TwoFactorSetup) _then;

/// Create a copy of TwoFactorSetup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? secret = null,Object? qrCodeUrl = null,}) {
  return _then(_TwoFactorSetup(
secret: null == secret ? _self.secret : secret // ignore: cast_nullable_to_non_nullable
as String,qrCodeUrl: null == qrCodeUrl ? _self.qrCodeUrl : qrCodeUrl // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
