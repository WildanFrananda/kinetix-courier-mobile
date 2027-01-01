// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/chat/open_conversation_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OpenConversationResponseDto {

 ConversationSummaryDto get conversation;
/// Create a copy of OpenConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OpenConversationResponseDtoCopyWith<OpenConversationResponseDto> get copyWith => _$OpenConversationResponseDtoCopyWithImpl<OpenConversationResponseDto>(this as OpenConversationResponseDto, _$identity);

  /// Serializes this OpenConversationResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OpenConversationResponseDto&&(identical(other.conversation, conversation) || other.conversation == conversation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,conversation);

@override
String toString() {
  return 'OpenConversationResponseDto(conversation: $conversation)';
}


}

/// @nodoc
abstract mixin class $OpenConversationResponseDtoCopyWith<$Res>  {
  factory $OpenConversationResponseDtoCopyWith(OpenConversationResponseDto value, $Res Function(OpenConversationResponseDto) _then) = _$OpenConversationResponseDtoCopyWithImpl;
@useResult
$Res call({
 ConversationSummaryDto conversation
});


$ConversationSummaryDtoCopyWith<$Res> get conversation;

}
/// @nodoc
class _$OpenConversationResponseDtoCopyWithImpl<$Res>
    implements $OpenConversationResponseDtoCopyWith<$Res> {
  _$OpenConversationResponseDtoCopyWithImpl(this._self, this._then);

  final OpenConversationResponseDto _self;
  final $Res Function(OpenConversationResponseDto) _then;

/// Create a copy of OpenConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversation = null,}) {
  return _then(_self.copyWith(
conversation: null == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as ConversationSummaryDto,
  ));
}
/// Create a copy of OpenConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSummaryDtoCopyWith<$Res> get conversation {
  
  return $ConversationSummaryDtoCopyWith<$Res>(_self.conversation, (value) {
    return _then(_self.copyWith(conversation: value));
  });
}
}


/// Adds pattern-matching-related methods to [OpenConversationResponseDto].
extension OpenConversationResponseDtoPatterns on OpenConversationResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OpenConversationResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OpenConversationResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OpenConversationResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _OpenConversationResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OpenConversationResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _OpenConversationResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ConversationSummaryDto conversation)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OpenConversationResponseDto() when $default != null:
return $default(_that.conversation);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ConversationSummaryDto conversation)  $default,) {final _that = this;
switch (_that) {
case _OpenConversationResponseDto():
return $default(_that.conversation);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ConversationSummaryDto conversation)?  $default,) {final _that = this;
switch (_that) {
case _OpenConversationResponseDto() when $default != null:
return $default(_that.conversation);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _OpenConversationResponseDto implements OpenConversationResponseDto {
  const _OpenConversationResponseDto({required this.conversation});
  factory _OpenConversationResponseDto.fromJson(Map<String, dynamic> json) => _$OpenConversationResponseDtoFromJson(json);

@override final  ConversationSummaryDto conversation;

/// Create a copy of OpenConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OpenConversationResponseDtoCopyWith<_OpenConversationResponseDto> get copyWith => __$OpenConversationResponseDtoCopyWithImpl<_OpenConversationResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OpenConversationResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OpenConversationResponseDto&&(identical(other.conversation, conversation) || other.conversation == conversation));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,conversation);

@override
String toString() {
  return 'OpenConversationResponseDto(conversation: $conversation)';
}


}

/// @nodoc
abstract mixin class _$OpenConversationResponseDtoCopyWith<$Res> implements $OpenConversationResponseDtoCopyWith<$Res> {
  factory _$OpenConversationResponseDtoCopyWith(_OpenConversationResponseDto value, $Res Function(_OpenConversationResponseDto) _then) = __$OpenConversationResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 ConversationSummaryDto conversation
});


@override $ConversationSummaryDtoCopyWith<$Res> get conversation;

}
/// @nodoc
class __$OpenConversationResponseDtoCopyWithImpl<$Res>
    implements _$OpenConversationResponseDtoCopyWith<$Res> {
  __$OpenConversationResponseDtoCopyWithImpl(this._self, this._then);

  final _OpenConversationResponseDto _self;
  final $Res Function(_OpenConversationResponseDto) _then;

/// Create a copy of OpenConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversation = null,}) {
  return _then(_OpenConversationResponseDto(
conversation: null == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as ConversationSummaryDto,
  ));
}

/// Create a copy of OpenConversationResponseDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationSummaryDtoCopyWith<$Res> get conversation {
  
  return $ConversationSummaryDtoCopyWith<$Res>(_self.conversation, (value) {
    return _then(_self.copyWith(conversation: value));
  });
}
}

// dart format on
