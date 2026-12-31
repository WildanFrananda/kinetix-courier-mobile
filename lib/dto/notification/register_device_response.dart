import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/notification/register_device_response.freezed.dart';
part '../../generated/dto/notification/register_device_response.g.dart';

@freezed
abstract class RegisterDeviceResponse with _$RegisterDeviceResponse {
  const factory RegisterDeviceResponse({
    required bool registered,
    @JsonKey(name: 'already_registered') bool? alreadyRegistered,
    String? state,
    @JsonKey(name: 'expires_at') String? expiresAt,
  }) = _RegisterDeviceResponse;

  factory RegisterDeviceResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterDeviceResponseFromJson(json);
}
