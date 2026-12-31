import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/chat/chat_thread_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_thread_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockChatThreadVm extends Mock implements ChatThreadViewModel {}

Widget _harness(ChatThreadViewModel vm) {
  return MaterialApp(
    theme: KinetixTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: ChangeNotifierProvider<ChatThreadViewModel>.value(
      value: vm,
      child: const ChatThreadScreen(),
    ),
  );
}

void main() {
  late _MockChatThreadVm vm;

  setUp(() {
    vm = new _MockChatThreadVm();
    when(() => vm.refresh()).thenAnswer((_) async {});
    when(() => vm.loadOlderMessages()).thenAnswer((_) async {});
    when(() => vm.sendDraft()).thenAnswer((_) async {});
    when(() => vm.retryMessage(any())).thenAnswer((_) async {});
  });

  testWidgets(
    'renders messages, retry action, load earlier, and meets WCAG targets',
    (WidgetTester tester) async {
      when(() => vm.state).thenReturn(
        const ChatThreadLoaded(
          conversationId: 'conv-1',
          counterpartPrincipalId: 'buyer-1',
          counterpartLabel: 'Siti Rahma',
          orderNumber: 'ORD-2026-0099',
          counterpartOnline: true,
          connectionStatus: ChatConnectionStatus.live,
          nextBefore: 'm-1',
          draftMessage: 'On my way',
          items: <ChatTimelineItem>[
            ChatTimelineItem(
              localKey: 'msg:m-1',
              messageId: 'm-1',
              body: 'Leave it with security please.',
              sentAtEpochMillis: 1735600000000,
              isFromCourier: false,
            ),
            ChatTimelineItem(
              localKey: 'msg:m-2',
              messageId: 'm-2',
              body: 'Understood, arriving now.',
              sentAtEpochMillis: 1735600060000,
              isFromCourier: true,
              outgoingStatus: ChatOutgoingStatus.sent,
              isReadByCounterpart: true,
            ),
            ChatTimelineItem(
              localKey: 'local:c-3',
              clientMsgId: 'c-3',
              body: 'Photo uploaded.',
              sentAtEpochMillis: 1735600120000,
              isFromCourier: true,
              outgoingStatus: ChatOutgoingStatus.failed,
              failure: NetworkFailure(),
            ),
          ],
        ),
      );

      final SemanticsHandle handle = tester.ensureSemantics();
      await tester.pumpWidget(_harness(vm));
      await tester.pump();

      expect(find.text('Siti Rahma'), findsOneWidget);
      expect(find.text('Leave it with security please.'), findsOneWidget);
      expect(find.text('Read'), findsOneWidget);
      expect(find.text('Not sent · Tap to retry'), findsOneWidget);
      expect(find.text('Load earlier messages'), findsOneWidget);

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.tap(find.text('Load earlier messages'));
      verify(() => vm.loadOlderMessages()).called(1);

      await tester.tap(find.text('Photo uploaded.'));
      verify(() => vm.retryMessage('local:c-3')).called(1);

      await tester.tap(find.byTooltip('Send message'));
      verify(() => vm.sendDraft()).called(1);
      handle.dispose();
    },
  );
}
