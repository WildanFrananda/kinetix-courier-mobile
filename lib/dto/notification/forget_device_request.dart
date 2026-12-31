import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/notification/forget_device_request.freezed.dart';
part '../../generated/dto/notification/forget_device_request.g.dart';

@freezed
abstract class ForgetDeviceRequest with _$ForgetDeviceRequest {
  const factory ForgetDeviceRequest({
    @JsonKey(name: 'device_token') required String deviceToken,
  }) = _ForgetDeviceRequest;

  factory ForgetDeviceRequest.fromJson(Map<String, dynamic> json) =>
      _$ForgetDeviceRequestFromJson(json);
}
