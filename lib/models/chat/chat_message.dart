import 'package:flutter/foundation.dart';

@immutable
class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.body,
    required this.sentAtEpochMillis,
    required this.clientMsgId,
  });

  final String id;
  final String conversationId;
  final String sender;
  final String body;
  final int sentAtEpochMillis;
  final String clientMsgId;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatMessage &&
            other.id == id &&
            other.conversationId == conversationId &&
            other.sender == sender &&
            other.body == body &&
            other.sentAtEpochMillis == sentAtEpochMillis &&
            other.clientMsgId == clientMsgId);
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversationId,
    sender,
    body,
    sentAtEpochMillis,
    clientMsgId,
  );
}
