import 'package:kinetix_courier/core/result/result.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/notification/incoming_call_wakeup.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_device_snapshot.dart';
import 'package:kinetix_courier/models/notification/push_notification_tap.dart';

abstract interface class PushNotificationRepository {
  PushDeviceSnapshot get currentSnapshot;

  Stream<PushDeviceSnapshot> get snapshots;

  Stream<PushNotificationTap> get taps;

  Stream<IncomingCallWakeup> get incomingCalls;

  String get platformWireName;

  Future<void> start();

  Future<void> onAppResumed();

  Future<PushDeviceSnapshot> refreshLocalSnapshot();

  Future<Result<PushDeviceSnapshot>> registerDeviceIfNeeded({
    bool force = false,
  });

  Future<Result<PushDeviceSnapshot>> handleVerificationChallenge({
    required String nonce,
    required String expiresAtIso,
  });

  Future<void> forgetCurrentDevice(DriverSession session);

  Future<NotificationPermissionStatus> checkPermission();

  Future<NotificationPermissionStatus> requestPermission();

  Future<bool> openSystemNotificationSettings();

  Future<void> dispose();
}
