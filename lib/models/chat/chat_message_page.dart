import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';

@immutable
class ChatMessagePage {
  const ChatMessagePage({required this.messages, this.nextBefore});

  final List<ChatMessage> messages;
  final String? nextBefore;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatMessagePage &&
            listEquals(other.messages, messages) &&
            other.nextBefore == nextBefore);
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(messages), nextBefore);
}
