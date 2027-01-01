import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/chat/chat_inbox_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_inbox_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockChatInboxVm extends Mock implements ChatInboxViewModel {}

Widget _harness(ChatInboxViewModel vm) {
  return MaterialApp(
    theme: KinetixTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ChangeNotifierProvider<ChatInboxViewModel>.value(
      value: vm,
      child: const ChatInboxScreen(),
    ),
  );
}

void main() {
  late _MockChatInboxVm vm;

  setUpAll(() {
    registerFallbackValue(
      const ChatConversation(
        id: '',
        counterpart: '',
        startedAtEpochMillis: 0,
        unreadCount: 0,
        counterpartOnline: false,
      ),
    );
  });

  setUp(() {
    vm = new _MockChatInboxVm();
    when(() => vm.unreadCount).thenReturn(0);
    when(() => vm.refresh()).thenAnswer((_) async {});
  });

  testWidgets('renders conversations, unread badge, and opens thread on tap', (
    WidgetTester tester,
  ) async {
    const ChatConversation conv = ChatConversation(
      id: 'conv-1',
      counterpart: 'merchant-123456789',
      orderNumber: 'ORD-2026-0042',
      startedAtEpochMillis: 1735600000000,
      unreadCount: 3,
      counterpartOnline: true,
      lastMessagePreview: 'Ready at loading dock 1',
      lastMessageAtEpochMillis: 1735600100000,
    );
    when(() => vm.state).thenReturn(
      const ChatInboxLoaded(
        conversations: <ChatConversation>[conv],
        connectionStatus: ChatConnectionStatus.live,
      ),
    );

    final SemanticsHandle handle = tester.ensureSemantics();
    await tester.pumpWidget(_harness(vm));
    await tester.pump();

    expect(find.text('Ready at loading dock 1'), findsOneWidget);
    expect(find.text('Order ORD-2026-0042'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Online'), findsOneWidget);

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.text('Ready at loading dock 1'));
    verify(
      () => vm.openConversation(
        conv,
        counterpartLabel: any(named: 'counterpartLabel'),
      ),
    ).called(1);
    handle.dispose();
  });

  testWidgets('renders empty state and error retry state', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      const ChatInboxLoaded(
        conversations: <ChatConversation>[],
        connectionStatus: ChatConnectionStatus.live,
      ),
    );
    await tester.pumpWidget(_harness(vm));
    expect(find.text('No conversations yet'), findsOneWidget);

    final _MockChatInboxVm errorVm = new _MockChatInboxVm();
    when(() => errorVm.unreadCount).thenReturn(0);
    when(errorVm.refresh).thenAnswer((_) async {});
    when(() => errorVm.state).thenReturn(
      const ChatInboxError(
        failure: NetworkFailure(),
        connectionStatus: ChatConnectionStatus.disconnected,
      ),
    );
    await tester.pumpWidget(_harness(errorVm));
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    verify(errorVm.refresh).called(1);
  });
}
