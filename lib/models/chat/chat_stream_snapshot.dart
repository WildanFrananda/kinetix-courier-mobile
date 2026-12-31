import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';

@immutable
class ChatStreamSnapshot {
  const ChatStreamSnapshot({required this.connectionStatus, this.failure});

  final ChatConnectionStatus connectionStatus;
  final Failure? failure;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatStreamSnapshot &&
            other.connectionStatus == connectionStatus &&
            other.failure == failure);
  }

  @override
  int get hashCode => Object.hash(connectionStatus, failure);
}
