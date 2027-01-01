import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/common/courier_principal_id_converter.dart';
import 'package:kinetix_courier/models/common/ids.dart';

part '../../generated/models/auth/driver_session.freezed.dart';
part '../../generated/models/auth/driver_session.g.dart';

@freezed
abstract class DriverSession with _$DriverSession {
  const factory DriverSession({
    @JsonKey(name: 'courier_principal_id')
    @CourierPrincipalIdConverter()
    required CourierPrincipalId? courierPrincipalId,
    required String token,
    @JsonKey(name: 'refresh_token') required String refreshToken,
  }) = _DriverSession;

  factory DriverSession.fromJson(Map<String, dynamic> json) =>
      _$DriverSessionFromJson(json);
}
