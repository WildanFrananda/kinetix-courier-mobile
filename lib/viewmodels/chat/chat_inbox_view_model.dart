import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_conversation.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/chat/chat_inbox_ui_state.dart';

@injectable
class ChatInboxViewModel extends ChangeNotifier with SafeNotifyMixin {
  ChatInboxViewModel(this._router, this._chat) {
    _connectionStatus = _chat.currentConnectionStatus.connectionStatus;
    _connectionSub = _chat.acquireRealtimeConnection().listen(
      _onConnectionSnapshot,
    );
    _eventsSub = _chat.realtimeEvents.listen(_onRealtimeEvent);
    unawaited(_init());
  }

  final AppRouterState _router;
  final ChatRepository _chat;

  StreamSubscription<ChatStreamSnapshot>? _connectionSub;
  StreamSubscription<ChatRealtimeEvent>? _eventsSub;

  ChatInboxUiState _state = const ChatInboxLoading();
  ChatConnectionStatus _connectionStatus = ChatConnectionStatus.disconnected;
  List<ChatConversation> _conversations = const <ChatConversation>[];
  String? _myPrincipalId;
  bool _loadedOnce = false;
  bool _loading = false;
  Failure? _inlineError;

  ChatInboxUiState get state => _state;

  int get unreadCount {
    int total = 0;
    for (final ChatConversation conversation in _conversations) {
      total += conversation.unreadCount;
    }

    return total;
  }

  Future<void> ensureLoaded() async {
    if (_loadedOnce || _loading || isDisposed) {
      return;
    }

    await refresh();
  }

  Future<void> refresh() async {
    if (_loading || isDisposed) {
      return;
    }

    _loading = true;
    _inlineError = null;
    if (_loadedOnce) {
      _emitLoaded(refreshing: true);
    } else {
      _setState(new ChatInboxLoading(connectionStatus: _connectionStatus));
    }

    _myPrincipalId ??= await _chat.currentPrincipalId();
    final Result<List<ChatConversation>> result = await _chat
        .listConversations();
    if (isDisposed) {
      return;
    }

    _loading = false;
    switch (result) {
      case Ok<List<ChatConversation>>(:final List<ChatConversation> value):
        final Map<String, ChatConversation> previousById =
            <String, ChatConversation>{
              for (final ChatConversation existing in _conversations)
                existing.id: existing,
            };
        final List<ChatConversation> merged = value
            .map((ChatConversation incoming) {
              final ChatConversation? previous = previousById[incoming.id];

              return previous == null
                  ? incoming
                  : incoming.copyWith(
                      lastMessagePreview:
                          incoming.lastMessagePreview ??
                          previous.lastMessagePreview,
                      lastMessageAtEpochMillis:
                          incoming.lastMessageAtEpochMillis ??
                          previous.lastMessageAtEpochMillis,
                    );
            })
            .toList(growable: false);
        _conversations = _sorted(merged);
        _loadedOnce = true;
        _inlineError = null;
        _emitLoaded(refreshing: false);
      case Err<List<ChatConversation>>(:final Failure failure):
        if (_loadedOnce) {
          _inlineError = failure;
          _emitLoaded(refreshing: false);
        } else {
          _setState(
            new ChatInboxError(
              failure: failure,
              connectionStatus: _connectionStatus,
            ),
          );
        }
    }
  }

  void openConversation(
    ChatConversation conversation, {
    required String counterpartLabel,
  }) {
    _router.push(
      new ChatThreadRoute(
        conversationId: conversation.id,
        counterpartPrincipalId: conversation.counterpart,
        counterpartLabel: counterpartLabel,
        orderNumber: conversation.orderNumber,
        counterpartOnline: conversation.counterpartOnline,
      ),
    );
  }

  void back() => _router.pop();

  Future<void> _init() async {
    _myPrincipalId = await _chat.currentPrincipalId();
    if (!isDisposed) {
      await refresh();
    }
  }

  void _onConnectionSnapshot(ChatStreamSnapshot snapshot) {
    if (isDisposed) {
      return;
    }

    _connectionStatus = snapshot.connectionStatus;
    switch (_state) {
      case ChatInboxLoading():
        _setState(new ChatInboxLoading(connectionStatus: _connectionStatus));
      case ChatInboxLoaded():
        _emitLoaded(refreshing: _loading);
      case ChatInboxError(:final Failure failure):
        _setState(
          new ChatInboxError(
            failure: failure,
            connectionStatus: _connectionStatus,
          ),
        );
    }
  }

  void _onRealtimeEvent(ChatRealtimeEvent event) {
    if (isDisposed) {
      return;
    }

    switch (event) {
      case ChatRealtimeMessageEvent(:final ChatMessage message):
        final int index = _conversations.indexWhere(
          (ChatConversation c) => c.id == message.conversationId,
        );
        if (index < 0) {
          unawaited(refresh());

          return;
        }

        final ChatConversation existing = _conversations[index];
        final bool isFromCounterpart =
            _myPrincipalId == null || message.sender != _myPrincipalId;
        final ChatConversation updated = existing.copyWith(
          unreadCount: isFromCounterpart
              ? existing.unreadCount + 1
              : existing.unreadCount,
          lastMessagePreview: message.body,
          lastMessageAtEpochMillis: message.sentAtEpochMillis,
          counterpartOnline: isFromCounterpart
              ? true
              : existing.counterpartOnline,
        );
        final List<ChatConversation> next = List<ChatConversation>.of(
          _conversations,
        );
        next[index] = updated;
        _conversations = _sorted(next);
        if (_loadedOnce) {
          _emitLoaded(refreshing: _loading);
        }
      case ChatRealtimeReceiptEvent(
        :final readState,
        :final int? readerUnreadCount,
      ):
        if (_myPrincipalId != null &&
            readState.reader == _myPrincipalId &&
            readerUnreadCount != null) {
          _updateUnread(
            readState.conversationId,
            readerUnreadCount,
            lastReadMessageId: readState.lastReadMessageId,
          );
        }
      case ChatRealtimeMarkReadReplyEvent(:final reply):
        final String? conversationId = reply.readState?.conversationId;
        if (conversationId != null) {
          _updateUnread(
            conversationId,
            reply.unreadCount,
            lastReadMessageId: reply.readState?.lastReadMessageId,
          );
        }
      case ChatRealtimeSendReplyEvent():
        break;
    }
  }

  void _updateUnread(
    String conversationId,
    int unreadCount, {
    String? lastReadMessageId,
  }) {
    final int index = _conversations.indexWhere(
      (ChatConversation c) => c.id == conversationId,
    );
    if (index < 0) {
      return;
    }

    final ChatConversation existing = _conversations[index];
    final List<ChatConversation> next = List<ChatConversation>.of(
      _conversations,
    );
    next[index] = existing.copyWith(
      unreadCount: unreadCount < 0 ? 0 : unreadCount,
      lastReadMessageId: lastReadMessageId ?? existing.lastReadMessageId,
    );
    _conversations = List<ChatConversation>.unmodifiable(next);
    if (_loadedOnce) {
      _emitLoaded(refreshing: _loading);
    }
  }

  List<ChatConversation> _sorted(List<ChatConversation> source) {
    final List<ChatConversation> copy = List<ChatConversation>.of(source)
      ..sort(
        (ChatConversation a, ChatConversation b) =>
            b.sortTimestampMillis.compareTo(a.sortTimestampMillis),
      );

    return List<ChatConversation>.unmodifiable(copy);
  }

  void _emitLoaded({required bool refreshing}) {
    _setState(
      new ChatInboxLoaded(
        conversations: _conversations,
        connectionStatus: _connectionStatus,
        refreshing: refreshing,
        inlineError: _inlineError,
      ),
    );
  }

  void _setState(ChatInboxUiState next) {
    _state = next;
    safeNotifyListeners();
  }

  @override
  void dispose() {
    unawaited(_connectionSub?.cancel());
    unawaited(_eventsSub?.cancel());
    super.dispose();
  }
}
