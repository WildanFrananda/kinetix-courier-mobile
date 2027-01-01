import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/storage/app_preferences_store.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/app.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/auth/login_screen.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_inbox_screen.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_thread_screen.dart';
import 'package:kinetix_courier/ui/screens/credential/credential_screen.dart';
import 'package:kinetix_courier/ui/screens/order/order_screen.dart';
import 'package:kinetix_courier/ui/screens/auth/pending_approval_screen.dart';
import 'package:kinetix_courier/ui/screens/credential/present_screen.dart';
import 'package:kinetix_courier/ui/screens/auth/register_screen.dart';
import 'package:kinetix_courier/ui/screens/tracking/tracking_screen.dart';
import 'package:kinetix_courier/ui/screens/root/update_required_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/order/signature_pad_dialog.dart';
import 'package:kinetix_courier/viewmodels/credential/credential_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/pending_approval_view_model.dart';
import 'package:kinetix_courier/viewmodels/credential/present_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockLoginVm extends Mock implements LoginViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockRegisterVm extends Mock implements RegisterViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockPendingVm extends Mock implements PendingApprovalViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockUpdateVm extends Mock implements UpdateRequiredViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockTrackingVm extends Mock implements TrackingViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockOrderVm extends Mock implements OrderViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockChatInboxVm extends Mock implements ChatInboxViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockChatThreadVm extends Mock implements ChatThreadViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockCredentialVm extends Mock implements CredentialViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockPresentVm extends Mock implements PresentViewModel {
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  bool get hasListeners => false;
}

class _MockConnRepo extends Mock implements ConnectionRepository {}

class _MockSessionRepo extends Mock implements SessionRepository {}

class _MockPushRepo extends Mock implements PushNotificationRepository {}

class _FakePreferencesStore extends Mock implements AppPreferencesStore {
  @override
  Future<AppPreferences> read() async => const AppPreferences();

  @override
  Future<void> save(AppPreferences preferences) async {}
}

Order _richOrder(OrderStatus status) => new Order(
  id: const OrderId(42),
  orderNumber: 'ORD-2026-0042',
  awbNumber: 'KX-42',
  status: status,
  weightKg: 3,
  pickup: const LatLng(latitude: -6.1754, longitude: 106.8272),
  dropoff: const LatLng(latitude: -6.2297, longitude: 106.8295),
  pickupAddress: 'Jl. Merdeka Utara No. 10, Jakarta Pusat',
  dropoffAddress: 'Jl. Sudirman Kav. 52, Jakarta Selatan',
  merchantStoreName: 'Kinetix Official Store',
  merchantPrincipalId: 'merchant-principal-42',
  customerPrincipalId: 'buyer-principal-42',
  recipientName: 'Siti Rahma',
  shippingServiceTier: 'instant',
  shippingFeeMinor: 1500000,
  shippingFeeCurrency: 'IDR',
  assignedAt: DateTime.utc(2026, 12, 30, 8),
);

Future<void> _pumpAdaptive(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(412, 915),
  double textScale = 1.0,
  ThemeData? theme,
  Locale? locale,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme ?? KinetixTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child,
      ),
    ),
  );
  await tester.pump();
}

Future<void> _assertA11yGuidelines(WidgetTester tester) async {
  final SemanticsHandle handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
}

void main() {
  setUpAll(() {
    registerFallbackValue(_richOrder(OrderStatus.assigned));
  });

  group('landscape and 200% font-scale adaptive layout checks', () {
    testWidgets('LoginScreen has zero overflow in landscape and 200% scale', (
      WidgetTester tester,
    ) async {
      final _MockLoginVm vm = new _MockLoginVm();
      when(() => vm.email).thenReturn('');
      when(() => vm.password).thenReturn('');
      when(() => vm.delayed).thenReturn(false);
      when(() => vm.delayFailure).thenReturn(null);
      when(() => vm.state).thenReturn(
        const LoginCredentials(
          error: AuthFailure(reason: AuthFailureReason.invalidCredentials),
        ),
      );

      final Widget widget = ChangeNotifierProvider<LoginViewModel>.value(
        value: vm,
        child: const LoginScreen(),
      );

      await _pumpAdaptive(tester, widget, size: const Size(844, 390));
      expect(tester.takeException(), isNull);
      await _assertA11yGuidelines(tester);

      await _pumpAdaptive(tester, widget, textScale: 2.0);
      expect(tester.takeException(), isNull);

      await _pumpAdaptive(tester, widget, locale: const Locale('id'));
      expect(find.text('Masuk Kurir'), findsOneWidget);
      expect(find.text('Email atau kata sandi tidak benar.'), findsOneWidget);
    });

    testWidgets('RegisterScreen meets a11y guidelines and fits landscape', (
      WidgetTester tester,
    ) async {
      final _MockRegisterVm vm = new _MockRegisterVm();
      when(() => vm.delayed).thenReturn(false);
      when(() => vm.delayFailure).thenReturn(null);
      when(() => vm.state).thenReturn(
        const RegisterEditing(
          error: ValidationFailure(ValidationReason.allFieldsRequired),
        ),
      );

      final Widget widget = ChangeNotifierProvider<RegisterViewModel>.value(
        value: vm,
        child: const RegisterScreen(),
      );

      await _pumpAdaptive(tester, widget, size: const Size(844, 390));
      expect(tester.takeException(), isNull);
      await _assertA11yGuidelines(tester);
    });

    testWidgets(
      'OrderScreen displays delivery context, meets a11y, and fits landscape',
      (WidgetTester tester) async {
        final Order order = _richOrder(OrderStatus.pickedUp);
        final _MockOrderVm vm = new _MockOrderVm();
        when(() => vm.bind(any())).thenReturn(null);
        when(() => vm.state).thenReturn(new OrderShowing(order));

        final Widget widget = ChangeNotifierProvider<OrderViewModel>.value(
          value: vm,
          child: OrderScreen(order: order),
        );

        await _pumpAdaptive(tester, widget, size: const Size(844, 390));
        expect(tester.takeException(), isNull);
        expect(find.text('ORD-2026-0042'), findsOneWidget);
        expect(find.text('Picked up'), findsOneWidget);
        expect(find.text('KX-42'), findsOneWidget);
        expect(find.text('Instant'), findsOneWidget);
        expect(find.text('Rp 15,000'), findsOneWidget);
        expect(find.text('Pickup · Kinetix Official Store'), findsOneWidget);
        expect(find.text('Dropoff · Siti Rahma'), findsOneWidget);
        await _assertA11yGuidelines(tester);

        await _pumpAdaptive(tester, widget, textScale: 2.0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('TrackingScreen meets a11y guidelines and fits landscape', (
      WidgetTester tester,
    ) async {
      final _MockTrackingVm vm = new _MockTrackingVm();
      when(vm.logout).thenAnswer((_) async {});
      when(vm.toggleDuty).thenAnswer((_) async {});
      when(vm.refreshDispatches).thenAnswer((_) async {});
      when(vm.openSettings).thenAnswer((_) async {});
      when(
        () => vm.loadAccountProfile(force: any(named: 'force')),
      ).thenAnswer((_) async {});
      when(() => vm.setDispatchFilter(any())).thenAnswer((_) async {});
      when(vm.loadMoreDispatches).thenAnswer((_) async {});
      when(() => vm.state).thenReturn(
        TrackingOnline(
          connection: ConnectionStatus.connected,
          onDuty: true,
          availability: DriverAvailability.busy,
          offlineQueuedCount: 2,
          activeOrders: <Order>[_richOrder(OrderStatus.assigned)],
          recentDispatches: <Order>[_richOrder(OrderStatus.delivered)],
          accountUser: const CurrentUser(
            principalId: CourierPrincipalId(
              '11111111-1111-4111-8111-111111111111',
            ),
            userId: 42,
            email: 'courier@kinetix.id',
            role: 'driver',
            isTwoFactorEnabled: true,
          ),
          driverProfile: const DriverProfile(
            courierPrincipalId: CourierPrincipalId(
              '11111111-1111-4111-8111-111111111111',
            ),
            vehiclePlate: 'B 1234 KIN',
            capacityKg: 150,
            status: 'busy',
            active: true,
          ),
        ),
      );

      final _MockChatInboxVm chatVm = new _MockChatInboxVm();
      when(() => chatVm.unreadCount).thenReturn(3);
      when(chatVm.refresh).thenAnswer((_) async {});
      when(chatVm.ensureLoaded).thenAnswer((_) async {});
      when(() => chatVm.state).thenReturn(
        const ChatInboxLoaded(
          conversations: <ChatConversation>[],
          connectionStatus: ChatConnectionStatus.live,
        ),
      );

      final Widget widget = MultiProvider(
        providers: <ChangeNotifierProvider<ChangeNotifier>>[
          ChangeNotifierProvider<TrackingViewModel>.value(value: vm),
          ChangeNotifierProvider<ChatInboxViewModel>.value(value: chatVm),
        ],
        child: const TrackingScreen(),
      );

      await _pumpAdaptive(tester, widget, size: const Size(844, 390));
      expect(tester.takeException(), isNull);
      expect(find.text('Connected'), findsOneWidget);
      expect(find.text('Availability: Busy'), findsOneWidget);
      expect(find.text('Active deliveries'), findsOneWidget);
      expect(find.text('Recent deliveries'), findsOneWidget);
      await _assertA11yGuidelines(tester);

      await _pumpAdaptive(
        tester,
        widget,
        size: const Size(844, 390),
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);

      await _pumpAdaptive(
        tester,
        widget,
        theme: KinetixTheme.dark(),
        textScale: 2.0,
      );
      expect(tester.takeException(), isNull);
      await _assertA11yGuidelines(tester);

      await _pumpAdaptive(
        tester,
        widget,
        theme: KinetixTheme.highContrastDark(),
      );
      expect(tester.takeException(), isNull);
      await _assertA11yGuidelines(tester);

      await _pumpAdaptive(
        tester,
        widget,
        theme: KinetixTheme.highContrastLight(),
      );
      expect(tester.takeException(), isNull);
      await _assertA11yGuidelines(tester);
    });

    testWidgets(
      'ChatInboxScreen meets WCAG guidelines across all themes, 2.0x, ID, and landscape',
      (WidgetTester tester) async {
        final _MockChatInboxVm vm = new _MockChatInboxVm();
        when(() => vm.unreadCount).thenReturn(2);
        when(vm.refresh).thenAnswer((_) async {});
        when(() => vm.state).thenReturn(
          const ChatInboxLoaded(
            conversations: <ChatConversation>[
              ChatConversation(
                id: 'conv-1',
                counterpart: 'merchant-123456789',
                orderNumber: 'ORD-2026-0042',
                startedAtEpochMillis: 1735600000000,
                unreadCount: 2,
                counterpartOnline: true,
                lastMessagePreview: 'Package sealed at loading dock 2',
                lastMessageAtEpochMillis: 1735600100000,
              ),
            ],
            connectionStatus: ChatConnectionStatus.reconnecting,
          ),
        );

        final Widget widget = ChangeNotifierProvider<ChatInboxViewModel>.value(
          value: vm,
          child: const ChatInboxScreen(),
        );

        for (final ThemeData theme in <ThemeData>[
          KinetixTheme.light(),
          KinetixTheme.dark(),
          KinetixTheme.highContrastLight(),
          KinetixTheme.highContrastDark(),
        ]) {
          await _pumpAdaptive(tester, widget, theme: theme);
          expect(tester.takeException(), isNull);
          await _assertA11yGuidelines(tester);
        }

        await _pumpAdaptive(
          tester,
          widget,
          theme: KinetixTheme.dark(),
          size: const Size(360, 780),
          textScale: 2.0,
          locale: const Locale('id'),
        );
        expect(tester.takeException(), isNull);

        await _pumpAdaptive(
          tester,
          widget,
          size: const Size(844, 390),
          textScale: 2.0,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ChatThreadScreen meets WCAG guidelines across all themes, 2.0x, ID, empty, and landscape',
      (WidgetTester tester) async {
        final _MockChatThreadVm vm = new _MockChatThreadVm();
        when(vm.refresh).thenAnswer((_) async {});
        when(vm.loadOlderMessages).thenAnswer((_) async {});
        when(vm.sendDraft).thenAnswer((_) async {});
        when(() => vm.retryMessage(any())).thenAnswer((_) async {});
        when(() => vm.state).thenReturn(
          const ChatThreadLoaded(
            conversationId: 'conv-1',
            counterpartPrincipalId: 'buyer-1',
            counterpartLabel: 'Siti Rahma',
            orderNumber: 'ORD-2026-0042',
            counterpartOnline: true,
            connectionStatus: ChatConnectionStatus.reconnecting,
            nextBefore: 'm-1',
            draftMessage: 'On my way',
            items: <ChatTimelineItem>[
              ChatTimelineItem(
                localKey: 'msg:m-1',
                messageId: 'm-1',
                body: 'Leave it at security desk please.',
                sentAtEpochMillis: 1735600000000,
                isFromCourier: false,
              ),
              ChatTimelineItem(
                localKey: 'msg:m-2',
                messageId: 'm-2',
                body: 'Arriving in 2 minutes.',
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

        final Widget widget = ChangeNotifierProvider<ChatThreadViewModel>.value(
          value: vm,
          child: const ChatThreadScreen(),
        );

        for (final ThemeData theme in <ThemeData>[
          KinetixTheme.light(),
          KinetixTheme.dark(),
          KinetixTheme.highContrastLight(),
          KinetixTheme.highContrastDark(),
        ]) {
          await _pumpAdaptive(tester, widget, theme: theme);
          expect(tester.takeException(), isNull);
          await _assertA11yGuidelines(tester);
        }

        await _pumpAdaptive(
          tester,
          widget,
          theme: KinetixTheme.dark(),
          size: const Size(360, 780),
          textScale: 2.0,
          locale: const Locale('id'),
        );
        expect(tester.takeException(), isNull);

        final _MockChatThreadVm emptyVm = new _MockChatThreadVm();
        when(emptyVm.refresh).thenAnswer((_) async {});
        when(() => emptyVm.state).thenReturn(
          const ChatThreadLoaded(
            conversationId: 'conv-1',
            counterpartPrincipalId: 'buyer-1',
            counterpartLabel: 'Siti Rahma',
            orderNumber: 'ORD-2026-0042',
            counterpartOnline: false,
            connectionStatus: ChatConnectionStatus.live,
            items: <ChatTimelineItem>[],
          ),
        );
        await _pumpAdaptive(
          tester,
          ChangeNotifierProvider<ChatThreadViewModel>.value(
            value: emptyVm,
            child: const ChatThreadScreen(),
          ),
          size: const Size(844, 390),
          textScale: 2.0,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'PendingApprovalScreen, UpdateRequiredScreen, CredentialScreen, and PresentScreen meet a11y guidelines',
      (WidgetTester tester) async {
        final _MockPendingVm pendingVm = new _MockPendingVm();
        when(() => pendingVm.state).thenReturn(
          const ApprovalCheckFailed(
            ServiceUnavailableFailure(reason: ServiceUnavailableReason.fleet),
          ),
        );
        await _pumpAdaptive(
          tester,
          ChangeNotifierProvider<PendingApprovalViewModel>.value(
            value: pendingVm,
            child: const PendingApprovalScreen(),
          ),
          size: const Size(844, 390),
        );
        expect(tester.takeException(), isNull);
        await _assertA11yGuidelines(tester);

        final _MockUpdateVm updateVm = new _MockUpdateVm();
        when(() => updateVm.minimumVersion).thenReturn('2.0.0');
        when(() => updateVm.canOpenStore).thenReturn(true);
        await _pumpAdaptive(
          tester,
          ChangeNotifierProvider<UpdateRequiredViewModel>.value(
            value: updateVm,
            child: const UpdateRequiredScreen(),
          ),
          size: const Size(844, 390),
        );
        expect(tester.takeException(), isNull);
        await _assertA11yGuidelines(tester);

        final _MockCredentialVm credVm = new _MockCredentialVm();
        when(credVm.load).thenAnswer((_) async {});
        when(() => credVm.state).thenReturn(
          const CredentialShowing(
            CourierCredential(
              id: 'cred-1',
              standing: CredentialStanding.issued,
              issueDay: 20760,
              deliveries: 120,
              ratingHundredths: 475,
              daysActive: 90,
              placement: CredentialPlacement(
                generation: 1,
                contractAddress: 'aa',
                leafIndex: '7',
              ),
            ),
          ),
        );
        await _pumpAdaptive(
          tester,
          ChangeNotifierProvider<CredentialViewModel>.value(
            value: credVm,
            child: const CredentialScreen(),
          ),
          textScale: 2.0,
        );
        expect(tester.takeException(), isNull);
        await _assertA11yGuidelines(tester);

        final _MockPresentVm presentVm = new _MockPresentVm();
        when(
          () => presentVm.setReduceMotion(enabled: any(named: 'enabled')),
        ).thenReturn(null);
        when(() => presentVm.state).thenReturn(
          PresentAnswering(
            new PresentationOffer(
              contractAddress: 'aa' * 32,
              predicateId: 'bb' * 32,
              challenge: 'cc' * 32,
              answerUrl: Uri.parse('https://verify.example/answer'),
              label: 'Experienced courier',
              deliveries: 100,
              ratingHundredths: 450,
              daysActive: 90,
              issuedSince: '2026-09-29',
            ),
            new PresentedAnswer(
              frames: const <String>['KSP1:t:1/2:a', 'KSP1:t:2/2:b'],
              link: Uri.parse('https://verify.example/answer#ab'),
            ),
            0,
            paused: true,
          ),
        );
        await _pumpAdaptive(
          tester,
          ChangeNotifierProvider<PresentViewModel>.value(
            value: presentVm,
            child: const PresentScreen(),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Resume'), findsOneWidget);
        expect(find.text('Frame 1 of 2'), findsOneWidget);
        await _assertA11yGuidelines(tester);
      },
    );
  });

  testWidgets(
    'SignaturePadDialog typed recipient fallback exports genuine PNG bytes',
    (WidgetTester tester) async {
      Uint8List? result;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: KinetixTheme.light(),
          home: Builder(
            builder: (BuildContext context) {
              return Scaffold(
                body: FilledButton(
                  onPressed: () async {
                    result = await SignaturePadDialog.show(context);
                  },
                  child: const Text('Open'),
                ),
              );
            },
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Type name'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('typed-signature-input')),
        'Siti Rahma',
      );
      await tester.tap(
        find.byKey(const ValueKey<String>('signature-save-button')),
      );
      await tester.runAsync<void>(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.length, greaterThan(8));
      expect(result!.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
    },
  );

  testWidgets(
    'Android system back pops RegisterRoute back to LoginRoute instead of exiting',
    (WidgetTester tester) async {
      await AppInjection.configureDependencies();
      AppInjection.getIt.allowReassignment = true;
      addTearDown(AppInjection.getIt.reset);

      final _MockConnRepo conn = new _MockConnRepo();
      final _MockSessionRepo session = new _MockSessionRepo();
      final _MockPushRepo push = new _MockPushRepo();
      final _FakePreferencesStore prefsStore = new _FakePreferencesStore();
      when(session.currentSession).thenAnswer((_) async => null);
      when(push.start).thenAnswer((_) async {});
      when(push.onAppResumed).thenAnswer((_) async {});
      AppInjection.getIt
        ..registerLazySingleton<ConnectionRepository>(() => conn)
        ..registerLazySingleton<SessionRepository>(() => session)
        ..registerLazySingleton<PushNotificationRepository>(() => push)
        ..registerLazySingleton<AppPreferencesStore>(() => prefsStore);

      final AppRouterState router = AppInjection.getIt<AppRouterState>()
        ..replaceAll(const LoginRoute())
        ..push(const RegisterRoute());

      await tester.pumpWidget(const KinetixCourierApp());
      await tester.pumpAndSettle();
      expect(find.text('Register Driver'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(router.stack.length, 1);
      expect(router.stack.single, isA<LoginRoute>());
      expect(find.text('Driver Login'), findsOneWidget);
    },
  );
}
