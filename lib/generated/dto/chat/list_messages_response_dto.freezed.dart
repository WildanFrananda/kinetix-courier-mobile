// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/chat/list_messages_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListMessagesResponseDto {

 List<ChatMessageDto> get messages; String? get nextBefore;
/// Create a copy of ListMessagesResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListMessagesResponseDtoCopyWith<ListMessagesResponseDto> get copyWith => _$ListMessagesResponseDtoCopyWithImpl<ListMessagesResponseDto>(this as ListMessagesResponseDto, _$identity);

  /// Serializes this ListMessagesResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListMessagesResponseDto&&const DeepCollectionEquality().equals(other.messages, messages)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(messages),nextBefore);

@override
String toString() {
  return 'ListMessagesResponseDto(messages: $messages, nextBefore: $nextBefore)';
}


}

/// @nodoc
abstract mixin class $ListMessagesResponseDtoCopyWith<$Res>  {
  factory $ListMessagesResponseDtoCopyWith(ListMessagesResponseDto value, $Res Function(ListMessagesResponseDto) _then) = _$ListMessagesResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<ChatMessageDto> messages, String? nextBefore
});




}
/// @nodoc
class _$ListMessagesResponseDtoCopyWithImpl<$Res>
    implements $ListMessagesResponseDtoCopyWith<$Res> {
  _$ListMessagesResponseDtoCopyWithImpl(this._self, this._then);

  final ListMessagesResponseDto _self;
  final $Res Function(ListMessagesResponseDto) _then;

/// Create a copy of ListMessagesResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? nextBefore = freezed,}) {
  return _then(_self.copyWith(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ListMessagesResponseDto].
extension ListMessagesResponseDtoPatterns on ListMessagesResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListMessagesResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListMessagesResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListMessagesResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ListMessagesResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListMessagesResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ListMessagesResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessageDto> messages,  String? nextBefore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListMessagesResponseDto() when $default != null:
return $default(_that.messages,_that.nextBefore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessageDto> messages,  String? nextBefore)  $default,) {final _that = this;
switch (_that) {
case _ListMessagesResponseDto():
return $default(_that.messages,_that.nextBefore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessageDto> messages,  String? nextBefore)?  $default,) {final _that = this;
switch (_that) {
case _ListMessagesResponseDto() when $default != null:
return $default(_that.messages,_that.nextBefore);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListMessagesResponseDto implements ListMessagesResponseDto {
  const _ListMessagesResponseDto({final  List<ChatMessageDto> messages = const <ChatMessageDto>[], this.nextBefore}): _messages = messages;
  factory _ListMessagesResponseDto.fromJson(Map<String, dynamic> json) => _$ListMessagesResponseDtoFromJson(json);

 final  List<ChatMessageDto> _messages;
@override@JsonKey() List<ChatMessageDto> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

@override final  String? nextBefore;

/// Create a copy of ListMessagesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListMessagesResponseDtoCopyWith<_ListMessagesResponseDto> get copyWith => __$ListMessagesResponseDtoCopyWithImpl<_ListMessagesResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListMessagesResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListMessagesResponseDto&&const DeepCollectionEquality().equals(other._messages, _messages)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),nextBefore);

@override
String toString() {
  return 'ListMessagesResponseDto(messages: $messages, nextBefore: $nextBefore)';
}


}

/// @nodoc
abstract mixin class _$ListMessagesResponseDtoCopyWith<$Res> implements $ListMessagesResponseDtoCopyWith<$Res> {
  factory _$ListMessagesResponseDtoCopyWith(_ListMessagesResponseDto value, $Res Function(_ListMessagesResponseDto) _then) = __$ListMessagesResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessageDto> messages, String? nextBefore
});




}
/// @nodoc
class __$ListMessagesResponseDtoCopyWithImpl<$Res>
    implements _$ListMessagesResponseDtoCopyWith<$Res> {
  __$ListMessagesResponseDtoCopyWithImpl(this._self, this._then);

  final _ListMessagesResponseDto _self;
  final $Res Function(_ListMessagesResponseDto) _then;

/// Create a copy of ListMessagesResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? nextBefore = freezed,}) {
  return _then(_ListMessagesResponseDto(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessageDto>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
