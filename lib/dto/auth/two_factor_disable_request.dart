import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/auth/two_factor_disable_request.freezed.dart';
part '../../generated/dto/auth/two_factor_disable_request.g.dart';

@freezed
abstract class TwoFactorDisableRequest with _$TwoFactorDisableRequest {
  const factory TwoFactorDisableRequest({
    required String code,
    required String password,
  }) = _TwoFactorDisableRequest;

  factory TwoFactorDisableRequest.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorDisableRequestFromJson(json);
}
