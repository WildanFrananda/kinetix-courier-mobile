import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/auth/two_factor_setup.dart';

part '../../generated/dto/auth/two_factor_setup_response.freezed.dart';
part '../../generated/dto/auth/two_factor_setup_response.g.dart';

@freezed
abstract class TwoFactorSetupResponse with _$TwoFactorSetupResponse {
  const factory TwoFactorSetupResponse({
    required String twoFactorSecret,
    required String qrCodeUrl,
    required bool enabled,
  }) = _TwoFactorSetupResponse;

  const TwoFactorSetupResponse._();

  factory TwoFactorSetupResponse.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorSetupResponseFromJson(json);

  TwoFactorSetup toDomain() {
    return new TwoFactorSetup(secret: twoFactorSecret, qrCodeUrl: qrCodeUrl);
  }
}
