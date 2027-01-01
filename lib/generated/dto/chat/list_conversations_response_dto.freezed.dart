// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/chat/list_conversations_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ListConversationsResponseDto {

 List<ConversationSummaryDto> get conversations;
/// Create a copy of ListConversationsResponseDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListConversationsResponseDtoCopyWith<ListConversationsResponseDto> get copyWith => _$ListConversationsResponseDtoCopyWithImpl<ListConversationsResponseDto>(this as ListConversationsResponseDto, _$identity);

  /// Serializes this ListConversationsResponseDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListConversationsResponseDto&&const DeepCollectionEquality().equals(other.conversations, conversations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(conversations));

@override
String toString() {
  return 'ListConversationsResponseDto(conversations: $conversations)';
}


}

/// @nodoc
abstract mixin class $ListConversationsResponseDtoCopyWith<$Res>  {
  factory $ListConversationsResponseDtoCopyWith(ListConversationsResponseDto value, $Res Function(ListConversationsResponseDto) _then) = _$ListConversationsResponseDtoCopyWithImpl;
@useResult
$Res call({
 List<ConversationSummaryDto> conversations
});




}
/// @nodoc
class _$ListConversationsResponseDtoCopyWithImpl<$Res>
    implements $ListConversationsResponseDtoCopyWith<$Res> {
  _$ListConversationsResponseDtoCopyWithImpl(this._self, this._then);

  final ListConversationsResponseDto _self;
  final $Res Function(ListConversationsResponseDto) _then;

/// Create a copy of ListConversationsResponseDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversations = null,}) {
  return _then(_self.copyWith(
conversations: null == conversations ? _self.conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationSummaryDto>,
  ));
}

}


/// Adds pattern-matching-related methods to [ListConversationsResponseDto].
extension ListConversationsResponseDtoPatterns on ListConversationsResponseDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListConversationsResponseDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListConversationsResponseDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListConversationsResponseDto value)  $default,){
final _that = this;
switch (_that) {
case _ListConversationsResponseDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListConversationsResponseDto value)?  $default,){
final _that = this;
switch (_that) {
case _ListConversationsResponseDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ConversationSummaryDto> conversations)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListConversationsResponseDto() when $default != null:
return $default(_that.conversations);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ConversationSummaryDto> conversations)  $default,) {final _that = this;
switch (_that) {
case _ListConversationsResponseDto():
return $default(_that.conversations);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ConversationSummaryDto> conversations)?  $default,) {final _that = this;
switch (_that) {
case _ListConversationsResponseDto() when $default != null:
return $default(_that.conversations);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ListConversationsResponseDto implements ListConversationsResponseDto {
  const _ListConversationsResponseDto({final  List<ConversationSummaryDto> conversations = const <ConversationSummaryDto>[]}): _conversations = conversations;
  factory _ListConversationsResponseDto.fromJson(Map<String, dynamic> json) => _$ListConversationsResponseDtoFromJson(json);

 final  List<ConversationSummaryDto> _conversations;
@override@JsonKey() List<ConversationSummaryDto> get conversations {
  if (_conversations is EqualUnmodifiableListView) return _conversations;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conversations);
}


/// Create a copy of ListConversationsResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListConversationsResponseDtoCopyWith<_ListConversationsResponseDto> get copyWith => __$ListConversationsResponseDtoCopyWithImpl<_ListConversationsResponseDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ListConversationsResponseDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListConversationsResponseDto&&const DeepCollectionEquality().equals(other._conversations, _conversations));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_conversations));

@override
String toString() {
  return 'ListConversationsResponseDto(conversations: $conversations)';
}


}

/// @nodoc
abstract mixin class _$ListConversationsResponseDtoCopyWith<$Res> implements $ListConversationsResponseDtoCopyWith<$Res> {
  factory _$ListConversationsResponseDtoCopyWith(_ListConversationsResponseDto value, $Res Function(_ListConversationsResponseDto) _then) = __$ListConversationsResponseDtoCopyWithImpl;
@override @useResult
$Res call({
 List<ConversationSummaryDto> conversations
});




}
/// @nodoc
class __$ListConversationsResponseDtoCopyWithImpl<$Res>
    implements _$ListConversationsResponseDtoCopyWith<$Res> {
  __$ListConversationsResponseDtoCopyWithImpl(this._self, this._then);

  final _ListConversationsResponseDto _self;
  final $Res Function(_ListConversationsResponseDto) _then;

/// Create a copy of ListConversationsResponseDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversations = null,}) {
  return _then(_ListConversationsResponseDto(
conversations: null == conversations ? _self._conversations : conversations // ignore: cast_nullable_to_non_nullable
as List<ConversationSummaryDto>,
  ));
}


}

// dart format on
