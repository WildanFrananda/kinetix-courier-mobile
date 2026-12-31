import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/notification/push_registration_status.dart';

part '../../generated/models/notification/push_device_snapshot.freezed.dart';

@freezed
abstract class PushDeviceSnapshot with _$PushDeviceSnapshot {
  const factory PushDeviceSnapshot({
    @Default(PushRegistrationStatus.unregistered) PushRegistrationStatus status,
    String? currentToken,
    String? registeredPrincipalId,
    String? verificationExpiresAtIso,
    int? retryAfterEpochSeconds,
  }) = _PushDeviceSnapshot;
}
