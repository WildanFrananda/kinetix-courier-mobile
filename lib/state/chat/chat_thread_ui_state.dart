import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_timeline_item.dart';

@immutable
sealed class ChatThreadUiState {
  const ChatThreadUiState({
    required this.counterpartLabel,
    required this.connectionStatus,
    this.orderNumber,
  });

  final String counterpartLabel;
  final ChatConnectionStatus connectionStatus;
  final String? orderNumber;
}

@immutable
class ChatThreadLoading extends ChatThreadUiState {
  const ChatThreadLoading({
    required super.counterpartLabel,
    super.connectionStatus = ChatConnectionStatus.disconnected,
    super.orderNumber,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatThreadLoading &&
            other.counterpartLabel == counterpartLabel &&
            other.connectionStatus == connectionStatus &&
            other.orderNumber == orderNumber);
  }

  @override
  int get hashCode =>
      Object.hash(counterpartLabel, connectionStatus, orderNumber);
}

@immutable
class ChatThreadLoaded extends ChatThreadUiState {
  const ChatThreadLoaded({
    required this.conversationId,
    required this.counterpartPrincipalId,
    required super.counterpartLabel,
    required this.items,
    required super.connectionStatus,
    required this.counterpartOnline,
    super.orderNumber,
    this.nextBefore,
    this.loadingOlder = false,
    this.draftMessage = '',
    this.validationError,
    this.actionError,
    this.connectionError,
  });

  final String conversationId;
  final String counterpartPrincipalId;
  final List<ChatTimelineItem> items;
  final bool counterpartOnline;
  final String? nextBefore;
  final bool loadingOlder;
  final String draftMessage;
  final Failure? validationError;
  final Failure? actionError;
  final Failure? connectionError;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatThreadLoaded &&
            other.conversationId == conversationId &&
            other.counterpartPrincipalId == counterpartPrincipalId &&
            other.counterpartLabel == counterpartLabel &&
            listEquals(other.items, items) &&
            other.connectionStatus == connectionStatus &&
            other.counterpartOnline == counterpartOnline &&
            other.orderNumber == orderNumber &&
            other.nextBefore == nextBefore &&
            other.loadingOlder == loadingOlder &&
            other.draftMessage == draftMessage &&
            other.validationError == validationError &&
            other.actionError == actionError &&
            other.connectionError == connectionError);
  }

  @override
  int get hashCode => Object.hash(
    conversationId,
    counterpartPrincipalId,
    counterpartLabel,
    Object.hashAll(items),
    connectionStatus,
    counterpartOnline,
    orderNumber,
    nextBefore,
    loadingOlder,
    draftMessage,
    validationError,
    actionError,
    connectionError,
  );
}

@immutable
class ChatThreadError extends ChatThreadUiState {
  const ChatThreadError({
    required super.counterpartLabel,
    required this.failure,
    required super.connectionStatus,
    super.orderNumber,
  });

  final Failure failure;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatThreadError &&
            other.counterpartLabel == counterpartLabel &&
            other.failure == failure &&
            other.connectionStatus == connectionStatus &&
            other.orderNumber == orderNumber);
  }

  @override
  int get hashCode =>
      Object.hash(counterpartLabel, failure, connectionStatus, orderNumber);
}
