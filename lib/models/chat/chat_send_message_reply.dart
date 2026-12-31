import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/models/chat/chat_command_status.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';

@immutable
class ChatSendMessageReply {
  const ChatSendMessageReply({
    required this.correlationId,
    required this.status,
    this.message,
    this.errorCode,
    this.duplicate = false,
    this.deliveredLive = false,
  });

  final String correlationId;
  final ChatCommandStatus status;
  final ChatMessage? message;
  final String? errorCode;
  final bool duplicate;
  final bool deliveredLive;

  ChatSendMessageReply copyWith({
    String? correlationId,
    ChatCommandStatus? status,
    ChatMessage? message,
    String? errorCode,
    bool? duplicate,
    bool? deliveredLive,
  }) {
    return new ChatSendMessageReply(
      correlationId: correlationId ?? this.correlationId,
      status: status ?? this.status,
      message: message ?? this.message,
      errorCode: errorCode ?? this.errorCode,
      duplicate: duplicate ?? this.duplicate,
      deliveredLive: deliveredLive ?? this.deliveredLive,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatSendMessageReply &&
            other.correlationId == correlationId &&
            other.status == status &&
            other.message == message &&
            other.errorCode == errorCode &&
            other.duplicate == duplicate &&
            other.deliveredLive == deliveredLive);
  }

  @override
  int get hashCode => Object.hash(
    correlationId,
    status,
    message,
    errorCode,
    duplicate,
    deliveredLive,
  );
}
