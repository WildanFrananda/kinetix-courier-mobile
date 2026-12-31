import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/services/notification/notification_permission_service.dart';
import 'package:permission_handler/permission_handler.dart';

@LazySingleton(as: NotificationPermissionService)
class DeviceNotificationPermissionService
    implements NotificationPermissionService {
  @override
  Future<NotificationPermissionStatus> check({
    required bool requestedBefore,
  }) async {
    try {
      final PermissionStatus status = await Permission.notification.status;

      return _mapStatus(status, requestedBefore: requestedBefore);
    } on Object catch (e) {
      AppLogger.debug('notification permission check failed: $e');

      return NotificationPermissionStatus.notRequested;
    }
  }

  @override
  Future<NotificationPermissionStatus> request() async {
    try {
      final PermissionStatus status = await Permission.notification.request();

      return _mapStatus(status, requestedBefore: true);
    } on Object catch (e) {
      AppLogger.debug('notification permission request failed: $e');

      return NotificationPermissionStatus.deniedCanAsk;
    }
  }

  @override
  Future<bool> openSystemSettings() async {
    try {
      return await openAppSettings();
    } on Object catch (e) {
      AppLogger.debug('open notification settings failed: $e');

      return false;
    }
  }

  NotificationPermissionStatus _mapStatus(
    PermissionStatus status, {
    required bool requestedBefore,
  }) {
    if (status.isGranted || status.isProvisional) {
      return NotificationPermissionStatus.granted;
    }

    if (status.isPermanentlyDenied || status.isRestricted) {
      return NotificationPermissionStatus.permanentlyDenied;
    }

    return requestedBefore
        ? NotificationPermissionStatus.deniedCanAsk
        : NotificationPermissionStatus.notRequested;
  }
}
