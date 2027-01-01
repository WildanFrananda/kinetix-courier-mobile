import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/models/chat/chat_outgoing_status.dart';

@immutable
class ChatTimelineItem {
  const ChatTimelineItem({
    required this.localKey,
    required this.body,
    required this.sentAtEpochMillis,
    required this.isFromCourier,
    this.messageId,
    this.clientMsgId,
    this.outgoingStatus,
    this.failure,
    this.isReadByCounterpart = false,
  });

  final String localKey;
  final String? messageId;
  final String? clientMsgId;
  final String body;
  final int sentAtEpochMillis;
  final bool isFromCourier;
  final ChatOutgoingStatus? outgoingStatus;
  final Failure? failure;
  final bool isReadByCounterpart;

  static const Object _sentinel = Object();

  ChatTimelineItem copyWith({
    String? localKey,
    Object? messageId = _sentinel,
    Object? clientMsgId = _sentinel,
    String? body,
    int? sentAtEpochMillis,
    bool? isFromCourier,
    Object? outgoingStatus = _sentinel,
    Object? failure = _sentinel,
    bool? isReadByCounterpart,
  }) {
    return new ChatTimelineItem(
      localKey: localKey ?? this.localKey,
      messageId: identical(messageId, _sentinel)
          ? this.messageId
          : messageId as String?,
      clientMsgId: identical(clientMsgId, _sentinel)
          ? this.clientMsgId
          : clientMsgId as String?,
      body: body ?? this.body,
      sentAtEpochMillis: sentAtEpochMillis ?? this.sentAtEpochMillis,
      isFromCourier: isFromCourier ?? this.isFromCourier,
      outgoingStatus: identical(outgoingStatus, _sentinel)
          ? this.outgoingStatus
          : outgoingStatus as ChatOutgoingStatus?,
      failure: identical(failure, _sentinel)
          ? this.failure
          : failure as Failure?,
      isReadByCounterpart: isReadByCounterpart ?? this.isReadByCounterpart,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatTimelineItem &&
            other.localKey == localKey &&
            other.messageId == messageId &&
            other.clientMsgId == clientMsgId &&
            other.body == body &&
            other.sentAtEpochMillis == sentAtEpochMillis &&
            other.isFromCourier == isFromCourier &&
            other.outgoingStatus == outgoingStatus &&
            other.failure == failure &&
            other.isReadByCounterpart == isReadByCounterpart);
  }

  @override
  int get hashCode => Object.hash(
    localKey,
    messageId,
    clientMsgId,
    body,
    sentAtEpochMillis,
    isFromCourier,
    outgoingStatus,
    failure,
    isReadByCounterpart,
  );
}
