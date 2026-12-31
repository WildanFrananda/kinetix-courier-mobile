import 'dart:io' show HttpStatus;

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/chat/chat_message_dto.dart';
import 'package:kinetix_courier/dto/chat/conversation_summary_dto.dart';
import 'package:kinetix_courier/dto/chat/list_conversations_response_dto.dart';
import 'package:kinetix_courier/dto/chat/list_messages_response_dto.dart';
import 'package:kinetix_courier/dto/chat/open_conversation_request_dto.dart';
import 'package:kinetix_courier/dto/chat/open_conversation_response_dto.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/chat/chat_conversation.dart';
import 'package:kinetix_courier/models/chat/chat_mark_read_reply.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_message_page.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/services/auth/answer_parser.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/chat/chat_mqtt_client.dart';
import 'package:kinetix_courier/services/chat/communication_api.dart';
import 'package:kinetix_courier/services/chat/communication_error_classifier.dart';

@LazySingleton(as: ChatRepository)
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(
    this._api,
    this._mqttClient,
    this._tokenStore,
    this._renewer,
    this._errorClassifier,
  );

  static const int _maxPageSize = 100;

  final CommunicationApi _api;
  final ChatMqttClient _mqttClient;
  final TokenStore _tokenStore;
  final SessionRenewer _renewer;
  final CommunicationErrorClassifier _errorClassifier;

  @override
  ChatStreamSnapshot get currentConnectionStatus => _mqttClient.currentStatus;

  @override
  Stream<ChatStreamSnapshot> get connectionStatus => _mqttClient.statusStream;

  @override
  Stream<ChatRealtimeEvent> get realtimeEvents => _mqttClient.events;

  @override
  Stream<ChatStreamSnapshot> acquireRealtimeConnection() =>
      _mqttClient.acquireConnection();

  @override
  Future<String?> currentPrincipalId() async {
    final DriverSession? session = await _tokenStore.read();

    return session?.courierPrincipalId?.value;
  }

  @override
  Future<Result<ChatConversation>> openConversation({
    required String counterpartPrincipalId,
    String? orderNumber,
  }) async {
    final String trimmedCounterpart = counterpartPrincipalId.trim();
    if (trimmedCounterpart.isEmpty) {
      return const Err<ChatConversation>(
        ValidationFailure(ValidationReason.chatConversationInvalid),
      );
    }

    final String? normalizedOrder = orderNumber?.trim();
    final OpenConversationRequestDto request = new OpenConversationRequestDto(
      counterpart: trimmedCounterpart,
      orderNumber: normalizedOrder != null && normalizedOrder.isNotEmpty
          ? normalizedOrder
          : null,
    );

    return _withAuthenticatedCall<ChatConversation>((String token) async {
      final Object? raw = await _api.openConversation('Bearer $token', request);
      final OpenConversationResponseDto? parsed = AnswerParser.parse(
        raw,
        OpenConversationResponseDto.fromJson,
        from: 'communication',
      );
      final ChatConversation? mapped = parsed == null
          ? null
          : _toConversation(parsed.conversation);
      if (mapped == null) {
        return const Err<ChatConversation>(
          UnreadableAnswerFailure(source: UnreadableAnswerSource.chat),
        );
      }

      return new Ok<ChatConversation>(mapped);
    });
  }

  @override
  Future<Result<List<ChatConversation>>> listConversations({
    int limit = 50,
  }) async {
    final int clampedLimit = limit.clamp(1, _maxPageSize);

    return _withAuthenticatedCall<List<ChatConversation>>((String token) async {
      final Object? raw = await _api.listConversations(
        'Bearer $token',
        clampedLimit,
      );
      final ListConversationsResponseDto? parsed = AnswerParser.parse(
        raw,
        ListConversationsResponseDto.fromJson,
        from: 'communication',
      );
      if (parsed == null) {
        return const Err<List<ChatConversation>>(
          UnreadableAnswerFailure(source: UnreadableAnswerSource.chat),
        );
      }

      final List<ChatConversation> mapped = <ChatConversation>[];
      for (final ConversationSummaryDto item in parsed.conversations) {
        final ChatConversation? conversation = _toConversation(item);
        if (conversation == null) {
          return const Err<List<ChatConversation>>(
            UnreadableAnswerFailure(source: UnreadableAnswerSource.chat),
          );
        }
        mapped.add(conversation);
      }

      return new Ok<List<ChatConversation>>(
        List<ChatConversation>.unmodifiable(mapped),
      );
    });
  }

  @override
  Future<Result<ChatMessagePage>> listMessages({
    required String conversationId,
    String? before,
    int limit = 50,
  }) async {
    final String trimmedConversation = conversationId.trim();
    if (trimmedConversation.isEmpty) {
      return const Err<ChatMessagePage>(
        ValidationFailure(ValidationReason.chatConversationInvalid),
      );
    }

    final int clampedLimit = limit.clamp(1, _maxPageSize);
    final String? normalizedBefore = before?.trim();

    return _withAuthenticatedCall<ChatMessagePage>((String token) async {
      final Object? raw = await _api.listMessages(
        'Bearer $token',
        trimmedConversation,
        normalizedBefore != null && normalizedBefore.isNotEmpty
            ? normalizedBefore
            : null,
        clampedLimit,
      );
      final ListMessagesResponseDto? parsed = AnswerParser.parse(
        raw,
        ListMessagesResponseDto.fromJson,
        from: 'communication',
      );
      if (parsed == null) {
        return const Err<ChatMessagePage>(
          UnreadableAnswerFailure(source: UnreadableAnswerSource.chat),
        );
      }

      final List<ChatMessage> mapped = <ChatMessage>[];
      for (final ChatMessageDto item in parsed.messages) {
        final ChatMessage? message = _toMessage(item);
        if (message == null) {
          return const Err<ChatMessagePage>(
            UnreadableAnswerFailure(source: UnreadableAnswerSource.chat),
          );
        }
        mapped.add(message);
      }

      final String? nextBefore = mapped.isEmpty
          ? null
          : parsed.nextBefore?.trim().isEmpty ?? true
          ? null
          : parsed.nextBefore!.trim();

      return new Ok<ChatMessagePage>(
        new ChatMessagePage(
          messages: List<ChatMessage>.unmodifiable(mapped),
          nextBefore: nextBefore,
        ),
      );
    });
  }

  @override
  Future<Result<ChatSendMessageReply>> sendMessage({
    required String conversationId,
    required String body,
    required String clientMsgId,
  }) {
    return _mqttClient.sendMessage(
      conversationId: conversationId,
      body: body,
      clientMsgId: clientMsgId,
    );
  }

  @override
  Future<Result<ChatMarkReadReply>> markRead({
    required String conversationId,
    required String lastReadMessageId,
    required String clientReqId,
  }) {
    return _mqttClient.markRead(
      conversationId: conversationId,
      lastReadMessageId: lastReadMessageId,
      clientReqId: clientReqId,
    );
  }

  @override
  Future<void> disconnectRealtime() => _mqttClient.disconnect();

  Future<Result<T>> _withAuthenticatedCall<T>(
    Future<Result<T>> Function(String accessToken) call,
  ) async {
    final DriverSession? session = await _activeSession();
    if (session == null) {
      return new Err<T>(const AuthFailure());
    }

    try {
      return await call(session.token);
    } on DioException catch (firstError) {
      if (firstError.response?.statusCode == HttpStatus.unauthorized) {
        final Result<DriverSession> renewed = await _renewer.renew();
        if (renewed case Ok<DriverSession>(value: final DriverSession next)) {
          try {
            return await call(next.token);
          } on DioException catch (retryError) {
            return new Err<T>(
              _errorClassifier.classifyDioException(retryError),
            );
          } on Object {
            return new Err<T>(const NetworkFailure());
          }
        }
        if (renewed case Err<DriverSession>(:final Failure failure)) {
          return new Err<T>(failure);
        }
      }

      return new Err<T>(_errorClassifier.classifyDioException(firstError));
    } on Object {
      return new Err<T>(const NetworkFailure());
    }
  }

  Future<DriverSession?> _activeSession() async {
    final DriverSession? stored = await _tokenStore.read();
    if (stored == null) {
      return null;
    }

    if (!await _tokenStore.accessExpired()) {
      return stored;
    }

    final Result<DriverSession> renewed = await _renewer.renew();

    return switch (renewed) {
      Ok<DriverSession>(:final DriverSession value) => value,
      Err<DriverSession>() => null,
    };
  }

  ChatConversation? _toConversation(ConversationSummaryDto dto) {
    if (dto.id.trim().isEmpty || dto.counterpart.trim().isEmpty) {
      return null;
    }

    final int startedAtMs = dto.startedAtMs ?? 0;
    final int unread = (dto.unreadCount ?? 0) < 0 ? 0 : (dto.unreadCount ?? 0);
    final String? orderNumber = dto.orderNumber?.trim();
    final String? lastRead = dto.lastReadMessageId?.trim();

    return new ChatConversation(
      id: dto.id.trim(),
      counterpart: dto.counterpart.trim(),
      orderNumber: orderNumber != null && orderNumber.isNotEmpty
          ? orderNumber
          : null,
      startedAtEpochMillis: startedAtMs,
      unreadCount: unread,
      lastReadMessageId: lastRead != null && lastRead.isNotEmpty
          ? lastRead
          : null,
      counterpartOnline: dto.counterpartOnline,
    );
  }

  ChatMessage? _toMessage(ChatMessageDto dto) {
    if (dto.id.trim().isEmpty ||
        dto.conversationId.trim().isEmpty ||
        dto.sender.trim().isEmpty) {
      return null;
    }

    return new ChatMessage(
      id: dto.id.trim(),
      conversationId: dto.conversationId.trim(),
      sender: dto.sender.trim(),
      body: dto.body,
      sentAtEpochMillis: dto.sentAtMs ?? 0,
      clientMsgId: dto.clientMsgId,
    );
  }
}
