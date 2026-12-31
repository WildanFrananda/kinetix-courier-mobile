import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/auth/two_factor_setup_request.freezed.dart';
part '../../generated/dto/auth/two_factor_setup_request.g.dart';

@freezed
abstract class TwoFactorSetupRequest with _$TwoFactorSetupRequest {
  const factory TwoFactorSetupRequest({required String password}) =
      _TwoFactorSetupRequest;

  factory TwoFactorSetupRequest.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorSetupRequestFromJson(json);
}
