import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/models/chat/chat_mark_read_reply.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_read_state.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';

@immutable
sealed class ChatRealtimeEvent {
  const ChatRealtimeEvent();
}

@immutable
class ChatRealtimeMessageEvent extends ChatRealtimeEvent {
  const ChatRealtimeMessageEvent(this.message);

  final ChatMessage message;
}

@immutable
class ChatRealtimeReceiptEvent extends ChatRealtimeEvent {
  const ChatRealtimeReceiptEvent({
    required this.readState,
    this.readerUnreadCount,
  });

  final ChatReadState readState;
  final int? readerUnreadCount;
}

@immutable
class ChatRealtimeSendReplyEvent extends ChatRealtimeEvent {
  const ChatRealtimeSendReplyEvent(this.reply);

  final ChatSendMessageReply reply;
}

@immutable
class ChatRealtimeMarkReadReplyEvent extends ChatRealtimeEvent {
  const ChatRealtimeMarkReadReplyEvent(this.reply);

  final ChatMarkReadReply reply;
}
