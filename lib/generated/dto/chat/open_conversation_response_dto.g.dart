// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/chat/open_conversation_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OpenConversationResponseDto _$OpenConversationResponseDtoFromJson(
  Map<String, dynamic> json,
) => _OpenConversationResponseDto(
  conversation: ConversationSummaryDto.fromJson(
    json['conversation'] as Map<String, dynamic>,
  ),
);

Map<String, dynamic> _$OpenConversationResponseDtoToJson(
  _OpenConversationResponseDto instance,
) => <String, dynamic>{'conversation': instance.conversation};
