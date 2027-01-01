import 'package:kinetix_courier/models/notification/notification_permission_status.dart';

abstract interface class NotificationPermissionService {
  Future<NotificationPermissionStatus> check({required bool requestedBefore});

  Future<NotificationPermissionStatus> request();

  Future<bool> openSystemSettings();
}
