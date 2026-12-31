import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:clock/clock.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/chat/chat_command_status.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_mark_read_reply.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/chat/chat_input_validator.dart';
import 'package:kinetix_courier/services/chat/chat_mqtt_client.dart';
import 'package:kinetix_courier/services/chat/chat_mqtt_topics.dart';
import 'package:kinetix_courier/services/chat/communication_error_classifier.dart';
import 'package:kinetix_courier/services/chat/communication_proto_codec.dart';
import 'package:kinetix_courier/services/chat/jwt_expiry_extractor.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_config.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_handle.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet_codec.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport_listener.dart';

@LazySingleton(as: ChatMqttClient)
class DefaultChatMqttClient implements ChatMqttClient {
  DefaultChatMqttClient(
    this._transport,
    this._packetCodec,
    this._protoCodec,
    this._validator,
    this._errorClassifier,
    this._jwtExpiryExtractor,
    this._tokenStore,
    this._renewer,
  );

  static const int _keepAliveSeconds = 30;
  static const int _proactiveRefreshMarginSeconds = 60;
  static const Duration _pingInterval = Duration(seconds: 20);
  static const Duration _pongTimeout = Duration(seconds: 10);
  static const Duration _commandTimeout = Duration(seconds: 12);
  static const Duration _reconnectInitialDelay = Duration(seconds: 3);
  static const Duration _reconnectMaxDelay = Duration(seconds: 30);

  final Mqtt5Transport _transport;
  final Mqtt5PacketCodec _packetCodec;
  final CommunicationProtoCodec _protoCodec;
  final ChatInputValidator _validator;
  final CommunicationErrorClassifier _errorClassifier;
  final JwtExpiryExtractor _jwtExpiryExtractor;
  final TokenStore _tokenStore;
  final SessionRenewer _renewer;

  final Random _random = Random.secure();
  final StreamController<ChatStreamSnapshot> _statusController =
      new StreamController<ChatStreamSnapshot>.broadcast();
  final StreamController<ChatRealtimeEvent> _eventController =
      new StreamController<ChatRealtimeEvent>.broadcast();

  final Map<String, Completer<Result<ChatSendMessageReply>>>
  _pendingSendCommands = <String, Completer<Result<ChatSendMessageReply>>>{};
  final Map<String, Completer<Result<ChatMarkReadReply>>> _pendingReadCommands =
      <String, Completer<Result<ChatMarkReadReply>>>{};

  ChatStreamSnapshot _currentStatus = const ChatStreamSnapshot(
    connectionStatus: ChatConnectionStatus.disconnected,
  );
  int _activeObserverCount = 0;
  int _connectionGeneration = 0;
  int _nextPacketId = 1;
  int _reconnectAttempt = 0;
  bool _isConnecting = false;
  bool _isSubscribed = false;
  bool _renewedForCurrentConnect = false;
  bool _awaitingPingResp = false;
  bool _disposed = false;
  int? _pendingSubscribePacketId;
  int _pendingSubscribeCount = 0;
  int _pingSentAtEpochMillis = 0;
  String? _connectedPrincipalId;
  String? _connectedAccessToken;
  Mqtt5ConnectionHandle? _activeHandle;
  Completer<Result<Unit>>? _readyCompleter;
  Timer? _keepAliveTimer;
  Timer? _tokenExpiryTimer;
  Timer? _reconnectTimer;

  @override
  ChatStreamSnapshot get currentStatus => _currentStatus;

  @override
  Stream<ChatStreamSnapshot> get statusStream => _statusController.stream;

  @override
  Stream<ChatRealtimeEvent> get events => _eventController.stream;

  @override
  Stream<ChatStreamSnapshot> acquireConnection() {
    late final StreamController<ChatStreamSnapshot> controller;
    StreamSubscription<ChatStreamSnapshot>? innerSub;

    controller = new StreamController<ChatStreamSnapshot>(
      onListen: () {
        if (_disposed) {
          unawaited(controller.close());

          return;
        }

        _activeObserverCount += 1;
        controller.add(_currentStatus);
        innerSub = _statusController.stream.listen(controller.add);
        if (!_isSubscribed && !_isConnecting) {
          unawaited(_ensureConnected(forceRenew: false));
        }
      },
      onCancel: () async {
        await innerSub?.cancel();
        innerSub = null;
        if (_activeObserverCount > 0) {
          _activeObserverCount -= 1;
        }
        _disconnectIfIdle();
      },
    );

    return controller.stream;
  }

  @override
  Future<Result<ChatSendMessageReply>> sendMessage({
    required String conversationId,
    required String body,
    required String clientMsgId,
  }) async {
    final String trimmedConversation = conversationId.trim();
    if (trimmedConversation.isEmpty ||
        !_validator.validateClientRequestId(clientMsgId)) {
      return const Err<ChatSendMessageReply>(
        ValidationFailure(ValidationReason.chatConversationInvalid),
      );
    }

    final Result<String> validatedBody = _validator.validateMessageBody(body);
    final String cleanBody;
    switch (validatedBody) {
      case Ok<String>(:final String value):
        cleanBody = value;
      case Err<String>(:final Failure failure):
        return new Err<ChatSendMessageReply>(failure);
    }

    final Uint8List payload = _protoCodec.encodeSendMessageCommand(
      clientMsgId: clientMsgId,
      conversationId: trimmedConversation,
      body: cleanBody,
    );
    if (payload.length > ChatInputValidator.maxOutboxPayloadBytes) {
      return const Err<ChatSendMessageReply>(
        ValidationFailure(ValidationReason.chatMessageTooLong),
      );
    }

    final Result<Unit> ready = await _awaitConnectionReady();
    if (ready case Err<Unit>(:final Failure failure)) {
      return new Err<ChatSendMessageReply>(failure);
    }

    final Mqtt5ConnectionHandle? handle = _activeHandle;
    final String? principal = _connectedPrincipalId;
    if (!_isSubscribed || handle == null || principal == null) {
      return const Err<ChatSendMessageReply>(NetworkFailure());
    }

    final Completer<Result<ChatSendMessageReply>> completer =
        new Completer<Result<ChatSendMessageReply>>();
    _pendingSendCommands[clientMsgId] = completer;

    final int packetId = _allocatePacketId();
    final Uint8List packetBytes = _packetCodec.encodePublish(
      topic: ChatMqttTopics.outbox(principal),
      payload: payload,
      packetId: packetId,
      qos: 1,
      correlationData: Uint8List.fromList(utf8.encode(clientMsgId)),
    );

    final bool sent = await handle.send(packetBytes);
    if (!sent) {
      _pendingSendCommands.remove(clientMsgId);
      _disconnectIfIdle();

      return const Err<ChatSendMessageReply>(NetworkFailure());
    }

    try {
      return await completer.future.timeout(
        _commandTimeout,
        onTimeout: () => const Err<ChatSendMessageReply>(TimeoutFailure()),
      );
    } finally {
      _pendingSendCommands.remove(clientMsgId);
      _disconnectIfIdle();
    }
  }

  @override
  Future<Result<ChatMarkReadReply>> markRead({
    required String conversationId,
    required String lastReadMessageId,
    required String clientReqId,
  }) async {
    final String trimmedConversation = conversationId.trim();
    final String trimmedMessageId = lastReadMessageId.trim();
    if (trimmedConversation.isEmpty ||
        trimmedMessageId.isEmpty ||
        !_validator.validateClientRequestId(clientReqId)) {
      return const Err<ChatMarkReadReply>(
        ValidationFailure(ValidationReason.chatConversationInvalid),
      );
    }

    final Uint8List payload = _protoCodec.encodeMarkReadCommand(
      clientReqId: clientReqId,
      conversationId: trimmedConversation,
      lastReadMessageId: trimmedMessageId,
    );
    if (payload.length > ChatInputValidator.maxReadPayloadBytes) {
      return const Err<ChatMarkReadReply>(
        ValidationFailure(ValidationReason.chatConversationInvalid),
      );
    }

    final Result<Unit> ready = await _awaitConnectionReady();
    if (ready case Err<Unit>(:final Failure failure)) {
      return new Err<ChatMarkReadReply>(failure);
    }

    final Mqtt5ConnectionHandle? handle = _activeHandle;
    final String? principal = _connectedPrincipalId;
    if (!_isSubscribed || handle == null || principal == null) {
      return const Err<ChatMarkReadReply>(NetworkFailure());
    }

    final Completer<Result<ChatMarkReadReply>> completer =
        new Completer<Result<ChatMarkReadReply>>();
    _pendingReadCommands[clientReqId] = completer;

    final int packetId = _allocatePacketId();
    final Uint8List packetBytes = _packetCodec.encodePublish(
      topic: ChatMqttTopics.read(principal),
      payload: payload,
      packetId: packetId,
      qos: 1,
      correlationData: Uint8List.fromList(utf8.encode(clientReqId)),
    );

    final bool sent = await handle.send(packetBytes);
    if (!sent) {
      _pendingReadCommands.remove(clientReqId);
      _disconnectIfIdle();

      return const Err<ChatMarkReadReply>(NetworkFailure());
    }

    try {
      return await completer.future.timeout(
        _commandTimeout,
        onTimeout: () => const Err<ChatMarkReadReply>(TimeoutFailure()),
      );
    } finally {
      _pendingReadCommands.remove(clientReqId);
      _disconnectIfIdle();
    }
  }

  @override
  Future<void> disconnect() async {
    _closeConnection(sendDisconnect: true, clearReconnect: true);
    _completeReady(const Err<Unit>(NetworkFailure()));
    _failAllPending(const NetworkFailure());
    _publishStatus(
      const ChatStreamSnapshot(
        connectionStatus: ChatConnectionStatus.disconnected,
      ),
    );
  }

  @override
  @disposeMethod
  Future<void> dispose() async {
    _disposed = true;
    await disconnect();
    if (!_statusController.isClosed) {
      await _statusController.close();
    }
    if (!_eventController.isClosed) {
      await _eventController.close();
    }
  }

  Future<Result<Unit>> _awaitConnectionReady() async {
    if (_isSubscribed &&
        _activeHandle != null &&
        _connectedPrincipalId != null) {
      return const Ok<Unit>(Unit.unit);
    }

    Completer<Result<Unit>>? completer = _readyCompleter;
    if (completer == null || completer.isCompleted) {
      completer = new Completer<Result<Unit>>();
      _readyCompleter = completer;
    }

    unawaited(_ensureConnected(forceRenew: false));

    return completer.future.timeout(
      _commandTimeout,
      onTimeout: () => const Err<Unit>(TimeoutFailure()),
    );
  }

  Future<void> _ensureConnected({required bool forceRenew}) async {
    if (_disposed) {
      return;
    }

    if (!forceRenew && (_isSubscribed || _isConnecting)) {
      return;
    }

    final ({String host, int port})? broker = _resolveBrokerEndpoint();
    if (broker == null) {
      const Failure failure = ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.chat,
      );
      _completeReady(const Err<Unit>(failure));
      _publishStatus(
        const ChatStreamSnapshot(
          connectionStatus: ChatConnectionStatus.disconnected,
          failure: failure,
        ),
      );

      return;
    }

    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _isConnecting = true;
    _publishStatus(
      new ChatStreamSnapshot(
        connectionStatus: _reconnectAttempt > 0
            ? ChatConnectionStatus.reconnecting
            : ChatConnectionStatus.connecting,
      ),
    );

    final Result<DriverSession> sessionResult = await _resolveFreshSession(
      forceRenew: forceRenew,
    );
    if (_disposed) {
      return;
    }

    switch (sessionResult) {
      case Err<DriverSession>(:final Failure failure):
        _isConnecting = false;
        _completeReady(new Err<Unit>(failure));
        if (failure is AuthFailure) {
          _publishStatus(
            new ChatStreamSnapshot(
              connectionStatus: ChatConnectionStatus.disconnected,
              failure: failure,
            ),
          );
        } else {
          _scheduleReconnect(failure);
        }
      case Ok<DriverSession>(value: final DriverSession session):
        final String? principalId = session.courierPrincipalId?.value;
        if (principalId == null || principalId.isEmpty) {
          _isConnecting = false;
          const Failure authFailure = AuthFailure();
          _completeReady(const Err<Unit>(authFailure));
          _publishStatus(
            const ChatStreamSnapshot(
              connectionStatus: ChatConnectionStatus.disconnected,
              failure: authFailure,
            ),
          );

          return;
        }

        _openTransport(
          host: broker.host,
          port: broker.port,
          session: session,
          principalId: principalId,
        );
    }
  }

  Future<Result<DriverSession>> _resolveFreshSession({
    required bool forceRenew,
  }) async {
    final DriverSession? stored = await _tokenStore.read();
    if (stored == null) {
      return const Err<DriverSession>(AuthFailure());
    }

    final int nowSeconds = clock.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final int? jwtExp = _jwtExpiryExtractor.extractExpiryEpochSeconds(
      stored.token,
    );
    final bool storeExpired = await _tokenStore.accessExpired();
    final bool needsRenewal =
        forceRenew ||
        storeExpired ||
        (jwtExp != null &&
            jwtExp <= nowSeconds + _proactiveRefreshMarginSeconds);
    if (!needsRenewal) {
      return new Ok<DriverSession>(stored);
    }

    return _renewer.renew();
  }

  void _openTransport({
    required String host,
    required int port,
    required DriverSession session,
    required String principalId,
  }) {
    if (_activeObserverCount == 0 && _readyCompleter == null) {
      _isConnecting = false;

      return;
    }

    _closeConnection(sendDisconnect: false, clearReconnect: false);
    final int generation = ++_connectionGeneration;
    _connectedPrincipalId = principalId;
    _connectedAccessToken = session.token;
    _isConnecting = true;
    _isSubscribed = false;
    _pendingSubscribePacketId = null;
    _awaitingPingResp = false;

    final String suffix = _generateClientSuffix();
    final String safeSuffix = _validator.sanitizeClientIdSegment(suffix);
    final String clientId =
        'kinetix-courier-${safeSuffix.isEmpty ? 'device' : safeSuffix}';

    final Mqtt5ConnectionConfig config = new Mqtt5ConnectionConfig(
      host: host,
      port: port,
      clientId: clientId,
      username: principalId,
      password: Uint8List.fromList(utf8.encode(session.token)),
      keepAliveSeconds: _keepAliveSeconds,
    );

    final Mqtt5TransportListener listener = new _GenerationTransportListener(
      onPacket: (Mqtt5Packet packet) =>
          unawaited(_handlePacket(generation, packet)),
      onTransportClosed: ({required bool isTimeout, required bool isError}) =>
          _handleTransportClosed(
            generation: generation,
            isTimeout: isTimeout,
            isError: isError,
          ),
    );

    _activeHandle = _transport.connect(config: config, listener: listener);
  }

  Future<void> _handlePacket(int generation, Mqtt5Packet packet) async {
    if (_disposed || generation != _connectionGeneration) {
      return;
    }

    switch (packet) {
      case final Mqtt5ConnAckPacket connAck:
        await _handleConnAck(generation, connAck);
      case final Mqtt5SubAckPacket subAck:
        _handleSubAck(generation, subAck);
      case final Mqtt5PublishPacket publish:
        await _handlePublish(generation, publish);
      case Mqtt5PubAckPacket():
        _awaitingPingResp = false;
      case Mqtt5PingRespPacket():
        _awaitingPingResp = false;
      case final Mqtt5DisconnectPacket disconnect:
        _handleDisconnect(generation, disconnect);
    }
  }

  Future<void> _handleConnAck(int generation, Mqtt5ConnAckPacket packet) async {
    if (generation != _connectionGeneration) {
      return;
    }

    if (packet.reasonCode == Mqtt5PacketCodec.reasonSuccess) {
      final String? principal = _connectedPrincipalId;
      final Mqtt5ConnectionHandle? handle = _activeHandle;
      if (principal == null || handle == null) {
        return;
      }

      final int packetId = _allocatePacketId();
      final List<String> filters = <String>[
        ChatMqttTopics.messages(principal),
        ChatMqttTopics.receipts(principal),
        ChatMqttTopics.replies(principal),
      ];
      _pendingSubscribePacketId = packetId;
      _pendingSubscribeCount = filters.length;

      final Uint8List subscribeBytes = _packetCodec.encodeSubscribe(
        packetId: packetId,
        topicFilters: filters,
        qos: 1,
      );
      final bool sent = await handle.send(subscribeBytes);
      if (!sent && generation == _connectionGeneration) {
        _handleTransportClosed(
          generation: generation,
          isTimeout: false,
          isError: true,
        );
      }

      return;
    }

    final bool isAuthRefused =
        packet.reasonCode == Mqtt5PacketCodec.reasonBadUsernameOrPassword ||
        packet.reasonCode == Mqtt5PacketCodec.reasonNotAuthorized;
    _closeConnection(sendDisconnect: false, clearReconnect: false);

    if (isAuthRefused && !_renewedForCurrentConnect) {
      _renewedForCurrentConnect = true;
      unawaited(_ensureConnected(forceRenew: true));
    } else if (isAuthRefused) {
      const Failure failure = AuthFailure();
      _completeReady(const Err<Unit>(failure));
      _failAllPending(failure);
      _publishStatus(
        const ChatStreamSnapshot(
          connectionStatus: ChatConnectionStatus.disconnected,
          failure: failure,
        ),
      );
    } else {
      const Failure failure = ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.chat,
      );
      _completeReady(const Err<Unit>(failure));
      _scheduleReconnect(failure);
    }
  }

  void _handleSubAck(int generation, Mqtt5SubAckPacket packet) {
    if (generation != _connectionGeneration ||
        _pendingSubscribePacketId != packet.packetId) {
      return;
    }

    _pendingSubscribePacketId = null;
    final bool allGranted =
        packet.reasonCodes.length == _pendingSubscribeCount &&
        packet.reasonCodes.every((int code) => code >= 0 && code <= 2);
    if (!allGranted) {
      AppLogger.error('chat MQTT SUBACK refused: ${packet.reasonCodes}');
      _closeConnection(sendDisconnect: true, clearReconnect: false);
      const Failure failure = ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.chat,
      );
      _completeReady(const Err<Unit>(failure));
      _scheduleReconnect(failure);

      return;
    }

    _isConnecting = false;
    _isSubscribed = true;
    _renewedForCurrentConnect = false;
    _reconnectAttempt = 0;
    _publishStatus(
      const ChatStreamSnapshot(connectionStatus: ChatConnectionStatus.live),
    );
    _completeReady(const Ok<Unit>(Unit.unit));
    _startKeepAlive(generation);
    _scheduleTokenExpiryRefresh(generation);
  }

  Future<void> _handlePublish(int generation, Mqtt5PublishPacket packet) async {
    if (generation != _connectionGeneration) {
      return;
    }

    _awaitingPingResp = false;
    final String? principal = _connectedPrincipalId;
    final Mqtt5ConnectionHandle? handle = _activeHandle;
    if (principal == null) {
      return;
    }

    if (packet.qos == 1 && packet.packetId != null && handle != null) {
      unawaited(handle.send(_packetCodec.encodePubAck(packet.packetId!)));
    }

    if (packet.topic == ChatMqttTopics.messages(principal)) {
      final ChatMessage? decoded = _protoCodec.decodeChatMessage(
        packet.payload,
      );
      if (decoded != null && !_eventController.isClosed) {
        _eventController.add(new ChatRealtimeMessageEvent(decoded));
      }

      return;
    }

    if (packet.topic == ChatMqttTopics.receipts(principal)) {
      final ChatRealtimeReceiptEvent? decoded = _protoCodec
          .decodeReadReceiptEvent(packet.payload);
      if (decoded != null && !_eventController.isClosed) {
        _eventController.add(decoded);
      }

      return;
    }

    if (packet.topic == ChatMqttTopics.replies(principal)) {
      final ChatRealtimeEvent? decoded = _protoCodec.decodeCommandReply(
        packet.payload,
      );
      if (decoded == null) {
        return;
      }

      final String fallbackCorrelation = packet.correlationData == null
          ? ''
          : utf8.decode(packet.correlationData!, allowMalformed: true);

      if (decoded is ChatRealtimeSendReplyEvent) {
        final String correlation = decoded.reply.correlationId.trim().isEmpty
            ? fallbackCorrelation
            : decoded.reply.correlationId;
        final ChatSendMessageReply normalized = decoded.reply.copyWith(
          correlationId: correlation,
        );
        final Result<ChatSendMessageReply> outcome =
            normalized.status == ChatCommandStatus.accepted
            ? new Ok<ChatSendMessageReply>(normalized)
            : new Err<ChatSendMessageReply>(
                _errorClassifier.classifyCommandError(normalized.errorCode),
              );
        final Completer<Result<ChatSendMessageReply>>? waiter =
            _pendingSendCommands.remove(correlation);
        if (waiter != null && !waiter.isCompleted) {
          waiter.complete(outcome);
        }
        if (!_eventController.isClosed) {
          _eventController.add(new ChatRealtimeSendReplyEvent(normalized));
        }
      } else if (decoded is ChatRealtimeMarkReadReplyEvent) {
        final String correlation = decoded.reply.correlationId.trim().isEmpty
            ? fallbackCorrelation
            : decoded.reply.correlationId;
        final ChatMarkReadReply normalized = decoded.reply.copyWith(
          correlationId: correlation,
        );
        final Result<ChatMarkReadReply> outcome =
            normalized.status == ChatCommandStatus.accepted
            ? new Ok<ChatMarkReadReply>(normalized)
            : new Err<ChatMarkReadReply>(
                _errorClassifier.classifyCommandError(normalized.errorCode),
              );
        final Completer<Result<ChatMarkReadReply>>? waiter =
            _pendingReadCommands.remove(correlation);
        if (waiter != null && !waiter.isCompleted) {
          waiter.complete(outcome);
        }
        if (!_eventController.isClosed) {
          _eventController.add(new ChatRealtimeMarkReadReplyEvent(normalized));
        }
      }
    }
  }

  void _handleDisconnect(int generation, Mqtt5DisconnectPacket packet) {
    if (generation != _connectionGeneration) {
      return;
    }

    final bool requiresTokenRenew =
        packet.reasonCode == Mqtt5PacketCodec.reasonNotAuthorized ||
        packet.reasonCode == Mqtt5PacketCodec.reasonAdministrativeAction;
    _closeConnection(sendDisconnect: false, clearReconnect: false);
    _failAllPending(const NetworkFailure());

    if (_activeObserverCount == 0) {
      _publishStatus(
        const ChatStreamSnapshot(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );

      return;
    }

    if (requiresTokenRenew && !_renewedForCurrentConnect) {
      _renewedForCurrentConnect = true;
      unawaited(_ensureConnected(forceRenew: true));
    } else {
      _scheduleReconnect(const NetworkFailure());
    }
  }

  void _handleTransportClosed({
    required int generation,
    required bool isTimeout,
    required bool isError,
  }) {
    if (generation != _connectionGeneration) {
      return;
    }

    _closeConnection(sendDisconnect: false, clearReconnect: false);
    final Failure failure = isTimeout
        ? const TimeoutFailure()
        : const NetworkFailure();
    _completeReady(new Err<Unit>(failure));
    _failAllPending(failure);

    if (_activeObserverCount == 0) {
      _publishStatus(
        const ChatStreamSnapshot(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );

      return;
    }

    _scheduleReconnect(isError || isTimeout ? failure : const NetworkFailure());
  }

  void _startKeepAlive(int generation) {
    _keepAliveTimer?.cancel();
    _keepAliveTimer = Timer.periodic(_pingInterval, (_) {
      if (_disposed || generation != _connectionGeneration || !_isSubscribed) {
        _keepAliveTimer?.cancel();

        return;
      }

      final int nowMs = clock.now().toUtc().millisecondsSinceEpoch;
      if (_awaitingPingResp &&
          nowMs - _pingSentAtEpochMillis >= _pongTimeout.inMilliseconds) {
        _closeConnection(sendDisconnect: false, clearReconnect: false);
        _failAllPending(const TimeoutFailure());
        _scheduleReconnect(const TimeoutFailure());

        return;
      }

      final Mqtt5ConnectionHandle? handle = _activeHandle;
      if (handle == null) {
        return;
      }

      _awaitingPingResp = true;
      _pingSentAtEpochMillis = nowMs;
      unawaited(
        handle.send(_packetCodec.encodePingReq()).then((bool sent) {
          if (!sent && generation == _connectionGeneration) {
            _handleTransportClosed(
              generation: generation,
              isTimeout: false,
              isError: true,
            );
          }
        }),
      );
    });
  }

  void _scheduleTokenExpiryRefresh(int generation) {
    _tokenExpiryTimer?.cancel();
    final String? token = _connectedAccessToken;
    if (token == null) {
      return;
    }

    final int? exp = _jwtExpiryExtractor.extractExpiryEpochSeconds(token);
    if (exp == null) {
      return;
    }

    final int nowSeconds = clock.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    final int delaySeconds = (exp - _proactiveRefreshMarginSeconds - nowSeconds)
        .clamp(1, 86400);

    _tokenExpiryTimer = new Timer(new Duration(seconds: delaySeconds), () {
      if (_disposed ||
          generation != _connectionGeneration ||
          _activeObserverCount == 0) {
        return;
      }

      _closeConnection(sendDisconnect: true, clearReconnect: false);
      unawaited(_ensureConnected(forceRenew: true));
    });
  }

  void _scheduleReconnect(Failure failure) {
    if (_activeObserverCount == 0) {
      _publishStatus(
        const ChatStreamSnapshot(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );

      return;
    }

    final int shift = _reconnectAttempt.clamp(0, 4);
    _reconnectAttempt += 1;
    final int baseMs = (_reconnectInitialDelay.inMilliseconds << shift).clamp(
      _reconnectInitialDelay.inMilliseconds,
      _reconnectMaxDelay.inMilliseconds,
    );
    final int jitteredMs = (baseMs * (0.8 + _random.nextDouble() * 0.4))
        .round()
        .clamp(
          _reconnectInitialDelay.inMilliseconds,
          _reconnectMaxDelay.inMilliseconds,
        );

    _publishStatus(
      new ChatStreamSnapshot(
        connectionStatus: ChatConnectionStatus.reconnecting,
        failure: failure,
      ),
    );
    _reconnectTimer?.cancel();
    _reconnectTimer = new Timer(new Duration(milliseconds: jitteredMs), () {
      if (!_disposed &&
          _activeObserverCount > 0 &&
          !_isSubscribed &&
          !_isConnecting) {
        unawaited(_ensureConnected(forceRenew: false));
      }
    });
  }

  void _disconnectIfIdle() {
    if (_activeObserverCount == 0 &&
        _pendingSendCommands.isEmpty &&
        _pendingReadCommands.isEmpty) {
      _closeConnection(sendDisconnect: true, clearReconnect: true);
      _publishStatus(
        const ChatStreamSnapshot(
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
    }
  }

  void _closeConnection({
    required bool sendDisconnect,
    required bool clearReconnect,
  }) {
    _connectionGeneration += 1;
    _keepAliveTimer?.cancel();
    _keepAliveTimer = null;
    _tokenExpiryTimer?.cancel();
    _tokenExpiryTimer = null;
    if (clearReconnect) {
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _reconnectAttempt = 0;
      _renewedForCurrentConnect = false;
    }

    _isConnecting = false;
    _isSubscribed = false;
    _pendingSubscribePacketId = null;
    _awaitingPingResp = false;
    _connectedPrincipalId = null;
    _connectedAccessToken = null;
    final Mqtt5ConnectionHandle? handle = _activeHandle;
    _activeHandle = null;
    if (handle != null) {
      unawaited(handle.close(sendDisconnect: sendDisconnect));
    }
  }

  void _completeReady(Result<Unit> result) {
    final Completer<Result<Unit>>? current = _readyCompleter;
    if (current != null && !current.isCompleted) {
      current.complete(result);
    }
    _readyCompleter = null;
  }

  void _failAllPending(Failure failure) {
    final List<Completer<Result<ChatSendMessageReply>>> sendWaiters =
        _pendingSendCommands.values.toList(growable: false);
    _pendingSendCommands.clear();
    for (final Completer<Result<ChatSendMessageReply>> waiter in sendWaiters) {
      if (!waiter.isCompleted) {
        waiter.complete(new Err<ChatSendMessageReply>(failure));
      }
    }

    final List<Completer<Result<ChatMarkReadReply>>> readWaiters =
        _pendingReadCommands.values.toList(growable: false);
    _pendingReadCommands.clear();
    for (final Completer<Result<ChatMarkReadReply>> waiter in readWaiters) {
      if (!waiter.isCompleted) {
        waiter.complete(new Err<ChatMarkReadReply>(failure));
      }
    }
  }

  void _publishStatus(ChatStreamSnapshot next) {
    if (_currentStatus == next) {
      return;
    }

    _currentStatus = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  int _allocatePacketId() {
    final int current = _nextPacketId;
    _nextPacketId = current >= 65535 ? 1 : current + 1;

    return current;
  }

  ({String host, int port})? _resolveBrokerEndpoint() {
    final Uri? uri = Uri.tryParse(AppConfig.mqttBase);
    if (uri == null || uri.scheme != 'mqtts') {
      return null;
    }

    final String host = uri.host.trim();
    if (host.isEmpty) {
      return null;
    }

    final int port = uri.hasPort ? uri.port : AppConfig.communicationMqttPort;
    if (port <= 0 || port > 65535) {
      return null;
    }

    return (host: host, port: port);
  }

  String _generateClientSuffix() {
    final StringBuffer buffer = new StringBuffer();
    for (int i = 0; i < 8; i++) {
      buffer.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }

    return buffer.toString();
  }
}

class _GenerationTransportListener implements Mqtt5TransportListener {
  const _GenerationTransportListener({
    required this.onPacket,
    required this.onTransportClosed,
  });

  final void Function(Mqtt5Packet packet) onPacket;
  final void Function({required bool isTimeout, required bool isError})
  onTransportClosed;

  @override
  void onPacketReceived(Mqtt5Packet packet) => onPacket(packet);

  @override
  void onClosed({required bool isTimeout, required bool isError}) =>
      onTransportClosed(isTimeout: isTimeout, isError: isError);
}
