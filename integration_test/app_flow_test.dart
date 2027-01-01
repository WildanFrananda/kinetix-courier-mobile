import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/repositories/tracking/duty_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/repositories/wallet/wallet_repository.dart';
import 'package:kinetix_courier/services/storage/app_preferences_store.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/app.dart';
import 'package:kinetix_courier/ui/screens/order/order_screen.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_slide_to_confirm.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';

const CourierPrincipalId _courierPrincipalId = CourierPrincipalId(
  '11111111-1111-4111-8111-111111111111',
);

const DriverSession _session = DriverSession(
  courierPrincipalId: _courierPrincipalId,
  token: 'access',
  refreshToken: 'refresh',
);

const DriverProfile _approved = DriverProfile(
  courierPrincipalId: _courierPrincipalId,
  vehiclePlate: 'B 1234 KIN',
  capacityKg: 150,
  status: 'offline',
  active: true,
);

const String _code = '123456';

class FakeSession implements SessionRepository {
  DriverSession? stored;
  bool pendingApproval = false;
  bool secondFactor = false;
  bool twoFactorEnabled = false;
  final List<Failure> loginRefusals = <Failure>[];
  int codesTried = 0;
  final StreamController<bool> _twoFactorChanges =
      new StreamController<bool>.broadcast();

  @override
  Stream<bool> get twoFactorEnabledChanges => _twoFactorChanges.stream;

  @override
  Future<DriverSession?> currentSession() async => stored;

  @override
  Future<Result<DriverProfile>> standing() async => pendingApproval
      ? const Err<DriverProfile>(PendingApprovalFailure())
      : const Ok<DriverProfile>(_approved);

  @override
  Future<Result<CurrentUser>> currentUser() async => new Ok<CurrentUser>(
    new CurrentUser(
      principalId: _courierPrincipalId,
      userId: 1,
      email: 'driver@kinetix.test',
      role: 'driver',
      isTwoFactorEnabled: twoFactorEnabled,
    ),
  );

  @override
  Future<Result<TwoFactorSetup>> setupTwoFactor({
    required int userId,
    required String password,
  }) async {
    return const Ok<TwoFactorSetup>(
      TwoFactorSetup(
        secret: 'JBSWY3DPEHPK3PXP',
        qrCodeUrl:
            'otpauth://totp/Kinetix:driver@kinetix.test?secret=JBSWY3DPEHPK3PXP',
      ),
    );
  }

  @override
  Future<Result<Unit>> enableTwoFactor({
    required int userId,
    required String password,
    required String code,
  }) async {
    twoFactorEnabled = true;
    _twoFactorChanges.add(true);

    return const Ok<Unit>(Unit.unit);
  }

  @override
  Future<Result<Unit>> disableTwoFactor({
    required int userId,
    required String password,
    required String code,
  }) async {
    twoFactorEnabled = false;
    _twoFactorChanges.add(false);

    return const Ok<Unit>(Unit.unit);
  }

  @override
  Future<void> dispose() => _twoFactorChanges.close();

  @override
  Future<Result<LoginOutcome>> login({
    required String email,
    required String password,
    String? turnstileToken,
  }) async {
    if (loginRefusals.isNotEmpty) {
      return new Err<LoginOutcome>(loginRefusals.removeAt(0));
    }

    if (pendingApproval) {
      stored = _session;

      return const Err<LoginOutcome>(PendingApprovalFailure());
    }

    if (secondFactor) {
      return const Ok<LoginOutcome>(
        SecondFactorRequired(
          TwoFactorChallenge(challengeToken: 'challenge', expiresIn: 300),
        ),
      );
    }

    stored = _session;

    return const Ok<LoginOutcome>(LoggedIn(_session));
  }

  @override
  Future<Result<DriverSession>> verifySecondFactor({
    required TwoFactorChallenge challenge,
    required String code,
  }) async {
    codesTried++;

    if (codesTried > 5) {
      return const Err<DriverSession>(
        ChallengeSpentFailure(reason: ChallengeSpentReason.exhausted),
      );
    }

    if (code != _code) {
      return const Err<DriverSession>(
        RefusedFailure(reason: RefusedReason.wrongTwoFactorCode),
      );
    }

    stored = _session;

    return const Ok<DriverSession>(_session);
  }

  @override
  Future<Result<DriverSession>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String vehiclePlate,
    required int capacityKg,
    String? turnstileToken,
  }) async {
    stored = _session;
    pendingApproval = true;

    return const Ok<DriverSession>(_session);
  }

  @override
  Future<void> logout() async => stored = null;
}

class FakeConnection implements ConnectionRepository {
  final StreamController<ConnectionStatus> _status =
      new StreamController<ConnectionStatus>.broadcast();
  final StreamController<SessionEnd> _ended =
      new StreamController<SessionEnd>.broadcast();

  void end(SessionEnd end) => _ended.add(end);

  @override
  Stream<ConnectionStatus> get statusStream => _status.stream;

  @override
  Stream<SessionEnd> get sessionEnded => _ended.stream;

  @override
  Future<void> connect(DriverSession session) async =>
      _status.add(ConnectionStatus.connected);

  @override
  Future<void> disconnect() async => _status.add(ConnectionStatus.disconnected);

  @override
  void onResume() {}

  @override
  Future<void> dispose() async {
    await _status.close();
    await _ended.close();
  }
}

class FakeOrders implements OrderRepository {
  final StreamController<JobUpdate> _jobs =
      new StreamController<JobUpdate>.broadcast();

  String? deliveredWithPhoto;
  String? deliveredWithSignature;
  String? keptSignature;

  void assign(Order order) => _jobs.add(new JobActive(order));

  void takeOff(OrderId id) {
    _jobs
      ..add(new JobUnassigned(id))
      ..add(const JobNone());
  }

  @override
  Stream<JobUpdate> watchJobs() => _jobs.stream;

  @override
  Future<Result<CourierDispatchPage>> listDispatches({
    String? status,
    int? limit,
    int? before,
  }) async =>
      const Ok<CourierDispatchPage>(CourierDispatchPage(orders: <Order>[]));

  @override
  Future<Result<Unit>> pickup(OrderId orderId) async {
    _jobs.add(new JobActive(_order(OrderStatus.pickedUp)));

    return const Ok<Unit>(Unit.unit);
  }

  @override
  Future<Result<String?>> capturePodPhoto(
    OrderId orderId,
  ) async => new Ok<String?>(
    'https://storage.kinetix.test/kinetix-pod/pod/${orderId.value}/photo.jpg',
  );

  @override
  Future<Result<String>> attachPodSignature(
    OrderId orderId,
    Uint8List pngBytes,
  ) async {
    final String encoded = 'data:image/png;base64,${base64Encode(pngBytes)}';
    keptSignature = encoded;

    return new Ok<String>(encoded);
  }

  @override
  Future<DeliveryProofDraft> proofDraft(OrderId orderId) async =>
      const DeliveryProofDraft();

  @override
  Future<void> keepSignature(OrderId orderId, String podSignature) async {
    keptSignature = podSignature;
  }

  @override
  Future<void> discardProofDraft(OrderId orderId) async {}

  @override
  Future<Result<String>> attachPodPhoto(
    OrderId orderId,
    String localPath,
  ) async => new Ok<String>(
    'https://storage.kinetix.test/kinetix-pod/pod/${orderId.value}/photo.jpg',
  );

  @override
  Uint8List? cachedPodPhotoBytes(OrderId orderId) => null;

  @override
  Future<Result<Unit>> delivered(
    OrderId orderId, {
    required String podPhotoUrl,
    required String podSignature,
  }) async {
    deliveredWithPhoto = podPhotoUrl;
    deliveredWithSignature = podSignature;

    return const Ok<Unit>(Unit.unit);
  }

  Future<void> dispose() async {
    await _jobs.close();
  }
}

class FakePreferencesStore implements AppPreferencesStore {
  AppPreferences _stored = const AppPreferences();

  @override
  Future<AppPreferences> read() async => _stored;

  @override
  Future<void> save(AppPreferences preferences) async {
    _stored = preferences;
  }

  @override
  Future<void> dispose() async {}
}

class FakeDuty implements DutyRepository {
  final StreamController<DriverAvailability> _availability =
      new StreamController<DriverAvailability>.broadcast();
  final StreamController<TelemetryPing> _sent =
      new StreamController<TelemetryPing>.broadcast();
  final StreamController<Failure> _problems =
      new StreamController<Failure>.broadcast();
  final StreamController<int> _offlineQueueCount =
      new StreamController<int>.broadcast();

  bool _onDuty = false;

  @override
  bool get onDuty => _onDuty;

  @override
  int get queuedOfflineCount => 0;

  @override
  Stream<int> get offlineQueueCount => _offlineQueueCount.stream;

  @override
  Stream<DriverAvailability> get availability => _availability.stream;

  @override
  Stream<TelemetryPing> get sent => _sent.stream;

  @override
  Stream<Failure> get problems => _problems.stream;

  @override
  Future<Result<DriverAvailability>> goOnDuty() async {
    _onDuty = true;

    return const Ok<DriverAvailability>(DriverAvailability.online);
  }

  @override
  Future<Result<DriverAvailability>> goOffDuty() async {
    _onDuty = false;

    return const Ok<DriverAvailability>(DriverAvailability.offline);
  }

  @override
  Future<void> openAppSettings() async {}

  @override
  Future<void> dispose() async {
    await _availability.close();
    await _sent.close();
    await _problems.close();
    await _offlineQueueCount.close();
  }
}

class FakeWallet implements WalletRepository {
  DriverWallet current = const DriverWallet(
    id: 11,
    ownerPrincipalId: _courierPrincipalId,
    exists: true,
    availableMinor: 24500000,
    pendingMinor: 3000000,
    currency: 'IDR',
  );

  @override
  Future<Result<DriverWallet>> balance() async => new Ok<DriverWallet>(current);
}

class FakePushNotifications implements PushNotificationRepository {
  final StreamController<PushDeviceSnapshot> _snapshots =
      new StreamController<PushDeviceSnapshot>.broadcast();
  final StreamController<PushNotificationTap> _taps =
      new StreamController<PushNotificationTap>.broadcast();
  final StreamController<IncomingCallWakeup> _incomingCalls =
      new StreamController<IncomingCallWakeup>.broadcast();

  PushDeviceSnapshot snapshot = const PushDeviceSnapshot(
    status: PushRegistrationStatus.registered,
    currentToken: 'fcm-token-1234567890-abcdef',
    registeredPrincipalId: '11111111-1111-4111-8111-111111111111',
  );
  NotificationPermissionStatus permission =
      NotificationPermissionStatus.granted;
  int syncCalls = 0;

  @override
  PushDeviceSnapshot get currentSnapshot => snapshot;

  @override
  Stream<PushDeviceSnapshot> get snapshots => _snapshots.stream;

  @override
  Stream<PushNotificationTap> get taps => _taps.stream;

  @override
  Stream<IncomingCallWakeup> get incomingCalls => _incomingCalls.stream;

  @override
  String get platformWireName => 'ANDROID';

  @override
  Future<void> start() async {}

  @override
  Future<void> onAppResumed() async {}

  @override
  Future<PushDeviceSnapshot> refreshLocalSnapshot() async => snapshot;

  @override
  Future<Result<PushDeviceSnapshot>> registerDeviceIfNeeded({
    bool force = false,
  }) async {
    syncCalls++;
    if (!_snapshots.isClosed) {
      _snapshots.add(snapshot);
    }

    return new Ok<PushDeviceSnapshot>(snapshot);
  }

  @override
  Future<Result<PushDeviceSnapshot>> handleVerificationChallenge({
    required String nonce,
    required String expiresAtIso,
  }) async => new Ok<PushDeviceSnapshot>(snapshot);

  @override
  Future<void> forgetCurrentDevice(DriverSession session) async {}

  @override
  Future<NotificationPermissionStatus> checkPermission() async => permission;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    return permission = NotificationPermissionStatus.granted;
  }

  @override
  Future<bool> openSystemNotificationSettings() async => true;

  @override
  Future<void> dispose() async {
    await _snapshots.close();
    await _taps.close();
    await _incomingCalls.close();
  }
}

class FakeChat implements ChatRepository {
  final StreamController<ChatStreamSnapshot> _status =
      new StreamController<ChatStreamSnapshot>.broadcast();
  final StreamController<ChatRealtimeEvent> _events =
      new StreamController<ChatRealtimeEvent>.broadcast();

  final List<ChatConversation> conversations = <ChatConversation>[];
  final Map<String, List<ChatMessage>> messagesByConv =
      <String, List<ChatMessage>>{};

  @override
  ChatStreamSnapshot get currentConnectionStatus =>
      const ChatStreamSnapshot(connectionStatus: ChatConnectionStatus.live);

  @override
  Stream<ChatStreamSnapshot> get connectionStatus => _status.stream;

  @override
  Stream<ChatRealtimeEvent> get realtimeEvents => _events.stream;

  @override
  Stream<ChatStreamSnapshot> acquireRealtimeConnection() =>
      Stream<ChatStreamSnapshot>.value(currentConnectionStatus);

  @override
  Future<String?> currentPrincipalId() async => _courierPrincipalId.value;

  @override
  Future<Result<ChatConversation>> openConversation({
    required String counterpartPrincipalId,
    String? orderNumber,
  }) async {
    final ChatConversation created = new ChatConversation(
      id: 'conv-$counterpartPrincipalId',
      counterpart: counterpartPrincipalId,
      orderNumber: orderNumber,
      startedAtEpochMillis: 1735600000000,
      unreadCount: 0,
      counterpartOnline: true,
    );
    if (!conversations.any((ChatConversation c) => c.id == created.id)) {
      conversations.add(created);
    }

    return new Ok<ChatConversation>(created);
  }

  @override
  Future<Result<List<ChatConversation>>> listConversations({
    int limit = 50,
  }) async => new Ok<List<ChatConversation>>(
    List<ChatConversation>.unmodifiable(conversations),
  );

  @override
  Future<Result<ChatMessagePage>> listMessages({
    required String conversationId,
    String? before,
    int limit = 50,
  }) async => new Ok<ChatMessagePage>(
    new ChatMessagePage(
      messages: List<ChatMessage>.unmodifiable(
        messagesByConv[conversationId] ?? const <ChatMessage>[],
      ),
    ),
  );

  @override
  Future<Result<ChatSendMessageReply>> sendMessage({
    required String conversationId,
    required String body,
    required String clientMsgId,
  }) async {
    final ChatMessage msg = new ChatMessage(
      id: 'msg-${(messagesByConv[conversationId]?.length ?? 0) + 1}',
      conversationId: conversationId,
      sender: _courierPrincipalId.value,
      body: body,
      sentAtEpochMillis: 1735600100000,
      clientMsgId: clientMsgId,
    );
    messagesByConv.putIfAbsent(conversationId, () => <ChatMessage>[]).add(msg);

    return new Ok<ChatSendMessageReply>(
      new ChatSendMessageReply(
        correlationId: clientMsgId,
        status: ChatCommandStatus.accepted,
        message: msg,
        deliveredLive: true,
      ),
    );
  }

  @override
  Future<Result<ChatMarkReadReply>> markRead({
    required String conversationId,
    required String lastReadMessageId,
    required String clientReqId,
  }) async => new Ok<ChatMarkReadReply>(
    new ChatMarkReadReply(
      correlationId: clientReqId,
      status: ChatCommandStatus.accepted,
      unreadCount: 0,
      advanced: true,
    ),
  );

  @override
  Future<void> disconnectRealtime() async {}

  Future<void> dispose() async {
    await _status.close();
    await _events.close();
  }
}

Order _order(OrderStatus status) => new Order(
  id: const OrderId(5),
  status: status,
  weightKg: 1,
  pickup: const LatLng(latitude: 1, longitude: 2),
  dropoff: const LatLng(latitude: 3, longitude: 4),
  assignedAt: DateTime.utc(2026),
  orderNumber: 'ORD-5',
  merchantStoreName: 'Kinetix Flagship',
  merchantPrincipalId: 'merchant-principal-1',
  customerPrincipalId: 'buyer-principal-1',
  recipientName: 'Siti Rahma',
);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late FakeSession session;
  late FakeConnection connection;
  late FakeOrders orders;
  late FakeDuty duty;
  late FakeWallet wallet;
  late FakePushNotifications push;
  late FakeChat chat;
  late FakePreferencesStore preferencesStore;

  setUp(() async {
    await AppInjection.configureDependencies();
    AppInjection.getIt.allowReassignment = true;
    session = new FakeSession();
    connection = new FakeConnection();
    orders = new FakeOrders();
    duty = new FakeDuty();
    wallet = new FakeWallet();
    push = new FakePushNotifications();
    chat = new FakeChat();
    preferencesStore = new FakePreferencesStore();
    AppInjection.getIt
      ..registerLazySingleton<SessionRepository>(() => session)
      ..registerLazySingleton<ConnectionRepository>(() => connection)
      ..registerLazySingleton<OrderRepository>(() => orders)
      ..registerLazySingleton<DutyRepository>(() => duty)
      ..registerLazySingleton<WalletRepository>(() => wallet)
      ..registerLazySingleton<PushNotificationRepository>(() => push)
      ..registerLazySingleton<ChatRepository>(() => chat)
      ..registerLazySingleton<AppPreferencesStore>(() => preferencesStore);
  });

  tearDown(() async {
    await AppInjection.getIt.reset();
    await connection.dispose();
    await session.dispose();
    await orders.dispose();
    await duty.dispose();
    await push.dispose();
    await chat.dispose();
  });

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(const KinetixCourierApp());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField).at(0), 'driver@kinetix.test');
    await tester.enterText(find.byType(TextField).at(1), 'fixture-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'login, go on duty, pick up, prove the delivery with photo and signature',
    (WidgetTester tester) async {
      await start(tester);
      expect(find.text('Log in'), findsOneWidget);

      await signIn(tester);
      expect(find.text('On duty'), findsOneWidget);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(find.text('Availability: Online'), findsOneWidget);

      orders.assign(_order(OrderStatus.assigned));
      await tester.pumpAndSettle();
      final Finder pickup = find.byKey(
        const ValueKey<String>('order-pickup-slider'),
      );
      await tester.drag(pickup, Offset(tester.getSize(pickup).width, 0));
      await tester.pumpAndSettle();
      expect(find.text('Picked up'), findsOneWidget);

      final Finder deliver = find.byKey(
        const ValueKey<String>('order-deliver-slider'),
      );
      expect(tester.widget<KinetixSlideToConfirm>(deliver).enabled, isFalse);

      final OrderViewModel vm = Provider.of<OrderViewModel>(
        tester.element(find.byType(OrderScreen)),
        listen: false,
      );
      await vm.attachPhoto('/camera/photo.jpg');
      await tester.pumpAndSettle();
      expect(tester.widget<KinetixSlideToConfirm>(deliver).enabled, isFalse);

      await tester.tap(find.text('Add Signature'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Signature), const Offset(120, 40));
      await tester.tap(
        find.byKey(const ValueKey<String>('signature-save-button')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Signed'), findsOneWidget);
      expect(orders.keptSignature, startsWith('data:image/png;base64,'));

      await tester.ensureVisible(deliver);
      expect(tester.widget<KinetixSlideToConfirm>(deliver).enabled, isTrue);
      await tester.drag(deliver, Offset(tester.getSize(deliver).width, 0));
      await tester.pumpAndSettle();

      expect(
        orders.deliveredWithPhoto,
        'https://storage.kinetix.test/kinetix-pod/pod/5/photo.jpg',
      );
      expect(
        orders.deliveredWithSignature,
        startsWith('data:image/png;base64,'),
      );
      expect(find.text('On duty'), findsOneWidget);
    },
  );

  testWidgets('a second factor is asked for, then signs in', (
    WidgetTester tester,
  ) async {
    session.secondFactor = true;
    await start(tester);

    await signIn(tester);
    expect(find.text('Authentication code'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '000000');
    await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
    await tester.pumpAndSettle();
    expect(find.text('That code is not valid.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), _code);
    await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
    await tester.pumpAndSettle();
    expect(find.text('On duty'), findsOneWidget);
  });

  testWidgets('five wrong codes send the courier back to the password', (
    WidgetTester tester,
  ) async {
    session.secondFactor = true;
    await start(tester);
    await signIn(tester);

    for (int attempt = 0; attempt < 6; attempt++) {
      await tester.enterText(find.byType(TextField), '000000');
      await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
      await tester.pumpAndSettle();
    }

    expect(
      find.text(
        'Too many wrong codes for this sign-in. Enter your password again, '
        'then the current code.',
      ),
      findsOneWidget,
    );
    expect(find.text('Authentication code'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
  });

  testWidgets(
    'a delayed sign-in says how long to wait, holds the button, then lets the courier in',
    (WidgetTester tester) async {
      session.loginRefusals.add(
        const SignInDelayedFailure(Duration(seconds: 1)),
      );
      await start(tester);

      await signIn(tester);

      expect(
        find.text('Too many sign-in attempts. Try again in 1 second.'),
        findsOneWidget,
      );
      final Finder logIn = find.widgetWithText(FilledButton, 'Log in');
      expect(tester.widget<FilledButton>(logIn).onPressed, isNull);

      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(logIn).onPressed, isNotNull);

      await tester.tap(logIn);
      await tester.pumpAndSettle();
      expect(find.text('On duty'), findsOneWidget);
    },
  );

  testWidgets('an administrator is told the app is for couriers', (
    WidgetTester tester,
  ) async {
    session.loginRefusals.add(const AdminAccountFailure());
    await start(tester);

    await signIn(tester);

    expect(find.textContaining('administrator account'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
    expect(session.stored, isNull);
  });

  testWidgets(
    'a build identity does not accept asks for an update, not for a password',
    (WidgetTester tester) async {
      session.loginRefusals.add(const AppUpdateRequiredFailure());
      await start(tester);

      await signIn(tester);
      expect(find.text('Update the app'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Try again'));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(FilledButton, 'Log in'), findsOneWidget);
    },
  );

  testWidgets(
    'a session identity will not renew for this build asks for an update and is kept',
    (WidgetTester tester) async {
      session.stored = _session;
      await start(tester);
      expect(find.text('On duty'), findsOneWidget);

      connection.end(const SessionUpdateRequired());
      await tester.pumpAndSettle();

      expect(find.text('Update the app'), findsOneWidget);
      expect(session.stored, _session);
    },
  );

  testWidgets('registration waits for approval', (WidgetTester tester) async {
    await start(tester);

    await tester.tap(find.text("Don't have an account? Register"));
    await tester.pumpAndSettle();
    expect(find.text('Register Driver'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Budi Santoso');
    await tester.enterText(find.byType(TextField).at(1), 'budi@kinetix.test');
    await tester.enterText(find.byType(TextField).at(2), '081234567890');
    await tester.enterText(find.byType(TextField).at(3), 'fixture-password-1');
    await tester.enterText(find.byType(TextField).at(4), 'B 1234 KIN');
    await tester.enterText(find.byType(TextField).at(5), '150');

    final Finder submit = find.widgetWithText(
      FilledButton,
      'Submit Registration',
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(
      find.text('Your account is awaiting admin approval'),
      findsOneWidget,
    );
  });

  testWidgets('a stored session of a pending courier waits for approval', (
    WidgetTester tester,
  ) async {
    session
      ..stored = _session
      ..pendingApproval = true;

    await start(tester);

    expect(
      find.text('Your account is awaiting admin approval'),
      findsOneWidget,
    );
  });

  testWidgets('a session that ended returns to the login', (
    WidgetTester tester,
  ) async {
    session.stored = _session;
    await start(tester);
    expect(find.text('On duty'), findsOneWidget);

    connection.end(const SessionSignedOut());
    await tester.pumpAndSettle();

    expect(find.text('Log in'), findsOneWidget);
    expect(session.stored, isNull);
  });

  testWidgets('a job taken off the courier says so', (
    WidgetTester tester,
  ) async {
    session.stored = _session;
    await start(tester);

    orders.assign(_order(OrderStatus.assigned));
    await tester.pumpAndSettle();
    orders.takeOff(const OrderId(5));
    await tester.pumpAndSettle();

    expect(find.text('Dispatch has taken this job off you'), findsOneWidget);
  });
  testWidgets(
    'a pending courier who signs in waits for approval, and is let in once approved',
    (WidgetTester tester) async {
      session.pendingApproval = true;
      await start(tester);

      await signIn(tester);
      expect(
        find.text('Your account is awaiting admin approval'),
        findsOneWidget,
      );

      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      expect(find.text('Still waiting for approval.'), findsOneWidget);

      session.pendingApproval = false;
      await tester.tap(find.text('Check again'));
      await tester.pumpAndSettle();
      expect(find.text('On duty'), findsOneWidget);
    },
  );

  testWidgets('account tab opens push notification settings and syncs device', (
    WidgetTester tester,
  ) async {
    session.stored = _session;
    await start(tester);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    final Finder tile = find.byKey(
      const ValueKey<String>('account-notifications-tile'),
    );
    await tester.scrollUntilVisible(
      tile,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.text('Device registration'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);

    final int beforeSync = push.syncCalls;
    final Finder syncBtn = find.byKey(
      const ValueKey<String>('notification-sync-device-button'),
    );
    await tester.scrollUntilVisible(
      syncBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(syncBtn);
    await tester.pumpAndSettle();

    expect(push.syncCalls, beforeSync + 1);
    expect(find.text('Push device registration synced.'), findsOneWidget);
  });

  testWidgets(
    'order screen opens merchant chat and sends a message end-to-end',
    (WidgetTester tester) async {
      session.stored = _session;
      await start(tester);

      orders.assign(_order(OrderStatus.assigned));
      await tester.pumpAndSettle();

      final Finder chatMerchant = find.text('Chat merchant');
      await tester.scrollUntilVisible(
        chatMerchant,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(chatMerchant);
      await tester.pumpAndSettle();

      expect(find.text('Kinetix Flagship'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Arriving at counter 2');
      await tester.pump();
      await tester.tap(find.byTooltip('Send message'));
      await tester.pumpAndSettle();

      expect(find.text('Arriving at counter 2'), findsOneWidget);
      expect(find.text('Sent'), findsOneWidget);
    },
  );
}
