// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/chat/open_conversation_request_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpenConversationRequestDto _$OpenConversationRequestDtoFromJson(
  Map<String, dynamic> json,
) => _OpenConversationRequestDto(
  counterpart: json['counterpart'] as String,
  orderNumber: json['orderNumber'] as String?,
);

Map<String, dynamic> _$OpenConversationRequestDtoToJson(
  _OpenConversationRequestDto instance,
) => <String, dynamic>{
  'counterpart': instance.counterpart,
  'orderNumber': ?instance.orderNumber,
};
