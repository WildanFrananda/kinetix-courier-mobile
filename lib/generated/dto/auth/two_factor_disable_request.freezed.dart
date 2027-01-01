// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/auth/two_factor_disable_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TwoFactorDisableRequest {

 String get code; String get password;
/// Create a copy of TwoFactorDisableRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TwoFactorDisableRequestCopyWith<TwoFactorDisableRequest> get copyWith => _$TwoFactorDisableRequestCopyWithImpl<TwoFactorDisableRequest>(this as TwoFactorDisableRequest, _$identity);

  /// Serializes this TwoFactorDisableRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TwoFactorDisableRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.password, password) || other.password == password));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,password);

@override
String toString() {
  return 'TwoFactorDisableRequest(code: $code, password: $password)';
}


}

/// @nodoc
abstract mixin class $TwoFactorDisableRequestCopyWith<$Res>  {
  factory $TwoFactorDisableRequestCopyWith(TwoFactorDisableRequest value, $Res Function(TwoFactorDisableRequest) _then) = _$TwoFactorDisableRequestCopyWithImpl;
@useResult
$Res call({
 String code, String password
});




}
/// @nodoc
class _$TwoFactorDisableRequestCopyWithImpl<$Res>
    implements $TwoFactorDisableRequestCopyWith<$Res> {
  _$TwoFactorDisableRequestCopyWithImpl(this._self, this._then);

  final TwoFactorDisableRequest _self;
  final $Res Function(TwoFactorDisableRequest) _then;

/// Create a copy of TwoFactorDisableRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? password = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TwoFactorDisableRequest].
extension TwoFactorDisableRequestPatterns on TwoFactorDisableRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TwoFactorDisableRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TwoFactorDisableRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TwoFactorDisableRequest value)  $default,){
final _that = this;
switch (_that) {
case _TwoFactorDisableRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TwoFactorDisableRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TwoFactorDisableRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String password)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TwoFactorDisableRequest() when $default != null:
return $default(_that.code,_that.password);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String password)  $default,) {final _that = this;
switch (_that) {
case _TwoFactorDisableRequest():
return $default(_that.code,_that.password);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String password)?  $default,) {final _that = this;
switch (_that) {
case _TwoFactorDisableRequest() when $default != null:
return $default(_that.code,_that.password);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TwoFactorDisableRequest implements TwoFactorDisableRequest {
  const _TwoFactorDisableRequest({required this.code, required this.password});
  factory _TwoFactorDisableRequest.fromJson(Map<String, dynamic> json) => _$TwoFactorDisableRequestFromJson(json);

@override final  String code;
@override final  String password;

/// Create a copy of TwoFactorDisableRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TwoFactorDisableRequestCopyWith<_TwoFactorDisableRequest> get copyWith => __$TwoFactorDisableRequestCopyWithImpl<_TwoFactorDisableRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TwoFactorDisableRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TwoFactorDisableRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.password, password) || other.password == password));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,password);

@override
String toString() {
  return 'TwoFactorDisableRequest(code: $code, password: $password)';
}


}

/// @nodoc
abstract mixin class _$TwoFactorDisableRequestCopyWith<$Res> implements $TwoFactorDisableRequestCopyWith<$Res> {
  factory _$TwoFactorDisableRequestCopyWith(_TwoFactorDisableRequest value, $Res Function(_TwoFactorDisableRequest) _then) = __$TwoFactorDisableRequestCopyWithImpl;
@override @useResult
$Res call({
 String code, String password
});




}
/// @nodoc
class __$TwoFactorDisableRequestCopyWithImpl<$Res>
    implements _$TwoFactorDisableRequestCopyWith<$Res> {
  __$TwoFactorDisableRequestCopyWithImpl(this._self, this._then);

  final _TwoFactorDisableRequest _self;
  final $Res Function(_TwoFactorDisableRequest) _then;

/// Create a copy of TwoFactorDisableRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? password = null,}) {
  return _then(_TwoFactorDisableRequest(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
