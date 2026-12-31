// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/chat/list_conversations_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ListConversationsResponseDto _$ListConversationsResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ListConversationsResponseDto(
  conversations:
      (json['conversations'] as List<dynamic>?)
          ?.map(
            (e) => ConversationSummaryDto.fromJson(e as Map<String, dynamic>),
          )
          .toList() ??
      const <ConversationSummaryDto>[],
);

Map<String, dynamic> _$ListConversationsResponseDtoToJson(
  _ListConversationsResponseDto instance,
) => <String, dynamic>{'conversations': instance.conversations};
