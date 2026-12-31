// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/chat/open_conversation_request_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OpenConversationRequestDto {

 String get counterpart;@JsonKey(includeIfNull: false) String? get orderNumber;
/// Create a copy of OpenConversationRequestDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenConversationRequestDtoCopyWith<OpenConversationRequestDto> get copyWith => _$OpenConversationRequestDtoCopyWithImpl<OpenConversationRequestDto>(this as OpenConversationRequestDto, _$identity);

  /// Serializes this OpenConversationRequestDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenConversationRequestDto&&(identical(other.counterpart, counterpart) || other.counterpart == counterpart)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,counterpart,orderNumber);

@override
String toString() {
  return 'OpenConversationRequestDto(counterpart: $counterpart, orderNumber: $orderNumber)';
}


}

/// @nodoc
abstract mixin class $OpenConversationRequestDtoCopyWith<$Res>  {
  factory $OpenConversationRequestDtoCopyWith(OpenConversationRequestDto value, $Res Function(OpenConversationRequestDto) _then) = _$OpenConversationRequestDtoCopyWithImpl;
@useResult
$Res call({
 String counterpart,@JsonKey(includeIfNull: false) String? orderNumber
});




}
/// @nodoc
class _$OpenConversationRequestDtoCopyWithImpl<$Res>
    implements $OpenConversationRequestDtoCopyWith<$Res> {
  _$OpenConversationRequestDtoCopyWithImpl(this._self, this._then);

  final OpenConversationRequestDto _self;
  final $Res Function(OpenConversationRequestDto) _then;

/// Create a copy of OpenConversationRequestDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? counterpart = null,Object? orderNumber = freezed,}) {
  return _then(_self.copyWith(
counterpart: null == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as String,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OpenConversationRequestDto].
extension OpenConversationRequestDtoPatterns on OpenConversationRequestDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenConversationRequestDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenConversationRequestDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenConversationRequestDto value)  $default,){
final _that = this;
switch (_that) {
case _OpenConversationRequestDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenConversationRequestDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpenConversationRequestDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String counterpart, @JsonKey(includeIfNull: false)  String? orderNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenConversationRequestDto() when $default != null:
return $default(_that.counterpart,_that.orderNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String counterpart, @JsonKey(includeIfNull: false)  String? orderNumber)  $default,) {final _that = this;
switch (_that) {
case _OpenConversationRequestDto():
return $default(_that.counterpart,_that.orderNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String counterpart, @JsonKey(includeIfNull: false)  String? orderNumber)?  $default,) {final _that = this;
switch (_that) {
case _OpenConversationRequestDto() when $default != null:
return $default(_that.counterpart,_that.orderNumber);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpenConversationRequestDto implements OpenConversationRequestDto {
  const _OpenConversationRequestDto({required this.counterpart, @JsonKey(includeIfNull: false) this.orderNumber});
  factory _OpenConversationRequestDto.fromJson(Map<String, dynamic> json) => _$OpenConversationRequestDtoFromJson(json);

@override final  String counterpart;
@override@JsonKey(includeIfNull: false) final  String? orderNumber;

/// Create a copy of OpenConversationRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenConversationRequestDtoCopyWith<_OpenConversationRequestDto> get copyWith => __$OpenConversationRequestDtoCopyWithImpl<_OpenConversationRequestDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenConversationRequestDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenConversationRequestDto&&(identical(other.counterpart, counterpart) || other.counterpart == counterpart)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,counterpart,orderNumber);

@override
String toString() {
  return 'OpenConversationRequestDto(counterpart: $counterpart, orderNumber: $orderNumber)';
}


}

/// @nodoc
abstract mixin class _$OpenConversationRequestDtoCopyWith<$Res> implements $OpenConversationRequestDtoCopyWith<$Res> {
  factory _$OpenConversationRequestDtoCopyWith(_OpenConversationRequestDto value, $Res Function(_OpenConversationRequestDto) _then) = __$OpenConversationRequestDtoCopyWithImpl;
@override @useResult
$Res call({
 String counterpart,@JsonKey(includeIfNull: false) String? orderNumber
});




}
/// @nodoc
class __$OpenConversationRequestDtoCopyWithImpl<$Res>
    implements _$OpenConversationRequestDtoCopyWith<$Res> {
  __$OpenConversationRequestDtoCopyWithImpl(this._self, this._then);

  final _OpenConversationRequestDto _self;
  final $Res Function(_OpenConversationRequestDto) _then;

/// Create a copy of OpenConversationRequestDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? counterpart = null,Object? orderNumber = freezed,}) {
  return _then(_OpenConversationRequestDto(
counterpart: null == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as String,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
