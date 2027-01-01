import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/common/courier_principal_id_converter.dart';
import 'package:kinetix_courier/models/common/ids.dart';

part '../../generated/models/auth/driver_profile.freezed.dart';
part '../../generated/models/auth/driver_profile.g.dart';

@freezed
abstract class DriverProfile with _$DriverProfile {
  const factory DriverProfile({
    @JsonKey(name: 'courier_principal_id')
    @CourierPrincipalIdConverter()
    required CourierPrincipalId courierPrincipalId,
    @JsonKey(name: 'vehicle_plate') required String vehiclePlate,
    @JsonKey(name: 'capacity_kg') required int capacityKg,
    required String status,
    required bool active,
  }) = _DriverProfile;

  factory DriverProfile.fromJson(Map<String, dynamic> json) =>
      _$DriverProfileFromJson(json);
}
