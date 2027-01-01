// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/notification/register_device_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegisterDeviceRequest _$RegisterDeviceRequestFromJson(
  Map<String, dynamic> json,
) => _RegisterDeviceRequest(
  deviceToken: json['device_token'] as String,
  platform: json['platform'] as String,
);

Map<String, dynamic> _$RegisterDeviceRequestToJson(
  _RegisterDeviceRequest instance,
) => <String, dynamic>{
  'device_token': instance.deviceToken,
  'platform': instance.platform,
};
