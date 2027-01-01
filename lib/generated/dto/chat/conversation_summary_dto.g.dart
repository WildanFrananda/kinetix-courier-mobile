// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/chat/conversation_summary_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConversationSummaryDto _$ConversationSummaryDtoFromJson(
  Map<String, dynamic> json,
) => _ConversationSummaryDto(
  id: json['id'] as String,
  counterpart: json['counterpart'] as String,
  orderNumber: json['orderNumber'] as String?,
  startedAtMs: ProtoInt64Parser.parse(json['startedAtMs']),
  unreadCount: ProtoInt64Parser.parse(json['unreadCount']),
  lastReadMessageId: json['lastReadMessageId'] as String?,
  counterpartOnline: json['counterpartOnline'] as bool? ?? false,
);

Map<String, dynamic> _$ConversationSummaryDtoToJson(
  _ConversationSummaryDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'counterpart': instance.counterpart,
  'orderNumber': instance.orderNumber,
  'startedAtMs': instance.startedAtMs,
  'unreadCount': instance.unreadCount,
  'lastReadMessageId': instance.lastReadMessageId,
  'counterpartOnline': instance.counterpartOnline,
};
