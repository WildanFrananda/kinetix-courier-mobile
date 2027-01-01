import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/viewmodels/notification/notification_settings_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockPushRepo extends Mock implements PushNotificationRepository {}

void main() {
  late _MockPushRepo push;
  late StreamController<PushDeviceSnapshot> snapshotCtrl;

  setUp(() {
    push = new _MockPushRepo();
    snapshotCtrl = new StreamController<PushDeviceSnapshot>.broadcast();

    when(() => push.platformWireName).thenReturn('ANDROID');
    when(() => push.currentSnapshot).thenReturn(
      const PushDeviceSnapshot(
        status: PushRegistrationStatus.unregistered,
        currentToken: 'tok-1234567890-abcdef',
      ),
    );
    when(() => push.snapshots).thenAnswer((_) => snapshotCtrl.stream);
    when(
      () => push.checkPermission(),
    ).thenAnswer((_) async => NotificationPermissionStatus.notRequested);
    when(() => push.refreshLocalSnapshot()).thenAnswer(
      (_) async => const PushDeviceSnapshot(
        status: PushRegistrationStatus.unregistered,
        currentToken: 'tok-1234567890-abcdef',
      ),
    );
    when(
      () => push.openSystemNotificationSettings(),
    ).thenAnswer((_) async => true);
  });

  tearDown(() async {
    await snapshotCtrl.close();
  });

  test('loads initial permission and registration snapshot', () async {
    final NotificationSettingsViewModel vm = new NotificationSettingsViewModel(
      push,
    );
    addTearDown(vm.dispose);

    await Future<void>.delayed(Duration.zero);

    expect(
      vm.state.permissionStatus,
      NotificationPermissionStatus.notRequested,
    );
    expect(vm.state.registration.currentToken, 'tok-1234567890-abcdef');
    expect(vm.platformWireName, 'ANDROID');
  });

  test('requestPermission updates status when granted', () async {
    when(
      () => push.requestPermission(),
    ).thenAnswer((_) async => NotificationPermissionStatus.granted);

    final NotificationSettingsViewModel vm = new NotificationSettingsViewModel(
      push,
    );
    addTearDown(vm.dispose);
    await Future<void>.delayed(Duration.zero);

    await vm.requestPermission();

    expect(vm.state.permissionStatus, NotificationPermissionStatus.granted);
    expect(vm.state.requestingPermission, isFalse);
  });

  test('syncDeviceRegistration handles success and failure cleanly', () async {
    const PushDeviceSnapshot verified = PushDeviceSnapshot(
      status: PushRegistrationStatus.registered,
      currentToken: 'tok-1234567890-abcdef',
      registeredPrincipalId: 'courier-1',
    );
    when(
      () => push.registerDeviceIfNeeded(force: true),
    ).thenAnswer((_) async => const Ok<PushDeviceSnapshot>(verified));

    final NotificationSettingsViewModel vm = new NotificationSettingsViewModel(
      push,
    );
    addTearDown(vm.dispose);
    await Future<void>.delayed(Duration.zero);

    await vm.syncDeviceRegistration();

    expect(vm.state.syncing, isFalse);
    expect(vm.state.syncSucceeded, isTrue);
    expect(vm.state.syncError, isNull);
    expect(vm.state.registration, verified);

    when(() => push.registerDeviceIfNeeded(force: true)).thenAnswer(
      (_) async => const Err<PushDeviceSnapshot>(
        ServiceUnavailableFailure(
          reason: ServiceUnavailableReason.notifications,
        ),
      ),
    );

    await vm.syncDeviceRegistration();

    expect(vm.state.syncing, isFalse);
    expect(vm.state.syncSucceeded, isFalse);
    expect(
      vm.state.syncError,
      const ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.notifications,
      ),
    );
  });

  test('updates registration live from repository snapshot stream', () async {
    final NotificationSettingsViewModel vm = new NotificationSettingsViewModel(
      push,
    );
    addTearDown(vm.dispose);
    await Future<void>.delayed(Duration.zero);

    const PushDeviceSnapshot verifying = PushDeviceSnapshot(
      status: PushRegistrationStatus.verificationPending,
      currentToken: 'tok-1234567890-abcdef',
    );
    snapshotCtrl.add(verifying);
    await Future<void>.delayed(Duration.zero);

    expect(vm.state.registration, verifying);
  });
}
