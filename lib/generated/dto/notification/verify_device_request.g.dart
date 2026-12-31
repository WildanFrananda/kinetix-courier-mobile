// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/notification/verify_device_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VerifyDeviceRequest _$VerifyDeviceRequestFromJson(Map<String, dynamic> json) =>
    _VerifyDeviceRequest(
      deviceToken: json['device_token'] as String,
      nonce: json['nonce'] as String,
    );

Map<String, dynamic> _$VerifyDeviceRequestToJson(
  _VerifyDeviceRequest instance,
) => <String, dynamic>{
  'device_token': instance.deviceToken,
  'nonce': instance.nonce,
};
