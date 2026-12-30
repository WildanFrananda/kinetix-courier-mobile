import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/auth/authenticated_account.dart';

part '../../generated/dto/auth/courier_registration_response.freezed.dart';
part '../../generated/dto/auth/courier_registration_response.g.dart';

@freezed
abstract class CourierRegistrationResponse with _$CourierRegistrationResponse {
  const factory CourierRegistrationResponse({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
    required String tokenType,
    required AuthenticatedAccount user,
    String? vehiclePlate,
    int? capacityKg,
  }) = _CourierRegistrationResponse;

  factory CourierRegistrationResponse.fromJson(Map<String, dynamic> json) =>
      _$CourierRegistrationResponseFromJson(json);
}
