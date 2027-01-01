import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/notification/verify_device_request.freezed.dart';
part '../../generated/dto/notification/verify_device_request.g.dart';

@freezed
abstract class VerifyDeviceRequest with _$VerifyDeviceRequest {
  const factory VerifyDeviceRequest({
    @JsonKey(name: 'device_token') required String deviceToken,
    required String nonce,
  }) = _VerifyDeviceRequest;

  factory VerifyDeviceRequest.fromJson(Map<String, dynamic> json) =>
      _$VerifyDeviceRequestFromJson(json);
}
