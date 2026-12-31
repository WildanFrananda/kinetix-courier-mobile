import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/chat/chat_inbox_ui_state.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockChatRepository extends Mock implements ChatRepository {}

void main() {
  late _MockChatRepository chat;
  late AppRouterState router;
  late StreamController<ChatStreamSnapshot> connCtrl;
  late StreamController<ChatRealtimeEvent> eventCtrl;
  late ChatInboxViewModel sut;

  const ChatConversation convA = ChatConversation(
    id: 'conv-a',
    counterpart: 'merchant-1',
    orderNumber: 'ORD-10',
    startedAtEpochMillis: 1000,
    unreadCount: 1,
    counterpartOnline: true,
  );
  const ChatConversation convB = ChatConversation(
    id: 'conv-b',
    counterpart: 'buyer-2',
    orderNumber: 'ORD-11',
    startedAtEpochMillis: 2000,
    unreadCount: 0,
    counterpartOnline: false,
  );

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
    when(() => chat.listConversations(limit: any(named: 'limit'))).thenAnswer(
      (_) async =>
          const Ok<List<ChatConversation>>(<ChatConversation>[convA, convB]),
    );
  });

  tearDown(() async {
    sut.dispose();
    await connCtrl.close();
    await eventCtrl.close();
  });

  test(
    'loads conversations sorted by newest activity and tracks unread count',
    () async {
      sut = new ChatInboxViewModel(router, chat);
      await Future<void>.delayed(Duration.zero);

      expect(sut.state, isA<ChatInboxLoaded>());
      final ChatInboxLoaded loaded = sut.state as ChatInboxLoaded;
      expect(loaded.conversations.map((ChatConversation c) => c.id), <String>[
        'conv-b',
        'conv-a',
      ]);
      expect(sut.unreadCount, 1);
    },
  );

  test(
    'updates unread count and preview on live incoming message and receipt',
    () async {
      sut = new ChatInboxViewModel(router, chat);
      await Future<void>.delayed(Duration.zero);

      eventCtrl.add(
        const ChatRealtimeMessageEvent(
          ChatMessage(
            id: 'msg-5',
            conversationId: 'conv-a',
            sender: 'merchant-1',
            body: 'Package is ready',
            sentAtEpochMillis: 5000,
            clientMsgId: 'm-5',
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(sut.unreadCount, 2);
      final ChatInboxLoaded afterMsg = sut.state as ChatInboxLoaded;
      expect(afterMsg.conversations.first.id, 'conv-a');
      expect(
        afterMsg.conversations.first.lastMessagePreview,
        'Package is ready',
      );

      eventCtrl.add(
        const ChatRealtimeReceiptEvent(
          readState: ChatReadState(
            conversationId: 'conv-a',
            reader: 'courier-1',
            lastReadMessageId: 'msg-5',
            updatedAtEpochMillis: 5100,
          ),
          readerUnreadCount: 0,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(sut.unreadCount, 0);
    },
  );

  test('openConversation pushes ChatThreadRoute', () async {
    sut = new ChatInboxViewModel(router, chat);
    await Future<void>.delayed(Duration.zero);

    sut.openConversation(convA, counterpartLabel: 'Kinetix Store');
    expect(router.stack.last, isA<ChatThreadRoute>());
    final ChatThreadRoute route = router.stack.last as ChatThreadRoute;
    expect(route.conversationId, 'conv-a');
    expect(route.counterpartLabel, 'Kinetix Store');
  });
}
