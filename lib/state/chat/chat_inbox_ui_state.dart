import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_conversation.dart';

@immutable
sealed class ChatInboxUiState {
  const ChatInboxUiState({required this.connectionStatus});

  final ChatConnectionStatus connectionStatus;
}

@immutable
class ChatInboxLoading extends ChatInboxUiState {
  const ChatInboxLoading({
    super.connectionStatus = ChatConnectionStatus.disconnected,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatInboxLoading &&
            other.connectionStatus == connectionStatus);
  }

  @override
  int get hashCode => connectionStatus.hashCode;
}

@immutable
class ChatInboxLoaded extends ChatInboxUiState {
  const ChatInboxLoaded({
    required this.conversations,
    required super.connectionStatus,
    this.refreshing = false,
    this.inlineError,
  });

  final List<ChatConversation> conversations;
  final bool refreshing;
  final Failure? inlineError;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatInboxLoaded &&
            listEquals(other.conversations, conversations) &&
            other.connectionStatus == connectionStatus &&
            other.refreshing == refreshing &&
            other.inlineError == inlineError);
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(conversations),
    connectionStatus,
    refreshing,
    inlineError,
  );
}

@immutable
class ChatInboxError extends ChatInboxUiState {
  const ChatInboxError({
    required this.failure,
    required super.connectionStatus,
  });

  final Failure failure;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatInboxError &&
            other.failure == failure &&
            other.connectionStatus == connectionStatus);
  }

  @override
  int get hashCode => Object.hash(failure, connectionStatus);
}
