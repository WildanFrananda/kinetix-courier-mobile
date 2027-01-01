import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/notification/register_device_request.freezed.dart';
part '../../generated/dto/notification/register_device_request.g.dart';

@freezed
abstract class RegisterDeviceRequest with _$RegisterDeviceRequest {
  const factory RegisterDeviceRequest({
    @JsonKey(name: 'device_token') required String deviceToken,
    required String platform,
  }) = _RegisterDeviceRequest;

  factory RegisterDeviceRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterDeviceRequestFromJson(json);
}
