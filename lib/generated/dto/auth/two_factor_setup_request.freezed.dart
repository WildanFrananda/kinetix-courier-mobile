// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/auth/two_factor_setup_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorSetupRequest {

 String get password;
/// Create a copy of TwoFactorSetupRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorSetupRequestCopyWith<TwoFactorSetupRequest> get copyWith => _$TwoFactorSetupRequestCopyWithImpl<TwoFactorSetupRequest>(this as TwoFactorSetupRequest, _$identity);

  /// Serializes this TwoFactorSetupRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorSetupRequest&&(identical(other.password, password) || other.password == password));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,password);

@override
String toString() {
  return 'TwoFactorSetupRequest(password: $password)';
}


}

/// @nodoc
abstract mixin class $TwoFactorSetupRequestCopyWith<$Res>  {
  factory $TwoFactorSetupRequestCopyWith(TwoFactorSetupRequest value, $Res Function(TwoFactorSetupRequest) _then) = _$TwoFactorSetupRequestCopyWithImpl;
@useResult
$Res call({
 String password
});




}
/// @nodoc
class _$TwoFactorSetupRequestCopyWithImpl<$Res>
    implements $TwoFactorSetupRequestCopyWith<$Res> {
  _$TwoFactorSetupRequestCopyWithImpl(this._self, this._then);

  final TwoFactorSetupRequest _self;
  final $Res Function(TwoFactorSetupRequest) _then;

/// Create a copy of TwoFactorSetupRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? password = null,}) {
  return _then(_self.copyWith(
password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorSetupRequest].
extension TwoFactorSetupRequestPatterns on TwoFactorSetupRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorSetupRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorSetupRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorSetupRequest value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorSetupRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorSetupRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorSetupRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String password)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorSetupRequest() when $default != null:
return $default(_that.password);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String password)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorSetupRequest():
return $default(_that.password);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String password)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorSetupRequest() when $default != null:
return $default(_that.password);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorSetupRequest implements TwoFactorSetupRequest {
  const _TwoFactorSetupRequest({required this.password});
  factory _TwoFactorSetupRequest.fromJson(Map<String, dynamic> json) => _$TwoFactorSetupRequestFromJson(json);

@override final  String password;

/// Create a copy of TwoFactorSetupRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorSetupRequestCopyWith<_TwoFactorSetupRequest> get copyWith => __$TwoFactorSetupRequestCopyWithImpl<_TwoFactorSetupRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorSetupRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorSetupRequest&&(identical(other.password, password) || other.password == password));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,password);

@override
String toString() {
  return 'TwoFactorSetupRequest(password: $password)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorSetupRequestCopyWith<$Res> implements $TwoFactorSetupRequestCopyWith<$Res> {
  factory _$TwoFactorSetupRequestCopyWith(_TwoFactorSetupRequest value, $Res Function(_TwoFactorSetupRequest) _then) = __$TwoFactorSetupRequestCopyWithImpl;
@override @useResult
$Res call({
 String password
});




}
/// @nodoc
class __$TwoFactorSetupRequestCopyWithImpl<$Res>
    implements _$TwoFactorSetupRequestCopyWith<$Res> {
  __$TwoFactorSetupRequestCopyWithImpl(this._self, this._then);

  final _TwoFactorSetupRequest _self;
  final $Res Function(_TwoFactorSetupRequest) _then;

/// Create a copy of TwoFactorSetupRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? password = null,}) {
  return _then(_TwoFactorSetupRequest(
password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
