import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/models/auth/two_factor_setup.freezed.dart';
part '../../generated/models/auth/two_factor_setup.g.dart';

@freezed
abstract class TwoFactorSetup with _$TwoFactorSetup {
  const factory TwoFactorSetup({
    required String secret,
    required String qrCodeUrl,
  }) = _TwoFactorSetup;

  factory TwoFactorSetup.fromJson(Map<String, dynamic> json) =>
      _$TwoFactorSetupFromJson(json);
}
