// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/chat/list_messages_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ListMessagesResponseDto _$ListMessagesResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ListMessagesResponseDto(
  messages:
      (json['messages'] as List<dynamic>?)
          ?.map((e) => ChatMessageDto.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const <ChatMessageDto>[],
  nextBefore: json['nextBefore'] as String?,
);

Map<String, dynamic> _$ListMessagesResponseDtoToJson(
  _ListMessagesResponseDto instance,
) => <String, dynamic>{
  'messages': instance.messages,
  'nextBefore': instance.nextBefore,
};
