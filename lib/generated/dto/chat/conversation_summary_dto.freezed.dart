// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../../../dto/chat/conversation_summary_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ConversationSummaryDto {

 String get id; String get counterpart; String? get orderNumber;@JsonKey(fromJson: ProtoInt64Parser.parse) int? get startedAtMs;@JsonKey(fromJson: ProtoInt64Parser.parse) int? get unreadCount; String? get lastReadMessageId; bool get counterpartOnline;
/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationSummaryDtoCopyWith<ConversationSummaryDto> get copyWith => _$ConversationSummaryDtoCopyWithImpl<ConversationSummaryDto>(this as ConversationSummaryDto, _$identity);

  /// Serializes this ConversationSummaryDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.counterpart, counterpart) || other.counterpart == counterpart)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.startedAtMs, startedAtMs) || other.startedAtMs == startedAtMs)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.lastReadMessageId, lastReadMessageId) || other.lastReadMessageId == lastReadMessageId)&&(identical(other.counterpartOnline, counterpartOnline) || other.counterpartOnline == counterpartOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,counterpart,orderNumber,startedAtMs,unreadCount,lastReadMessageId,counterpartOnline);

@override
String toString() {
  return 'ConversationSummaryDto(id: $id, counterpart: $counterpart, orderNumber: $orderNumber, startedAtMs: $startedAtMs, unreadCount: $unreadCount, lastReadMessageId: $lastReadMessageId, counterpartOnline: $counterpartOnline)';
}


}

/// @nodoc
abstract mixin class $ConversationSummaryDtoCopyWith<$Res>  {
  factory $ConversationSummaryDtoCopyWith(ConversationSummaryDto value, $Res Function(ConversationSummaryDto) _then) = _$ConversationSummaryDtoCopyWithImpl;
@useResult
$Res call({
 String id, String counterpart, String? orderNumber,@JsonKey(fromJson: ProtoInt64Parser.parse) int? startedAtMs,@JsonKey(fromJson: ProtoInt64Parser.parse) int? unreadCount, String? lastReadMessageId, bool counterpartOnline
});




}
/// @nodoc
class _$ConversationSummaryDtoCopyWithImpl<$Res>
    implements $ConversationSummaryDtoCopyWith<$Res> {
  _$ConversationSummaryDtoCopyWithImpl(this._self, this._then);

  final ConversationSummaryDto _self;
  final $Res Function(ConversationSummaryDto) _then;

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? counterpart = null,Object? orderNumber = freezed,Object? startedAtMs = freezed,Object? unreadCount = freezed,Object? lastReadMessageId = freezed,Object? counterpartOnline = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,counterpart: null == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as String,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String?,startedAtMs: freezed == startedAtMs ? _self.startedAtMs : startedAtMs // ignore: cast_nullable_to_non_nullable
as int?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int?,lastReadMessageId: freezed == lastReadMessageId ? _self.lastReadMessageId : lastReadMessageId // ignore: cast_nullable_to_non_nullable
as String?,counterpartOnline: null == counterpartOnline ? _self.counterpartOnline : counterpartOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationSummaryDto].
extension ConversationSummaryDtoPatterns on ConversationSummaryDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationSummaryDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationSummaryDto value)  $default,){
final _that = this;
switch (_that) {
case _ConversationSummaryDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationSummaryDto value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String counterpart,  String? orderNumber, @JsonKey(fromJson: ProtoInt64Parser.parse)  int? startedAtMs, @JsonKey(fromJson: ProtoInt64Parser.parse)  int? unreadCount,  String? lastReadMessageId,  bool counterpartOnline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
return $default(_that.id,_that.counterpart,_that.orderNumber,_that.startedAtMs,_that.unreadCount,_that.lastReadMessageId,_that.counterpartOnline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String counterpart,  String? orderNumber, @JsonKey(fromJson: ProtoInt64Parser.parse)  int? startedAtMs, @JsonKey(fromJson: ProtoInt64Parser.parse)  int? unreadCount,  String? lastReadMessageId,  bool counterpartOnline)  $default,) {final _that = this;
switch (_that) {
case _ConversationSummaryDto():
return $default(_that.id,_that.counterpart,_that.orderNumber,_that.startedAtMs,_that.unreadCount,_that.lastReadMessageId,_that.counterpartOnline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String counterpart,  String? orderNumber, @JsonKey(fromJson: ProtoInt64Parser.parse)  int? startedAtMs, @JsonKey(fromJson: ProtoInt64Parser.parse)  int? unreadCount,  String? lastReadMessageId,  bool counterpartOnline)?  $default,) {final _that = this;
switch (_that) {
case _ConversationSummaryDto() when $default != null:
return $default(_that.id,_that.counterpart,_that.orderNumber,_that.startedAtMs,_that.unreadCount,_that.lastReadMessageId,_that.counterpartOnline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ConversationSummaryDto implements ConversationSummaryDto {
  const _ConversationSummaryDto({required this.id, required this.counterpart, this.orderNumber, @JsonKey(fromJson: ProtoInt64Parser.parse) this.startedAtMs, @JsonKey(fromJson: ProtoInt64Parser.parse) this.unreadCount, this.lastReadMessageId, this.counterpartOnline = false});
  factory _ConversationSummaryDto.fromJson(Map<String, dynamic> json) => _$ConversationSummaryDtoFromJson(json);

@override final  String id;
@override final  String counterpart;
@override final  String? orderNumber;
@override@JsonKey(fromJson: ProtoInt64Parser.parse) final  int? startedAtMs;
@override@JsonKey(fromJson: ProtoInt64Parser.parse) final  int? unreadCount;
@override final  String? lastReadMessageId;
@override@JsonKey() final  bool counterpartOnline;

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationSummaryDtoCopyWith<_ConversationSummaryDto> get copyWith => __$ConversationSummaryDtoCopyWithImpl<_ConversationSummaryDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ConversationSummaryDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationSummaryDto&&(identical(other.id, id) || other.id == id)&&(identical(other.counterpart, counterpart) || other.counterpart == counterpart)&&(identical(other.orderNumber, orderNumber) || other.orderNumber == orderNumber)&&(identical(other.startedAtMs, startedAtMs) || other.startedAtMs == startedAtMs)&&(identical(other.unreadCount, unreadCount) || other.unreadCount == unreadCount)&&(identical(other.lastReadMessageId, lastReadMessageId) || other.lastReadMessageId == lastReadMessageId)&&(identical(other.counterpartOnline, counterpartOnline) || other.counterpartOnline == counterpartOnline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,counterpart,orderNumber,startedAtMs,unreadCount,lastReadMessageId,counterpartOnline);

@override
String toString() {
  return 'ConversationSummaryDto(id: $id, counterpart: $counterpart, orderNumber: $orderNumber, startedAtMs: $startedAtMs, unreadCount: $unreadCount, lastReadMessageId: $lastReadMessageId, counterpartOnline: $counterpartOnline)';
}


}

/// @nodoc
abstract mixin class _$ConversationSummaryDtoCopyWith<$Res> implements $ConversationSummaryDtoCopyWith<$Res> {
  factory _$ConversationSummaryDtoCopyWith(_ConversationSummaryDto value, $Res Function(_ConversationSummaryDto) _then) = __$ConversationSummaryDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String counterpart, String? orderNumber,@JsonKey(fromJson: ProtoInt64Parser.parse) int? startedAtMs,@JsonKey(fromJson: ProtoInt64Parser.parse) int? unreadCount, String? lastReadMessageId, bool counterpartOnline
});




}
/// @nodoc
class __$ConversationSummaryDtoCopyWithImpl<$Res>
    implements _$ConversationSummaryDtoCopyWith<$Res> {
  __$ConversationSummaryDtoCopyWithImpl(this._self, this._then);

  final _ConversationSummaryDto _self;
  final $Res Function(_ConversationSummaryDto) _then;

/// Create a copy of ConversationSummaryDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? counterpart = null,Object? orderNumber = freezed,Object? startedAtMs = freezed,Object? unreadCount = freezed,Object? lastReadMessageId = freezed,Object? counterpartOnline = null,}) {
  return _then(_ConversationSummaryDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,counterpart: null == counterpart ? _self.counterpart : counterpart // ignore: cast_nullable_to_non_nullable
as String,orderNumber: freezed == orderNumber ? _self.orderNumber : orderNumber // ignore: cast_nullable_to_non_nullable
as String?,startedAtMs: freezed == startedAtMs ? _self.startedAtMs : startedAtMs // ignore: cast_nullable_to_non_nullable
as int?,unreadCount: freezed == unreadCount ? _self.unreadCount : unreadCount // ignore: cast_nullable_to_non_nullable
as int?,lastReadMessageId: freezed == lastReadMessageId ? _self.lastReadMessageId : lastReadMessageId // ignore: cast_nullable_to_non_nullable
as String?,counterpartOnline: null == counterpartOnline ? _self.counterpartOnline : counterpartOnline // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
