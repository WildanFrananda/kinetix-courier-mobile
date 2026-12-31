import 'package:kinetix_courier/models/notification/incoming_call_wakeup.dart';
import 'package:kinetix_courier/models/notification/push_notification_tap.dart';

abstract interface class LocalNotificationService {
  Stream<PushNotificationTap> get taps;

  Future<void> initialize();

  Future<void> showDispatchOrGeneral({
    required String title,
    required String body,
    required Map<String, String> data,
  });

  Future<void> showIncomingCall({required IncomingCallWakeup wakeup});

  Future<void> cancelIncomingCall({required String callId});

  Future<void> dispose();
}
