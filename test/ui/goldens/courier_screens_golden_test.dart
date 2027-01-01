@Tags(<String>['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/screens/auth/login_screen.dart';
import 'package:kinetix_courier/ui/screens/auth/pending_approval_screen.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_inbox_screen.dart';
import 'package:kinetix_courier/ui/screens/chat/chat_thread_screen.dart';
import 'package:kinetix_courier/ui/screens/credential/credential_screen.dart';
import 'package:kinetix_courier/ui/screens/credential/present_screen.dart';
import 'package:kinetix_courier/ui/screens/order/order_screen.dart';
import 'package:kinetix_courier/ui/screens/tracking/tracking_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/pending_approval_view_model.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_inbox_view_model.dart';
import 'package:kinetix_courier/viewmodels/chat/chat_thread_view_model.dart';
import 'package:kinetix_courier/viewmodels/credential/credential_view_model.dart';
import 'package:kinetix_courier/viewmodels/credential/present_view_model.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'golden_test_helper.dart';

const String _validPngDataUri =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

class _MockPreferencesVm extends Mock implements AppPreferencesViewModel {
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

class _MockLoginVm extends Mock implements LoginViewModel {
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

Order _sampleOrder({
  required int id,
  required String number,
  required OrderStatus status,
  String? awb,
  String? store,
  String? recipient,
  String? pickupAddress,
  String? dropoffAddress,
  String tier = 'instant',
  int feeMinor = 1500000,
  int weightKg = 3,
  DateTime? deliveredAt,
  String? podPhotoUrl,
  String? podSignature,
}) => new Order(
  id: new OrderId(id),
  orderNumber: number,
  awbNumber: awb,
  status: status,
  weightKg: weightKg,
  pickup: const LatLng(latitude: -6.1754, longitude: 106.8272),
  dropoff: const LatLng(latitude: -6.2297, longitude: 106.8295),
  pickupAddress: pickupAddress ?? 'Jl. Merdeka Utara No. 10, Jakarta Pusat',
  dropoffAddress: dropoffAddress ?? 'Jl. Sudirman Kav. 52, Jakarta Selatan',
  merchantStoreName: store ?? 'Kinetix Official Store',
  recipientName: recipient ?? 'Siti Rahma',
  shippingServiceTier: tier,
  shippingFeeMinor: feeMinor,
  shippingFeeCurrency: 'IDR',
  assignedAt: DateTime.utc(2026, 12, 30, 8),
  deliveredAt: deliveredAt,
  podPhotoUrl: podPhotoUrl,
  podSignature: podSignature,
);

TrackingOnline _onlineState({
  String? dispatchStatusFilter,
  int? nextDispatchCursor,
  CurrentUser? accountUser,
  DriverProfile? driverProfile,
  int offlineQueuedCount = 0,
}) => new TrackingOnline(
  connection: ConnectionStatus.connected,
  onDuty: true,
  availability: DriverAvailability.busy,
  offlineQueuedCount: offlineQueuedCount,
  dispatchStatusFilter: dispatchStatusFilter,
  nextDispatchCursor: nextDispatchCursor,
  accountUser: accountUser,
  driverProfile: driverProfile,
  lastPing: new TelemetryPing(
    latitude: -6.17540,
    longitude: 106.82720,
    recordedAt: DateTime.utc(2026, 12, 30, 8, 15),
  ),
  activeOrders: <Order>[
    _sampleOrder(
      id: 42,
      number: 'ORD-2026-0042',
      awb: 'KX-42',
      status: OrderStatus.assigned,
    ),
  ],
  recentDispatches: <Order>[
    _sampleOrder(
      id: 39,
      number: 'ORD-2026-0039',
      status: OrderStatus.delivered,
      recipient: 'Budi Santoso',
      dropoffAddress: 'Jl. Gatot Subroto No. 18, Jakarta Selatan',
      feeMinor: 2200000,
    ),
    _sampleOrder(
      id: 38,
      number: 'ORD-2026-0038',
      status: OrderStatus.delivered,
      recipient: 'Dina Putri',
      dropoffAddress: 'Jl. MH Thamrin No. 5, Jakarta Pusat',
      feeMinor: 1800000,
    ),
  ],
);

const CourierCredential _issuedCredential = CourierCredential(
  id: '0b0e7f6e-1b7a-4c5e-9c1e-1f2a3b4c5d6e',
  standing: CredentialStanding.issued,
  issueDay: 20760,
  deliveries: 120,
  ratingHundredths: 470,
  daysActive: 95,
  placement: CredentialPlacement(
    generation: 1,
    contractAddress: 'aa',
    leafIndex: '7',
  ),
);

void main() {
  configureGoldenComparator('test/ui/goldens/courier_screens_golden_test.dart');

  setUpAll(() async {
    registerFallbackValue(
      _sampleOrder(id: 1, number: 'ORD-1', status: OrderStatus.assigned),
    );
    await loadGoldenFonts();
  });

  group('TrackingScreen goldens', () {
    _MockTrackingVm createVm(TrackingState state) {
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
      when(() => vm.state).thenReturn(state);

      return vm;
    }

    testWidgets('online command center dark', (WidgetTester tester) async {
      final _MockTrackingVm vm = createVm(_onlineState());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<TrackingViewModel>.value(
          value: vm,
          child: const TrackingScreen(),
        ),
      );
      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_online_dark.png'),
      );
    });

    testWidgets('online command center light', (WidgetTester tester) async {
      final _MockTrackingVm vm = createVm(_onlineState());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: ChangeNotifierProvider<TrackingViewModel>.value(
          value: vm,
          child: const TrackingScreen(),
        ),
      );
      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_online_light.png'),
      );
    });

    testWidgets('online command center high contrast dark', (
      WidgetTester tester,
    ) async {
      final _MockTrackingVm vm = createVm(_onlineState());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.highContrastDark(),
        screen: ChangeNotifierProvider<TrackingViewModel>.value(
          value: vm,
          child: const TrackingScreen(),
        ),
      );
      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_online_high_contrast_dark.png'),
      );
    });

    testWidgets('online command center Indonesian locale dark', (
      WidgetTester tester,
    ) async {
      final _MockTrackingVm vm = createVm(_onlineState());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        locale: const Locale('id'),
        screen: ChangeNotifierProvider<TrackingViewModel>.value(
          value: vm,
          child: const TrackingScreen(),
        ),
      );
      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_online_id_dark.png'),
      );
    });

    testWidgets('offline state dark', (WidgetTester tester) async {
      final _MockTrackingVm vm = createVm(const TrackingOffline());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<TrackingViewModel>.value(
          value: vm,
          child: const TrackingScreen(),
        ),
      );
      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_offline_dark.png'),
      );
    });

    testWidgets('history tab with filters and load more dark', (
      WidgetTester tester,
    ) async {
      final _MockTrackingVm vm = createVm(
        _onlineState(dispatchStatusFilter: 'delivered', nextDispatchCursor: 38),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<TrackingViewModel>.value(
          value: vm,
          child: const TrackingScreen(),
        ),
      );
      await tester.tap(find.text('History'));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_history_tab_dark.png'),
      );
    });

    testWidgets('account tab with profile, vehicle, and preferences light', (
      WidgetTester tester,
    ) async {
      final _MockTrackingVm vm = createVm(
        _onlineState(
          accountUser: const CurrentUser(
            principalId: CourierPrincipalId(
              '11111111-1111-4111-8111-111111111111',
            ),
            userId: 42,
            email: 'wildan.frananda.driver@kinetix.dev',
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
      final _MockPreferencesVm prefsVm = new _MockPreferencesVm();
      when(() => prefsVm.theme).thenReturn(AppThemePreference.light);
      when(() => prefsVm.locale).thenReturn(AppLocalePreference.en);

      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: MultiProvider(
          providers: <ChangeNotifierProvider<ChangeNotifier>>[
            ChangeNotifierProvider<TrackingViewModel>.value(value: vm),
            ChangeNotifierProvider<AppPreferencesViewModel>.value(
              value: prefsVm,
            ),
          ],
          child: const TrackingScreen(),
        ),
      );
      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(TrackingScreen),
        matchesGoldenFile('goldens/tracking_account_tab_light.png'),
      );
    });
  });

  group('OrderScreen goldens', () {
    _MockOrderVm createVm(OrderShowing showing) {
      final _MockOrderVm vm = new _MockOrderVm();
      when(() => vm.bind(any())).thenReturn(null);
      when(vm.pickup).thenAnswer((_) async {});
      when(vm.delivered).thenAnswer((_) async {});
      when(vm.navigateToPickup).thenAnswer((_) async {});
      when(vm.navigateToDropoff).thenAnswer((_) async {});
      when(vm.capturePhoto).thenAnswer((_) async {});
      when(() => vm.state).thenReturn(showing);

      return vm;
    }

    testWidgets('assigned order light', (WidgetTester tester) async {
      final Order order = _sampleOrder(
        id: 42,
        number: 'ORD-2026-0042',
        awb: 'KX-42',
        status: OrderStatus.assigned,
      );
      final _MockOrderVm vm = createVm(new OrderShowing(order));
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: ChangeNotifierProvider<OrderViewModel>.value(
          value: vm,
          child: OrderScreen(order: order),
        ),
      );
      await expectLater(
        find.byType(OrderScreen),
        matchesGoldenFile('goldens/order_assigned_light.png'),
      );
    });

    testWidgets('picked up order with partial POD dark', (
      WidgetTester tester,
    ) async {
      final Order order = _sampleOrder(
        id: 42,
        number: 'ORD-2026-0042',
        awb: 'KX-42',
        status: OrderStatus.pickedUp,
      );
      final _MockOrderVm vm = createVm(
        new OrderShowing(
          order,
          podPhotoUrl: 'https://storage.kinetix.test/pod/42/photo.jpg',
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<OrderViewModel>.value(
          value: vm,
          child: OrderScreen(order: order),
        ),
      );
      await expectLater(
        find.byType(OrderScreen),
        matchesGoldenFile('goldens/order_picked_up_pod_dark.png'),
      );
    });

    testWidgets('picked up order ready to deliver Indonesian dark', (
      WidgetTester tester,
    ) async {
      final Order order = _sampleOrder(
        id: 42,
        number: 'ORD-2026-0042',
        awb: 'KX-42',
        status: OrderStatus.pickedUp,
      );
      final _MockOrderVm vm = createVm(
        new OrderShowing(
          order,
          podPhotoUrl: 'https://storage.kinetix.test/pod/42/photo.jpg',
          podSignature: _validPngDataUri,
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        locale: const Locale('id'),
        screen: ChangeNotifierProvider<OrderViewModel>.value(
          value: vm,
          child: OrderScreen(order: order),
        ),
      );
      await expectLater(
        find.byType(OrderScreen),
        matchesGoldenFile('goldens/order_picked_up_ready_id_dark.png'),
      );
    });

    testWidgets('delivered read-only archive light', (
      WidgetTester tester,
    ) async {
      final Order order = _sampleOrder(
        id: 39,
        number: 'ORD-2026-0039',
        awb: 'KNX-20261108-4Q4PY6WRWE2T2',
        status: OrderStatus.delivered,
        recipient: 'Budi Santoso',
        dropoffAddress: 'Jl. Gatot Subroto No. 18, Jakarta Selatan',
        feeMinor: 2200000,
        deliveredAt: DateTime.utc(2026, 12, 30, 9, 15),
        podPhotoUrl: 'https://storage.kinetix.test/pod/39/photo.jpg',
        podSignature: _validPngDataUri,
      );
      final _MockOrderVm vm = createVm(
        new OrderShowing(
          order,
          podPhotoUrl: order.podPhotoUrl,
          podSignature: order.podSignature,
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: ChangeNotifierProvider<OrderViewModel>.value(
          value: vm,
          child: OrderScreen(order: order),
        ),
      );
      await expectLater(
        find.byType(OrderScreen),
        matchesGoldenFile('goldens/order_delivered_archive_light.png'),
      );
    });
  });

  group('CredentialScreen and PresentScreen goldens', () {
    testWidgets('issued fleet pass light', (WidgetTester tester) async {
      final _MockCredentialVm vm = new _MockCredentialVm();
      when(vm.load).thenAnswer((_) async {});
      when(
        () => vm.state,
      ).thenReturn(const CredentialShowing(_issuedCredential));
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: ChangeNotifierProvider<CredentialViewModel>.value(
          value: vm,
          child: const CredentialScreen(),
        ),
      );
      await expectLater(
        find.byType(CredentialScreen),
        matchesGoldenFile('goldens/credential_issued_light.png'),
      );
    });

    testWidgets('issued fleet pass dark', (WidgetTester tester) async {
      final _MockCredentialVm vm = new _MockCredentialVm();
      when(vm.load).thenAnswer((_) async {});
      when(
        () => vm.state,
      ).thenReturn(const CredentialShowing(_issuedCredential));
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<CredentialViewModel>.value(
          value: vm,
          child: const CredentialScreen(),
        ),
      );
      await expectLater(
        find.byType(CredentialScreen),
        matchesGoldenFile('goldens/credential_issued_dark.png'),
      );
    });

    testWidgets('present asking consent dark', (WidgetTester tester) async {
      final _MockPresentVm vm = new _MockPresentVm();
      when(
        () => vm.setReduceMotion(enabled: any(named: 'enabled')),
      ).thenReturn(null);
      when(() => vm.state).thenReturn(
        new PresentAsking(
          new PresentationOffer(
            contractAddress: 'aa' * 32,
            predicateId: 'bb' * 32,
            challenge: 'cc' * 32,
            answerUrl: Uri.parse('https://verify.example/seal/answer'),
            label: 'Experienced courier',
            deliveries: 100,
            ratingHundredths: 450,
            daysActive: 90,
            issuedSince: '2026-09-29',
          ),
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<PresentViewModel>.value(
          value: vm,
          child: const PresentScreen(),
        ),
      );
      await expectLater(
        find.byType(PresentScreen),
        matchesGoldenFile('goldens/present_asking_dark.png'),
      );
    });
  });

  group('Auth screens goldens', () {
    testWidgets('login credentials dark', (WidgetTester tester) async {
      final _MockLoginVm vm = new _MockLoginVm();
      when(() => vm.email).thenReturn('courier@kinetix.id');
      when(() => vm.password).thenReturn('');
      when(() => vm.delayed).thenReturn(false);
      when(() => vm.delayFailure).thenReturn(null);
      when(() => vm.state).thenReturn(const LoginCredentials());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<LoginViewModel>.value(
          value: vm,
          child: const LoginScreen(),
        ),
      );
      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('goldens/login_credentials_dark.png'),
      );
    });

    testWidgets('login two factor light', (WidgetTester tester) async {
      final _MockLoginVm vm = new _MockLoginVm();
      when(() => vm.email).thenReturn('courier@kinetix.id');
      when(() => vm.password).thenReturn('');
      when(() => vm.delayed).thenReturn(false);
      when(() => vm.delayFailure).thenReturn(null);
      when(() => vm.state).thenReturn(
        const LoginTwoFactor(
          challenge: TwoFactorChallenge(challengeToken: 'c', expiresIn: 300),
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: ChangeNotifierProvider<LoginViewModel>.value(
          value: vm,
          child: const LoginScreen(),
        ),
      );
      await expectLater(
        find.byType(LoginScreen),
        matchesGoldenFile('goldens/login_two_factor_light.png'),
      );
    });

    testWidgets('pending approval light', (WidgetTester tester) async {
      final _MockPendingVm vm = new _MockPendingVm();
      when(() => vm.state).thenReturn(const ApprovalStillPending());
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.light(),
        screen: ChangeNotifierProvider<PendingApprovalViewModel>.value(
          value: vm,
          child: const PendingApprovalScreen(),
        ),
      );
      await expectLater(
        find.byType(PendingApprovalScreen),
        matchesGoldenFile('goldens/pending_approval_light.png'),
      );
    });
  });

  group('Chat screens goldens', () {
    testWidgets('chat inbox dark', (WidgetTester tester) async {
      final _MockChatInboxVm vm = new _MockChatInboxVm();
      when(() => vm.unreadCount).thenReturn(2);
      when(vm.refresh).thenAnswer((_) async {});
      when(() => vm.state).thenReturn(
        const ChatInboxLoaded(
          conversations: <ChatConversation>[
            ChatConversation(
              id: 'conv-1',
              counterpart: 'merchant-42a1b2c3',
              orderNumber: 'ORD-2026-0042',
              startedAtEpochMillis: 1735600000000,
              unreadCount: 2,
              counterpartOnline: true,
              lastMessagePreview: 'Package sealed at counter 2.',
              lastMessageAtEpochMillis: 1735600120000,
            ),
            ChatConversation(
              id: 'conv-2',
              counterpart: 'buyer-99f0e1d2',
              orderNumber: 'ORD-2026-0039',
              startedAtEpochMillis: 1735595000000,
              unreadCount: 0,
              counterpartOnline: false,
              lastMessagePreview: 'Thank you for the fast delivery!',
              lastMessageAtEpochMillis: 1735596000000,
            ),
          ],
          connectionStatus: ChatConnectionStatus.live,
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<ChatInboxViewModel>.value(
          value: vm,
          child: const ChatInboxScreen(),
        ),
      );
      await expectLater(
        find.byType(ChatInboxScreen),
        matchesGoldenFile('goldens/chat_inbox_dark.png'),
      );
    });

    testWidgets('chat thread dark', (WidgetTester tester) async {
      final _MockChatThreadVm vm = new _MockChatThreadVm();
      when(vm.refresh).thenAnswer((_) async {});
      when(vm.loadOlderMessages).thenAnswer((_) async {});
      when(vm.sendDraft).thenAnswer((_) async {});
      when(() => vm.retryMessage(any())).thenAnswer((_) async {});
      when(() => vm.state).thenReturn(
        const ChatThreadLoaded(
          conversationId: 'conv-1',
          counterpartPrincipalId: 'merchant-42',
          counterpartLabel: 'Kinetix Flagship Store',
          orderNumber: 'ORD-2026-0042',
          counterpartOnline: true,
          connectionStatus: ChatConnectionStatus.live,
          nextBefore: 'm-1',
          items: <ChatTimelineItem>[
            ChatTimelineItem(
              localKey: 'msg:m-1',
              messageId: 'm-1',
              body: 'Order is sealed and waiting at the north loading dock.',
              sentAtEpochMillis: 1735600000000,
              isFromCourier: false,
            ),
            ChatTimelineItem(
              localKey: 'msg:m-2',
              messageId: 'm-2',
              body: 'Copy that, pulling up in 3 minutes.',
              sentAtEpochMillis: 1735600060000,
              isFromCourier: true,
              outgoingStatus: ChatOutgoingStatus.sent,
              isReadByCounterpart: true,
            ),
          ],
        ),
      );
      await pumpGoldenScreen(
        tester,
        theme: KinetixTheme.dark(),
        screen: ChangeNotifierProvider<ChatThreadViewModel>.value(
          value: vm,
          child: const ChatThreadScreen(),
        ),
      );
      await expectLater(
        find.byType(ChatThreadScreen),
        matchesGoldenFile('goldens/chat_thread_dark.png'),
      );
    });
  });
}
