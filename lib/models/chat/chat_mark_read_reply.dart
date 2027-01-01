import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/models/chat/chat_command_status.dart';
import 'package:kinetix_courier/models/chat/chat_read_state.dart';

@immutable
class ChatMarkReadReply {
  const ChatMarkReadReply({
    required this.correlationId,
    required this.status,
    this.readState,
    this.unreadCount = 0,
    this.advanced = false,
    this.errorCode,
  });

  final String correlationId;
  final ChatCommandStatus status;
  final ChatReadState? readState;
  final int unreadCount;
  final bool advanced;
  final String? errorCode;

  ChatMarkReadReply copyWith({
    String? correlationId,
    ChatCommandStatus? status,
    ChatReadState? readState,
    int? unreadCount,
    bool? advanced,
    String? errorCode,
  }) {
    return new ChatMarkReadReply(
      correlationId: correlationId ?? this.correlationId,
      status: status ?? this.status,
      readState: readState ?? this.readState,
      unreadCount: unreadCount ?? this.unreadCount,
      advanced: advanced ?? this.advanced,
      errorCode: errorCode ?? this.errorCode,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatMarkReadReply &&
            other.correlationId == correlationId &&
            other.status == status &&
            other.readState == readState &&
            other.unreadCount == unreadCount &&
            other.advanced == advanced &&
            other.errorCode == errorCode);
  }

  @override
  int get hashCode => Object.hash(
    correlationId,
    status,
    readState,
    unreadCount,
    advanced,
    errorCode,
  );
}
