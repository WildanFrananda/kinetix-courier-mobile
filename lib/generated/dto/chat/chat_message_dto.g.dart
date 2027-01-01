// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/chat/chat_message_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChatMessageDto _$ChatMessageDtoFromJson(Map<String, dynamic> json) =>
    _ChatMessageDto(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      sender: json['sender'] as String,
      body: json['body'] as String,
      sentAtMs: ProtoInt64Parser.parse(json['sentAtMs']),
      clientMsgId: json['clientMsgId'] as String? ?? '',
    );

Map<String, dynamic> _$ChatMessageDtoToJson(_ChatMessageDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'conversationId': instance.conversationId,
      'sender': instance.sender,
      'body': instance.body,
      'sentAtMs': instance.sentAtMs,
      'clientMsgId': instance.clientMsgId,
    };
