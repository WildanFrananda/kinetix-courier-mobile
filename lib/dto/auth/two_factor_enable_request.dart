import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/auth/two_factor_enable_request.freezed.dart';
part '../../generated/dto/auth/two_factor_enable_request.g.dart';

@freezed
abstract class TwoFactorEnableRequest with _$TwoFactorEnableRequest {
  const factory TwoFactorEnableRequest({
    required String code,
    required String password,
  }) = _TwoFactorEnableRequest;

  factory TwoFactorEnableRequest.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorEnableRequestFromJson(json);
}
