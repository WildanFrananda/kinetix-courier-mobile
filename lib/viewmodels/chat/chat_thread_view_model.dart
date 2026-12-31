import 'dart:async';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_message_page.dart';
import 'package:kinetix_courier/models/chat/chat_outgoing_status.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';
import 'package:kinetix_courier/models/chat/chat_timeline_item.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/chat/chat_input_validator.dart';
import 'package:kinetix_courier/state/chat/chat_thread_ui_state.dart';

@injectable
class ChatThreadViewModel extends ChangeNotifier with SafeNotifyMixin {
  ChatThreadViewModel(this._router, this._chat, this._validator);

  final AppRouterState _router;
  final ChatRepository _chat;
  final ChatInputValidator _validator;
  final Random _random = Random.secure();

  StreamSubscription<ChatStreamSnapshot>? _connectionSub;
  StreamSubscription<ChatRealtimeEvent>? _eventsSub;

  bool _bound = false;
  String _conversationId = '';
  String _counterpartPrincipalId = '';
  String _counterpartLabel = '';
  String? _orderNumber;
  bool _counterpartOnline = false;
  String? _myPrincipalId;
  String? _lastSentReadMessageId;
  String? _counterpartLastReadMessageId;
  ChatConnectionStatus _connectionStatus = ChatConnectionStatus.disconnected;
  Failure? _connectionError;
  ChatThreadUiState _state = const ChatThreadLoading(counterpartLabel: '');

  ChatThreadUiState get state => _state;

  void bind({
    required String conversationId,
    required String counterpartPrincipalId,
    required String counterpartLabel,
    String? orderNumber,
    bool counterpartOnline = false,
  }) {
    if (_bound) {
      return;
    }

    _bound = true;
    _conversationId = conversationId;
    _counterpartPrincipalId = counterpartPrincipalId;
    _counterpartLabel = counterpartLabel;
    _orderNumber = orderNumber;
    _counterpartOnline = counterpartOnline;
    _connectionStatus = _chat.currentConnectionStatus.connectionStatus;
    _connectionError = _chat.currentConnectionStatus.failure;
    _state = new ChatThreadLoading(
      counterpartLabel: _counterpartLabel,
      connectionStatus: _connectionStatus,
      orderNumber: _orderNumber,
    );

    _connectionSub = _chat.acquireRealtimeConnection().listen(
      _onConnectionSnapshot,
    );
    _eventsSub = _chat.realtimeEvents.listen(_onRealtimeEvent);
    unawaited(refresh());
  }

  Future<void> refresh() async {
    if (!_bound || isDisposed) {
      return;
    }

    if (_state is! ChatThreadLoaded) {
      _setState(
        new ChatThreadLoading(
          counterpartLabel: _counterpartLabel,
          connectionStatus: _connectionStatus,
          orderNumber: _orderNumber,
        ),
      );
    }

    _myPrincipalId ??= await _chat.currentPrincipalId();
    final Result<ChatMessagePage> result = await _chat.listMessages(
      conversationId: _conversationId,
    );
    if (isDisposed) {
      return;
    }

    switch (result) {
      case Ok<ChatMessagePage>(:final ChatMessagePage value):
        final List<ChatTimelineItem> serverItems = value.messages
            .map(_toTimelineItem)
            .toList(growable: false);
        final List<ChatTimelineItem> preservedLocal = _state is ChatThreadLoaded
            ? (_state as ChatThreadLoaded).items
                  .where(
                    (ChatTimelineItem item) =>
                        item.messageId == null &&
                        (item.outgoingStatus == ChatOutgoingStatus.sending ||
                            item.outgoingStatus == ChatOutgoingStatus.failed),
                  )
                  .toList(growable: false)
            : const <ChatTimelineItem>[];
        final String draft = _state is ChatThreadLoaded
            ? (_state as ChatThreadLoaded).draftMessage
            : '';
        final List<ChatTimelineItem> merged = _applyCounterpartReadStatus(
          <ChatTimelineItem>[...serverItems, ...preservedLocal],
        );
        _setState(
          new ChatThreadLoaded(
            conversationId: _conversationId,
            counterpartPrincipalId: _counterpartPrincipalId,
            counterpartLabel: _counterpartLabel,
            items: List<ChatTimelineItem>.unmodifiable(merged),
            connectionStatus: _connectionStatus,
            counterpartOnline: _counterpartOnline,
            orderNumber: _orderNumber,
            nextBefore: value.nextBefore,
            draftMessage: draft,
            connectionError: _connectionError,
          ),
        );
        _markLatestCounterpartMessageRead(merged);
      case Err<ChatMessagePage>(:final Failure failure):
        if (_state case final ChatThreadLoaded loaded) {
          _setState(_copyLoaded(loaded, actionError: failure));
        } else {
          _setState(
            new ChatThreadError(
              counterpartLabel: _counterpartLabel,
              failure: failure,
              connectionStatus: _connectionStatus,
              orderNumber: _orderNumber,
            ),
          );
        }
    }
  }

  Future<void> loadOlderMessages() async {
    final ChatThreadLoaded? loaded = _loaded;
    final String? cursor = loaded?.nextBefore;
    if (loaded == null || cursor == null || loaded.loadingOlder || isDisposed) {
      return;
    }

    _setState(_copyLoaded(loaded, loadingOlder: true, clearActionError: true));

    final Result<ChatMessagePage> result = await _chat.listMessages(
      conversationId: _conversationId,
      before: cursor,
    );
    if (isDisposed) {
      return;
    }

    final ChatThreadLoaded? latest = _loaded;
    if (latest == null) {
      return;
    }

    switch (result) {
      case Ok<ChatMessagePage>(:final ChatMessagePage value):
        final Set<String> seenIds = <String>{
          for (final ChatTimelineItem item in latest.items)
            if (item.messageId != null) item.messageId!,
        };
        final List<ChatTimelineItem> prepended = <ChatTimelineItem>[
          for (final ChatMessage msg in value.messages)
            if (seenIds.add(msg.id)) _toTimelineItem(msg),
        ];
        final List<ChatTimelineItem> merged = _applyCounterpartReadStatus(
          <ChatTimelineItem>[...prepended, ...latest.items],
        );
        _setState(
          _copyLoaded(
            latest,
            items: List<ChatTimelineItem>.unmodifiable(merged),
            nextBefore: value.messages.isEmpty ? null : value.nextBefore,
            updateNextBefore: true,
            loadingOlder: false,
          ),
        );
      case Err<ChatMessagePage>(:final Failure failure):
        _setState(
          _copyLoaded(latest, loadingOlder: false, actionError: failure),
        );
    }
  }

  void updateDraft(String nextDraft) {
    final ChatThreadLoaded? loaded = _loaded;
    if (loaded == null || loaded.draftMessage == nextDraft) {
      return;
    }

    _setState(
      _copyLoaded(
        loaded,
        draftMessage: nextDraft,
        clearValidationError: true,
        clearActionError: true,
      ),
    );
  }

  Future<void> sendDraft() async {
    final ChatThreadLoaded? loaded = _loaded;
    if (loaded == null || isDisposed) {
      return;
    }

    final Result<String> validated = _validator.validateMessageBody(
      loaded.draftMessage,
    );
    final String cleanBody;
    switch (validated) {
      case Ok<String>(:final String value):
        cleanBody = value;
      case Err<String>(:final Failure failure):
        _setState(_copyLoaded(loaded, validationError: failure));

        return;
    }

    final String clientMsgId = _newClientId();
    final ChatTimelineItem optimistic = new ChatTimelineItem(
      localKey: 'local:$clientMsgId',
      clientMsgId: clientMsgId,
      body: cleanBody,
      sentAtEpochMillis: clock.now().toUtc().millisecondsSinceEpoch,
      isFromCourier: true,
      outgoingStatus: ChatOutgoingStatus.sending,
    );

    final List<ChatTimelineItem> updatedItems = <ChatTimelineItem>[
      ...loaded.items,
      optimistic,
    ];
    _setState(
      _copyLoaded(
        loaded,
        items: List<ChatTimelineItem>.unmodifiable(updatedItems),
        draftMessage: '',
        clearValidationError: true,
        clearActionError: true,
      ),
    );

    await _dispatchSend(clientMsgId: clientMsgId, body: cleanBody);
  }

  Future<void> retryMessage(String localKey) async {
    final ChatThreadLoaded? loaded = _loaded;
    if (loaded == null || isDisposed) {
      return;
    }

    final int index = loaded.items.indexWhere(
      (ChatTimelineItem item) => item.localKey == localKey,
    );
    if (index < 0) {
      return;
    }

    final ChatTimelineItem target = loaded.items[index];
    final String clientMsgId = target.clientMsgId ?? _newClientId();
    final List<ChatTimelineItem> next = List<ChatTimelineItem>.of(loaded.items);
    next[index] = target.copyWith(
      clientMsgId: clientMsgId,
      outgoingStatus: ChatOutgoingStatus.sending,
      failure: null,
    );
    _setState(
      _copyLoaded(
        loaded,
        items: List<ChatTimelineItem>.unmodifiable(next),
        clearActionError: true,
      ),
    );

    await _dispatchSend(clientMsgId: clientMsgId, body: target.body);
  }

  void back() => _router.pop();

  Future<void> _dispatchSend({
    required String clientMsgId,
    required String body,
  }) async {
    final Result<ChatSendMessageReply> result = await _chat.sendMessage(
      conversationId: _conversationId,
      body: body,
      clientMsgId: clientMsgId,
    );
    if (isDisposed) {
      return;
    }

    final ChatThreadLoaded? latest = _loaded;
    if (latest == null) {
      return;
    }

    switch (result) {
      case Ok<ChatSendMessageReply>(value: final ChatSendMessageReply reply):
        final ChatMessage? confirmed = reply.message;
        if (confirmed != null) {
          _mergeConfirmedMessage(confirmed);
        } else {
          _updateOutgoingByClientId(
            clientMsgId,
            status: ChatOutgoingStatus.sent,
          );
        }
      case Err<ChatSendMessageReply>(:final Failure failure):
        _updateOutgoingByClientId(
          clientMsgId,
          status: ChatOutgoingStatus.failed,
          failure: failure,
        );
    }
  }

  void _onConnectionSnapshot(ChatStreamSnapshot snapshot) {
    if (isDisposed) {
      return;
    }

    _connectionStatus = snapshot.connectionStatus;
    _connectionError = snapshot.failure;
    switch (_state) {
      case ChatThreadLoading():
        _setState(
          new ChatThreadLoading(
            counterpartLabel: _counterpartLabel,
            connectionStatus: _connectionStatus,
            orderNumber: _orderNumber,
          ),
        );
      case final ChatThreadLoaded loaded:
        _setState(
          _copyLoaded(
            loaded,
            connectionStatus: _connectionStatus,
            connectionError: _connectionError,
            updateConnectionError: true,
          ),
        );
      case ChatThreadError(:final Failure failure):
        _setState(
          new ChatThreadError(
            counterpartLabel: _counterpartLabel,
            failure: failure,
            connectionStatus: _connectionStatus,
            orderNumber: _orderNumber,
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
        if (message.conversationId != _conversationId) {
          return;
        }
        if (message.sender == _counterpartPrincipalId) {
          _counterpartOnline = true;
        }
        _mergeConfirmedMessage(message);
      case ChatRealtimeReceiptEvent(:final readState):
        if (readState.conversationId != _conversationId) {
          return;
        }
        if (readState.reader == _counterpartPrincipalId) {
          _counterpartLastReadMessageId = readState.lastReadMessageId;
          final ChatThreadLoaded? loaded = _loaded;
          if (loaded != null) {
            _setState(
              _copyLoaded(
                loaded,
                items: List<ChatTimelineItem>.unmodifiable(
                  _applyCounterpartReadStatus(loaded.items),
                ),
              ),
            );
          }
        }
      case ChatRealtimeSendReplyEvent() || ChatRealtimeMarkReadReplyEvent():
        break;
    }
  }

  void _mergeConfirmedMessage(ChatMessage message) {
    final ChatThreadLoaded? loaded = _loaded;
    if (loaded == null) {
      return;
    }

    final ChatTimelineItem confirmedItem = _toTimelineItem(message);
    final List<ChatTimelineItem> next = List<ChatTimelineItem>.of(loaded.items);
    final int byServerId = next.indexWhere(
      (ChatTimelineItem item) => item.messageId == message.id,
    );
    if (byServerId >= 0) {
      next[byServerId] = confirmedItem;
    } else if (message.clientMsgId.isNotEmpty) {
      final int byClientId = next.indexWhere(
        (ChatTimelineItem item) => item.clientMsgId == message.clientMsgId,
      );
      if (byClientId >= 0) {
        next[byClientId] = confirmedItem;
      } else {
        next.add(confirmedItem);
      }
    } else {
      next.add(confirmedItem);
    }

    final List<ChatTimelineItem> annotated = _applyCounterpartReadStatus(next);
    _setState(
      _copyLoaded(
        loaded,
        items: List<ChatTimelineItem>.unmodifiable(annotated),
        counterpartOnline: _counterpartOnline,
      ),
    );
    _markLatestCounterpartMessageRead(annotated);
  }

  void _updateOutgoingByClientId(
    String clientMsgId, {
    required ChatOutgoingStatus status,
    Failure? failure,
  }) {
    final ChatThreadLoaded? loaded = _loaded;
    if (loaded == null) {
      return;
    }

    final int index = loaded.items.indexWhere(
      (ChatTimelineItem item) => item.clientMsgId == clientMsgId,
    );
    if (index < 0) {
      return;
    }

    final List<ChatTimelineItem> next = List<ChatTimelineItem>.of(loaded.items);
    next[index] = next[index].copyWith(
      outgoingStatus: status,
      failure: failure,
    );
    _setState(
      _copyLoaded(
        loaded,
        items: List<ChatTimelineItem>.unmodifiable(next),
        actionError: failure,
      ),
    );
  }

  void _markLatestCounterpartMessageRead(List<ChatTimelineItem> items) {
    String? latestCounterpartMsgId;
    for (int i = items.length - 1; i >= 0; i--) {
      final ChatTimelineItem item = items[i];
      if (!item.isFromCourier && item.messageId != null) {
        latestCounterpartMsgId = item.messageId;
        break;
      }
    }

    if (latestCounterpartMsgId == null ||
        latestCounterpartMsgId == _lastSentReadMessageId) {
      return;
    }

    _lastSentReadMessageId = latestCounterpartMsgId;
    unawaited(
      _chat.markRead(
        conversationId: _conversationId,
        lastReadMessageId: latestCounterpartMsgId,
        clientReqId: _newClientId(),
      ),
    );
  }

  ChatTimelineItem _toTimelineItem(ChatMessage message) {
    final bool isMine =
        _myPrincipalId != null && message.sender == _myPrincipalId;

    return new ChatTimelineItem(
      localKey: 'msg:${message.id}',
      messageId: message.id,
      clientMsgId: message.clientMsgId.isEmpty ? null : message.clientMsgId,
      body: message.body,
      sentAtEpochMillis: message.sentAtEpochMillis,
      isFromCourier: isMine,
      outgoingStatus: isMine ? ChatOutgoingStatus.sent : null,
    );
  }

  List<ChatTimelineItem> _applyCounterpartReadStatus(
    List<ChatTimelineItem> items,
  ) {
    final String? readId = _counterpartLastReadMessageId;
    if (readId == null) {
      return items;
    }

    final int readIndex = items.indexWhere(
      (ChatTimelineItem item) => item.messageId == readId,
    );
    if (readIndex < 0) {
      return items;
    }

    return <ChatTimelineItem>[
      for (int i = 0; i < items.length; i++)
        if (items[i].isFromCourier && i <= readIndex)
          items[i].copyWith(isReadByCounterpart: true)
        else
          items[i],
    ];
  }

  ChatThreadLoaded? get _loaded =>
      _state is ChatThreadLoaded ? _state as ChatThreadLoaded : null;

  ChatThreadLoaded _copyLoaded(
    ChatThreadLoaded current, {
    List<ChatTimelineItem>? items,
    ChatConnectionStatus? connectionStatus,
    bool? counterpartOnline,
    String? nextBefore,
    bool updateNextBefore = false,
    bool? loadingOlder,
    String? draftMessage,
    Failure? validationError,
    bool clearValidationError = false,
    Failure? actionError,
    bool clearActionError = false,
    Failure? connectionError,
    bool updateConnectionError = false,
  }) {
    return new ChatThreadLoaded(
      conversationId: current.conversationId,
      counterpartPrincipalId: current.counterpartPrincipalId,
      counterpartLabel: current.counterpartLabel,
      items: items ?? current.items,
      connectionStatus: connectionStatus ?? current.connectionStatus,
      counterpartOnline: counterpartOnline ?? current.counterpartOnline,
      orderNumber: current.orderNumber,
      nextBefore: updateNextBefore ? nextBefore : current.nextBefore,
      loadingOlder: loadingOlder ?? current.loadingOlder,
      draftMessage: draftMessage ?? current.draftMessage,
      validationError: clearValidationError
          ? null
          : (validationError ?? current.validationError),
      actionError: clearActionError
          ? null
          : (actionError ?? current.actionError),
      connectionError: updateConnectionError
          ? connectionError
          : current.connectionError,
    );
  }

  String _newClientId() {
    final int ts = clock.now().toUtc().millisecondsSinceEpoch;
    final StringBuffer hex = new StringBuffer();
    for (int i = 0; i < 6; i++) {
      hex.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }

    return 'c-$ts-$hex';
  }

  void _setState(ChatThreadUiState next) {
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
