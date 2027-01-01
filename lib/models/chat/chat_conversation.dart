import 'package:flutter/foundation.dart';

@immutable
class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.counterpart,
    required this.startedAtEpochMillis,
    required this.unreadCount,
    required this.counterpartOnline,
    this.orderNumber,
    this.lastReadMessageId,
    this.lastMessagePreview,
    this.lastMessageAtEpochMillis,
  });

  final String id;
  final String counterpart;
  final String? orderNumber;
  final int startedAtEpochMillis;
  final int unreadCount;
  final String? lastReadMessageId;
  final bool counterpartOnline;
  final String? lastMessagePreview;
  final int? lastMessageAtEpochMillis;

  static const Object _sentinel = Object();

  int get sortTimestampMillis =>
      lastMessageAtEpochMillis ?? startedAtEpochMillis;

  ChatConversation copyWith({
    String? id,
    String? counterpart,
    Object? orderNumber = _sentinel,
    int? startedAtEpochMillis,
    int? unreadCount,
    Object? lastReadMessageId = _sentinel,
    bool? counterpartOnline,
    Object? lastMessagePreview = _sentinel,
    Object? lastMessageAtEpochMillis = _sentinel,
  }) {
    return new ChatConversation(
      id: id ?? this.id,
      counterpart: counterpart ?? this.counterpart,
      orderNumber: identical(orderNumber, _sentinel)
          ? this.orderNumber
          : orderNumber as String?,
      startedAtEpochMillis: startedAtEpochMillis ?? this.startedAtEpochMillis,
      unreadCount: unreadCount ?? this.unreadCount,
      lastReadMessageId: identical(lastReadMessageId, _sentinel)
          ? this.lastReadMessageId
          : lastReadMessageId as String?,
      counterpartOnline: counterpartOnline ?? this.counterpartOnline,
      lastMessagePreview: identical(lastMessagePreview, _sentinel)
          ? this.lastMessagePreview
          : lastMessagePreview as String?,
      lastMessageAtEpochMillis: identical(lastMessageAtEpochMillis, _sentinel)
          ? this.lastMessageAtEpochMillis
          : lastMessageAtEpochMillis as int?,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChatConversation &&
            other.id == id &&
            other.counterpart == counterpart &&
            other.orderNumber == orderNumber &&
            other.startedAtEpochMillis == startedAtEpochMillis &&
            other.unreadCount == unreadCount &&
            other.lastReadMessageId == lastReadMessageId &&
            other.counterpartOnline == counterpartOnline &&
            other.lastMessagePreview == lastMessagePreview &&
            other.lastMessageAtEpochMillis == lastMessageAtEpochMillis);
  }

  @override
  int get hashCode => Object.hash(
    id,
    counterpart,
    orderNumber,
    startedAtEpochMillis,
    unreadCount,
    lastReadMessageId,
    counterpartOnline,
    lastMessagePreview,
    lastMessageAtEpochMillis,
  );
}
