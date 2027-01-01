import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_device_snapshot.dart';

part '../../generated/state/notification/notification_settings_state.freezed.dart';

@freezed
abstract class NotificationSettingsState with _$NotificationSettingsState {
  const factory NotificationSettingsState({
    @Default(NotificationPermissionStatus.notRequested)
    NotificationPermissionStatus permissionStatus,
    @Default(PushDeviceSnapshot()) PushDeviceSnapshot registration,
    @Default(false) bool syncing,
    @Default(false) bool requestingPermission,
    @Default(false) bool syncSucceeded,
    Failure? syncError,
  }) = _NotificationSettingsState;
}
