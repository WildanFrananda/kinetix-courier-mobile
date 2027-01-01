import 'package:flutter/foundation.dart';

@immutable
class ChatReadState {
  const ChatReadState({
    required this.conversationId,
    required this.reader,
    required this.lastReadMessageId,
    required this.updatedAtEpochMillis,
  });

  final String conversationId;
  final String reader;
  final String lastReadMessageId;
  final int updatedAtEpochMillis;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatReadState &&
            other.conversationId == conversationId &&
            other.reader == reader &&
            other.lastReadMessageId == lastReadMessageId &&
            other.updatedAtEpochMillis == updatedAtEpochMillis);
  }

  @override
  int get hashCode => Object.hash(
    conversationId,
    reader,
    lastReadMessageId,
    updatedAtEpochMillis,
  );
}
