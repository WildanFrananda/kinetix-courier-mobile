import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/chat/chat_input_validator.dart';
import 'package:kinetix_courier/state/chat/chat_thread_ui_state.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late _MockChatRepository chat;
  late AppRouterState router;
  late StreamController<ChatStreamSnapshot> connCtrl;
  late StreamController<ChatRealtimeEvent> eventCtrl;
  late ChatThreadViewModel sut;

  setUp(() {
    chat = new _MockChatRepository();
    router = new AppRouterState();
    connCtrl = StreamController<ChatStreamSnapshot>.broadcast();
    eventCtrl = StreamController<ChatRealtimeEvent>.broadcast();

    when(() => chat.currentConnectionStatus).thenReturn(
      const ChatStreamSnapshot(connectionStatus: ChatConnectionStatus.live),
    );
    when(
      () => chat.acquireRealtimeConnection(),
    ).thenAnswer((_) => connCtrl.stream);
    when(() => chat.realtimeEvents).thenAnswer((_) => eventCtrl.stream);
    when(() => chat.currentPrincipalId()).thenAnswer((_) async => 'courier-1');
    when(
      () => chat.listMessages(
        conversationId: any(named: 'conversationId'),
        before: any(named: 'before'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer(
      (_) async => const Ok<ChatMessagePage>(
        ChatMessagePage(
          messages: <ChatMessage>[
            ChatMessage(
              id: 'm-1',
              conversationId: 'conv-1',
              sender: 'buyer-1',
              body: 'Please call at gate',
              sentAtEpochMillis: 1000,
              clientMsgId: 'b-1',
            ),
          ],
          nextBefore: 'm-1',
        ),
      ),
    );
    when(
      () => chat.markRead(
        conversationId: any(named: 'conversationId'),
        lastReadMessageId: any(named: 'lastReadMessageId'),
        clientReqId: any(named: 'clientReqId'),
      ),
    ).thenAnswer(
      (_) async => const Ok<ChatMarkReadReply>(
        ChatMarkReadReply(
          correlationId: 'r-1',
          status: ChatCommandStatus.accepted,
          unreadCount: 0,
          advanced: true,
        ),
      ),
    );

    sut = new ChatThreadViewModel(router, chat, const ChatInputValidator());
  });

  tearDown(() async {
    sut.dispose();
    await connCtrl.close();
    await eventCtrl.close();
  });

  test(
    'loads initial messages and automatically marks counterpart message read',
    () async {
      sut.bind(
        conversationId: 'conv-1',
        counterpartPrincipalId: 'buyer-1',
        counterpartLabel: 'Siti Rahma',
        orderNumber: 'ORD-55',
      );
      await Future<void>.delayed(Duration.zero);

      expect(sut.state, isA<ChatThreadLoaded>());
      final ChatThreadLoaded loaded = sut.state as ChatThreadLoaded;
      expect(loaded.items, hasLength(1));
      expect(loaded.items.single.isFromCourier, isFalse);
      verify(
        () => chat.markRead(
          conversationId: 'conv-1',
          lastReadMessageId: 'm-1',
          clientReqId: any(named: 'clientReqId'),
        ),
      ).called(1);
    },
  );

  test(
    'sends optimistic message, reconciles server confirmation, and marks read on receipt',
    () async {
      when(
        () => chat.sendMessage(
          conversationId: any(named: 'conversationId'),
          body: any(named: 'body'),
          clientMsgId: any(named: 'clientMsgId'),
        ),
      ).thenAnswer((Invocation inv) async {
        final String clientMsgId = inv.namedArguments[#clientMsgId] as String;

        return new Ok<ChatSendMessageReply>(
          new ChatSendMessageReply(
            correlationId: clientMsgId,
            status: ChatCommandStatus.accepted,
            message: new ChatMessage(
              id: 'm-2',
              conversationId: 'conv-1',
              sender: 'courier-1',
              body: 'Arriving in 2 minutes',
              sentAtEpochMillis: 2000,
              clientMsgId: clientMsgId,
            ),
          ),
        );
      });

      sut.bind(
        conversationId: 'conv-1',
        counterpartPrincipalId: 'buyer-1',
        counterpartLabel: 'Siti Rahma',
      );
      await Future<void>.delayed(Duration.zero);

      sut.updateDraft('Arriving in 2 minutes');
      await sut.sendDraft();

      final ChatThreadLoaded afterSend = sut.state as ChatThreadLoaded;
      expect(afterSend.draftMessage, isEmpty);
      expect(afterSend.items, hasLength(2));
      expect(afterSend.items.last.messageId, 'm-2');
      expect(afterSend.items.last.outgoingStatus, ChatOutgoingStatus.sent);
      expect(afterSend.items.last.isReadByCounterpart, isFalse);

      eventCtrl.add(
        const ChatRealtimeReceiptEvent(
          readState: ChatReadState(
            conversationId: 'conv-1',
            reader: 'buyer-1',
            lastReadMessageId: 'm-2',
            updatedAtEpochMillis: 2500,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      final ChatThreadLoaded afterReceipt = sut.state as ChatThreadLoaded;
      expect(afterReceipt.items.last.isReadByCounterpart, isTrue);
    },
  );

  test(
    'marks failed outgoing message and retries with identical clientMsgId',
    () async {
      int attempts = 0;
      final List<String> seenClientIds = <String>[];
      when(
        () => chat.sendMessage(
          conversationId: any(named: 'conversationId'),
          body: any(named: 'body'),
          clientMsgId: any(named: 'clientMsgId'),
        ),
      ).thenAnswer((Invocation inv) async {
        attempts += 1;
        final String clientMsgId = inv.namedArguments[#clientMsgId] as String;
        seenClientIds.add(clientMsgId);
        if (attempts == 1) {
          return const Err<ChatSendMessageReply>(NetworkFailure());
        }

        return new Ok<ChatSendMessageReply>(
          new ChatSendMessageReply(
            correlationId: clientMsgId,
            status: ChatCommandStatus.accepted,
            message: new ChatMessage(
              id: 'm-9',
              conversationId: 'conv-1',
              sender: 'courier-1',
              body: 'At front door',
              sentAtEpochMillis: 3000,
              clientMsgId: clientMsgId,
            ),
          ),
        );
      });

      sut.bind(
        conversationId: 'conv-1',
        counterpartPrincipalId: 'buyer-1',
        counterpartLabel: 'Siti Rahma',
      );
      await Future<void>.delayed(Duration.zero);

      sut.updateDraft('At front door');
      await sut.sendDraft();

      final ChatThreadLoaded failedState = sut.state as ChatThreadLoaded;
      expect(failedState.items.last.outgoingStatus, ChatOutgoingStatus.failed);

      await sut.retryMessage(failedState.items.last.localKey);
      final ChatThreadLoaded retriedState = sut.state as ChatThreadLoaded;
      expect(retriedState.items.last.outgoingStatus, ChatOutgoingStatus.sent);
      expect(retriedState.items.last.messageId, 'm-9');
      expect(seenClientIds, hasLength(2));
      expect(seenClientIds.first, seenClientIds.last);
    },
  );
}
