import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/tracking/tracking_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/tracking/tracking_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockVm extends Mock implements TrackingViewModel {
  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  bool get hasListeners => false;
}

Order _activeOrder() => new Order(
  id: const OrderId(42),
  orderNumber: 'ORD-2026-0042',
  status: OrderStatus.assigned,
  weightKg: 2,
  pickup: const LatLng(latitude: -6.17, longitude: 106.82),
  dropoff: const LatLng(latitude: -6.22, longitude: 106.83),
  assignedAt: DateTime.utc(2026),
);

Future<void> _pump(WidgetTester tester, TrackingViewModel vm) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: KinetixTheme.light().copyWith(
        splashFactory: InkRipple.splashFactory,
      ),
      home: ChangeNotifierProvider<TrackingViewModel>.value(
        value: vm,
        child: const TrackingScreen(),
      ),
    ),
  );
}

void main() {
  late _MockVm vm;

  setUp(() {
    vm = new _MockVm();
    when(() => vm.logout()).thenAnswer((_) async {});
    when(() => vm.toggleDuty()).thenAnswer((_) async {});
    when(() => vm.openSettings()).thenAnswer((_) async {});
    when(() => vm.refreshDispatches()).thenAnswer((_) async {});
    when(
      () => vm.loadAccountProfile(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    when(() => vm.setDispatchFilter(any())).thenAnswer((_) async {});
    when(() => vm.loadMoreDispatches()).thenAnswer((_) async {});
  });

  testWidgets('connecting shows a Kinetix linear loader', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const TrackingConnecting());
    await _pump(tester, vm);
    expect(find.byType(KinetixLinearLoader), findsOneWidget);
  });

  testWidgets('online shows duty switch and toggles', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      const TrackingOnline(
        connection: ConnectionStatus.connected,
        onDuty: false,
      ),
    );
    await _pump(tester, vm);
    expect(find.byType(SwitchListTile), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    verify(() => vm.toggleDuty()).called(1);
  });

  testWidgets('going off duty while carrying active deliveries asks confirm', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      TrackingOnline(
        connection: ConnectionStatus.connected,
        onDuty: true,
        activeOrders: <Order>[_activeOrder()],
      ),
    );
    await _pump(tester, vm);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(find.text('Go off duty?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => vm.toggleDuty());

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Go off duty'));
    await tester.pumpAndSettle();
    verify(() => vm.toggleDuty()).called(1);
  });

  testWidgets('permission blocked shows settings button', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      const TrackingOnline(
        connection: ConnectionStatus.connected,
        onDuty: false,
        permissionBlocked: true,
      ),
    );
    await _pump(tester, vm);
    expect(find.text('Open settings to grant location'), findsOneWidget);
    await tester.tap(find.text('Open settings to grant location'));
    verify(() => vm.openSettings()).called(1);
  });

  testWidgets('logout action asks for confirmation before signing out', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      const TrackingOnline(
        connection: ConnectionStatus.connected,
        onDuty: false,
      ),
    );
    await _pump(tester, vm);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(find.text('Sign out?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => vm.logout());

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    verify(() => vm.logout()).called(1);
  });

  testWidgets('offline GPS queue count renders queued banner', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      const TrackingOnline(
        connection: ConnectionStatus.reconnecting,
        onDuty: true,
        offlineQueuedCount: 3,
      ),
    );
    await _pump(tester, vm);

    expect(
      find.text('3 GPS fixes queued offline · syncing automatically'),
      findsOneWidget,
    );
  });

  testWidgets('switching tabs opens History filter chips and Account profile', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(
      const TrackingOnline(
        connection: ConnectionStatus.connected,
        onDuty: true,
        accountUser: CurrentUser(
          principalId: CourierPrincipalId(
            '11111111-1111-4111-8111-111111111111',
          ),
          userId: 7,
          email: 'courier@kinetix.id',
          role: 'driver',
          isTwoFactorEnabled: true,
        ),
        driverProfile: DriverProfile(
          courierPrincipalId: CourierPrincipalId(
            '11111111-1111-4111-8111-111111111111',
          ),
          vehiclePlate: 'B 1234 KIN',
          capacityKg: 150,
          status: 'online',
          active: true,
        ),
      ),
    );
    await _pump(tester, vm);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Delivered'), findsOneWidget);
    await tester.tap(find.text('Delivered'));
    verify(() => vm.setDispatchFilter('delivered')).called(1);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    verify(() => vm.loadAccountProfile()).called(1);
    expect(find.text('courier@kinetix.id'), findsOneWidget);
    expect(find.text('B 1234 KIN'), findsOneWidget);
    expect(find.text('Enabled'), findsOneWidget);
  });
}
