import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/repositories/tracking/duty_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/repositories/wallet/wallet_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockConn extends Mock implements ConnectionRepository {}

class _MockOrders extends Mock implements OrderRepository {}

class _MockDuty extends Mock implements DutyRepository {}

class _MockSession extends Mock implements SessionRepository {}

class _MockWallet extends Mock implements WalletRepository {}

class _MockPush extends Mock implements PushNotificationRepository {}

Order _order(int id) => new Order(
  id: new OrderId(id),
  status: OrderStatus.assigned,
  weightKg: 1,
  pickup: const LatLng(latitude: 1, longitude: 2),
  dropoff: const LatLng(latitude: 3, longitude: 4),
  assignedAt: DateTime.utc(2026),
);

Future<void> pump() async {
  for (int i = 0; i < 4; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late _MockConn conn;
  late _MockOrders orders;
  late _MockDuty duty;
  late _MockSession session;
  late _MockWallet wallet;
  late _MockPush push;
  late AppRouterState router;
  late bool onDuty;

  late StreamController<ConnectionStatus> statusCtrl;
  late StreamController<TelemetryPing> pingCtrl;
  late StreamController<DriverAvailability> availabilityCtrl;
  late StreamController<Failure> problemCtrl;
  late StreamController<int> offlineQueueCtrl;
  late StreamController<JobUpdate> orderCtrl;
  late StreamController<bool> twoFactorCtrl;
  late StreamController<PushDeviceSnapshot> pushSnapshotCtrl;
  late StreamController<PushNotificationTap> pushTapCtrl;
  late StreamController<SessionEnd> endCtrl;

  setUpAll(() {
    registerFallbackValue(
      const DriverSession(
        courierPrincipalId: CourierPrincipalId(''),
        token: '',
        refreshToken: 'refresh-token',
      ),
    );
  });

  setUp(() {
    conn = new _MockConn();
    orders = new _MockOrders();
    duty = new _MockDuty();
    session = new _MockSession();
    wallet = new _MockWallet();
    push = new _MockPush();
    router = new AppRouterState();
    onDuty = false;

    statusCtrl = StreamController<ConnectionStatus>.broadcast();
    pingCtrl = StreamController<TelemetryPing>.broadcast();
    availabilityCtrl = StreamController<DriverAvailability>.broadcast();
    problemCtrl = StreamController<Failure>.broadcast();
    offlineQueueCtrl = StreamController<int>.broadcast();
    orderCtrl = StreamController<JobUpdate>.broadcast();
    twoFactorCtrl = StreamController<bool>.broadcast();
    pushSnapshotCtrl = StreamController<PushDeviceSnapshot>.broadcast();
    pushTapCtrl = StreamController<PushNotificationTap>.broadcast();
    endCtrl = StreamController<SessionEnd>.broadcast();

    when(() => conn.statusStream).thenAnswer((_) => statusCtrl.stream);
    when(() => conn.sessionEnded).thenAnswer((_) => endCtrl.stream);
    when(() => duty.sent).thenAnswer((_) => pingCtrl.stream);
    when(() => duty.availability).thenAnswer((_) => availabilityCtrl.stream);
    when(() => duty.problems).thenAnswer((_) => problemCtrl.stream);
    when(() => duty.queuedOfflineCount).thenReturn(0);
    when(
      () => duty.offlineQueueCount,
    ).thenAnswer((_) => offlineQueueCtrl.stream);
    when(() => duty.onDuty).thenAnswer((_) => onDuty);
    when(() => orders.watchJobs()).thenAnswer((_) => orderCtrl.stream);
    when(
      () => orders.listDispatches(
        status: any(named: 'status'),
        limit: any(named: 'limit'),
        before: any(named: 'before'),
      ),
    ).thenAnswer(
      (_) async =>
          const Ok<CourierDispatchPage>(CourierDispatchPage(orders: <Order>[])),
    );
    when(() => session.currentSession()).thenAnswer(
      (_) async => const DriverSession(
        courierPrincipalId: CourierPrincipalId(
          '11111111-1111-4111-8111-111111111111',
        ),
        token: 't',
        refreshToken: 'refresh-token',
      ),
    );
    when(() => conn.connect(any())).thenAnswer((_) async {});
    when(() => conn.disconnect()).thenAnswer((_) async {});
    when(() => duty.goOnDuty()).thenAnswer((_) async {
      onDuty = true;

      return const Ok<DriverAvailability>(DriverAvailability.online);
    });
    when(() => duty.goOffDuty()).thenAnswer((_) async {
      onDuty = false;

      return const Ok<DriverAvailability>(DriverAvailability.offline);
    });
    when(() => session.logout()).thenAnswer((_) async {});
    when(
      () => session.twoFactorEnabledChanges,
    ).thenAnswer((_) => twoFactorCtrl.stream);
    when(() => wallet.balance()).thenAnswer(
      (_) async => const Ok<DriverWallet>(
        DriverWallet(
          id: 9,
          ownerPrincipalId: CourierPrincipalId(
            '11111111-1111-4111-8111-111111111111',
          ),
          exists: true,
          availableMinor: 12500000,
          pendingMinor: 1500000,
          currency: 'IDR',
        ),
      ),
    );
    when(() => session.currentUser()).thenAnswer(
      (_) async => const Ok<CurrentUser>(
        CurrentUser(
          principalId: CourierPrincipalId(
            '11111111-1111-4111-8111-111111111111',
          ),
          userId: 7,
          email: 'courier@kinetix.test',
          role: 'driver',
          isTwoFactorEnabled: true,
        ),
      ),
    );
    when(() => session.standing()).thenAnswer(
      (_) async => const Ok<DriverProfile>(
        DriverProfile(
          courierPrincipalId: CourierPrincipalId(
            '11111111-1111-4111-8111-111111111111',
          ),
          vehiclePlate: 'B 1234 KIN',
          capacityKg: 150,
          status: 'offline',
          active: true,
        ),
      ),
    );
    when(() => push.currentSnapshot).thenReturn(const PushDeviceSnapshot());
    when(() => push.snapshots).thenAnswer((_) => pushSnapshotCtrl.stream);
    when(() => push.taps).thenAnswer((_) => pushTapCtrl.stream);
    when(
      () => push.checkPermission(),
    ).thenAnswer((_) async => NotificationPermissionStatus.granted);
    when(
      () => push.refreshLocalSnapshot(),
    ).thenAnswer((_) async => const PushDeviceSnapshot());
    when(
      () => push.registerDeviceIfNeeded(force: any(named: 'force')),
    ).thenAnswer(
      (_) async => const Ok<PushDeviceSnapshot>(PushDeviceSnapshot()),
    );
  });

  tearDown(() async {
    await statusCtrl.close();
    await pingCtrl.close();
    await availabilityCtrl.close();
    await problemCtrl.close();
    await offlineQueueCtrl.close();
    await orderCtrl.close();
    await twoFactorCtrl.close();
    await pushSnapshotCtrl.close();
    await pushTapCtrl.close();
    await endCtrl.close();
  });

  TrackingViewModel build() =>
      new TrackingViewModel(router, conn, orders, duty, session, wallet, push);

  Future<TrackingViewModel> connected() async {
    final TrackingViewModel vm = build();
    await pump();
    statusCtrl.add(ConnectionStatus.connected);
    await pump();

    return vm;
  }

  test('connected status yields TrackingOnline', () async {
    final TrackingViewModel vm = await connected();

    expect(vm.state, isA<TrackingOnline>());
  });

  test('order event pushes OrderRoute once (dedup)', () async {
    build();
    await pump();
    orderCtrl.add(new JobActive(_order(5)));
    await pump();
    orderCtrl.add(new JobActive(_order(5)));
    await pump();
    expect(router.stack.whereType<OrderRoute>().length, 1);
  });

  test('going on duty shows the availability the server decided', () async {
    when(() => duty.goOnDuty()).thenAnswer((_) async {
      onDuty = true;

      return const Ok<DriverAvailability>(DriverAvailability.busy);
    });
    final TrackingViewModel vm = await connected();

    await vm.toggleDuty();

    final TrackingOnline state = vm.state as TrackingOnline;
    expect(state.onDuty, isTrue);
    expect(state.availability, DriverAvailability.busy);
  });

  test('going off duty asks the duty repository', () async {
    final TrackingViewModel vm = await connected();
    await vm.toggleDuty();

    await vm.toggleDuty();

    verify(() => duty.goOffDuty()).called(1);
    expect(
      (vm.state as TrackingOnline).availability,
      DriverAvailability.offline,
    );
  });

  test('an active job shows the courier busy while on duty', () async {
    final TrackingViewModel vm = await connected();
    await vm.toggleDuty();

    orderCtrl.add(new JobActive(_order(5)));
    await pump();
    expect((vm.state as TrackingOnline).availability, DriverAvailability.busy);

    orderCtrl.add(const JobNone());
    await pump();
    expect(
      (vm.state as TrackingOnline).availability,
      DriverAvailability.online,
    );
  });

  test('a cancelled job frees the courier and opens nothing', () async {
    final TrackingViewModel vm = await connected();
    await vm.toggleDuty();
    orderCtrl.add(new JobActive(_order(5)));
    await pump();

    orderCtrl.add(const JobCancelled(OrderId(5)));
    await pump();

    expect(
      (vm.state as TrackingOnline).availability,
      DriverAvailability.online,
    );
    expect(router.stack.whereType<OrderRoute>(), hasLength(1));
  });

  test('toggleDuty blocked on permission failure', () async {
    when(() => duty.goOnDuty()).thenAnswer(
      (_) async => const Err<DriverAvailability>(PermissionFailure()),
    );
    final TrackingViewModel vm = await connected();

    await vm.toggleDuty();

    expect((vm.state as TrackingOnline).permissionBlocked, isTrue);
  });

  test('a telemetry problem is shown to the courier', () async {
    final TrackingViewModel vm = await connected();

    problemCtrl.add(const ChannelFailure('invalid_telemetry'));
    await pump();

    expect(
      (vm.state as TrackingOnline).lastProblem,
      const ChannelFailure('invalid_telemetry'),
    );
  });

  test(
    'a session that ended (a refresh refused after a second-factor change) signs out cleanly',
    () async {
      build();
      await pump();

      endCtrl.add(const SessionSignedOut());
      await pump();

      verifyInOrder(<void Function()>[
        () => duty.goOffDuty(),
        () => conn.disconnect(),
        () => session.logout(),
      ]);
      expect(router.stack.single, isA<LoginRoute>());
    },
  );

  test(
    'a build identity no longer accepts asks for an update and keeps the session',
    () async {
      build();
      await pump();

      endCtrl.add(const SessionUpdateRequired());
      await pump();

      expect(router.stack.single, isA<UpdateRequiredRoute>());
      verify(() => duty.goOffDuty()).called(1);
      verify(() => conn.disconnect()).called(1);
      verifyNever(() => session.logout());
    },
  );

  test(
    'an account not approved goes to the waiting screen and keeps the session',
    () async {
      build();
      await pump();

      endCtrl.add(const SessionNotApproved());
      await pump();

      expect(router.stack.single, isA<PendingApprovalRoute>());
      verify(() => conn.disconnect()).called(1);
      verifyNever(() => session.logout());
    },
  );

  test(
    'logout goes off duty, closes the socket, then ends the session',
    () async {
      final TrackingViewModel vm = await connected();

      await vm.logout();

      verifyInOrder(<void Function()>[
        () => duty.goOffDuty(),
        () => conn.disconnect(),
        () => session.logout(),
      ]);
      expect(router.stack.single, isA<LoginRoute>());
    },
  );

  test('offline queue updates reflect on TrackingOnline state', () async {
    final TrackingViewModel vm = await connected();

    offlineQueueCtrl.add(4);
    await pump();

    expect((vm.state as TrackingOnline).offlineQueuedCount, 4);
  });

  test('dispatch filter and loadMore paginate via cursor', () async {
    when(
      () => orders.listDispatches(
        status: 'delivered',
        limit: any(named: 'limit'),
        before: null,
      ),
    ).thenAnswer(
      (_) async => Ok<CourierDispatchPage>(
        CourierDispatchPage(orders: <Order>[_order(10)], nextCursor: 10),
      ),
    );
    when(
      () => orders.listDispatches(
        status: 'delivered',
        limit: any(named: 'limit'),
        before: 10,
      ),
    ).thenAnswer(
      (_) async => Ok<CourierDispatchPage>(
        CourierDispatchPage(orders: <Order>[_order(9)]),
      ),
    );

    final TrackingViewModel vm = await connected();
    await vm.setDispatchFilter('delivered');

    TrackingOnline online = vm.state as TrackingOnline;
    expect(online.dispatchStatusFilter, 'delivered');
    expect(online.recentDispatches.map((Order o) => o.id.value), <int>[10]);
    expect(online.nextDispatchCursor, 10);
    expect(online.hasMoreDispatches, isTrue);

    await vm.loadMoreDispatches();
    online = vm.state as TrackingOnline;
    expect(online.recentDispatches.map((Order o) => o.id.value), <int>[10, 9]);
    expect(online.nextDispatchCursor, isNull);
    expect(online.hasMoreDispatches, isFalse);
  });

  test('loadAccountProfile loads currentUser and driverProfile', () async {
    final TrackingViewModel vm = await connected();

    await vm.loadAccountProfile();

    final TrackingOnline online = vm.state as TrackingOnline;
    expect(online.accountUser?.email, 'courier@kinetix.test');
    expect(online.accountUser?.isTwoFactorEnabled, isTrue);
    expect(online.driverProfile?.vehiclePlate, 'B 1234 KIN');
    expect(online.loadingAccount, isFalse);
    expect(online.accountError, isNull);
  });

  test(
    'transient reconnecting after initial connect keeps TrackingOnline and tabs intact',
    () async {
      final TrackingViewModel vm = await connected();
      offlineQueueCtrl.add(2);
      await pump();

      statusCtrl.add(ConnectionStatus.reconnecting);
      await pump();

      expect(vm.state, isA<TrackingOnline>());
      final TrackingOnline online = vm.state as TrackingOnline;
      expect(online.connection, ConnectionStatus.reconnecting);
      expect(online.offlineQueuedCount, 2);
    },
  );

  test(
    'transient PermissionFailure during toggleDuty is ignored and a valid ping clears prior location errors',
    () async {
      final Completer<Result<DriverAvailability>> goOnDutyCompleter =
          new Completer<Result<DriverAvailability>>();
      when(() => duty.goOnDuty()).thenAnswer((_) => goOnDutyCompleter.future);

      final TrackingViewModel vm = await connected();
      final Future<void> toggling = vm.toggleDuty();
      await pump();

      // Re-entrant call while toggle is in flight is ignored.
      unawaited(vm.toggleDuty());
      problemCtrl.add(
        const PermissionFailure(reason: PermissionFailureReason.unavailable),
      );
      await pump();
      expect((vm.state as TrackingOnline).lastProblem, isNull);

      onDuty = true;
      goOnDutyCompleter.complete(
        const Ok<DriverAvailability>(DriverAvailability.online),
      );
      await toggling;
      verify(() => duty.goOnDuty()).called(1);
      expect((vm.state as TrackingOnline).lastProblem, isNull);

      // A genuine later location error is shown, then cleared on next live ping.
      problemCtrl.add(
        const PermissionFailure(reason: PermissionFailureReason.unavailable),
      );
      await pump();
      expect(
        (vm.state as TrackingOnline).lastProblem,
        isA<PermissionFailure>(),
      );

      pingCtrl.add(
        new TelemetryPing(
          latitude: -6.2,
          longitude: 106.8,
          recordedAt: DateTime.utc(2026, 12, 30),
        ),
      );
      await pump();
      expect((vm.state as TrackingOnline).lastProblem, isNull);
    },
  );

  test(
    'loads driver wallet on connect, refreshes workspace, and syncs 2FA status changes',
    () async {
      final TrackingViewModel vm = await connected();
      final TrackingOnline initial = vm.state as TrackingOnline;

      expect(initial.driverWallet?.availableMinor, 12500000);
      expect(initial.driverWallet?.pendingMinor, 1500000);

      await vm.refreshDutyWorkspace();
      verify(() => wallet.balance()).called(2);

      await vm.loadAccountProfile();
      expect(
        (vm.state as TrackingOnline).accountUser?.isTwoFactorEnabled,
        isTrue,
      );

      vm.openTwoFactorSettings();
      expect(router.stack.last, isA<TwoFactorSettingsRoute>());

      twoFactorCtrl.add(false);
      await pump();
      expect(
        (vm.state as TrackingOnline).accountUser?.isTwoFactorEnabled,
        isFalse,
      );
    },
  );
}
