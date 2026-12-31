// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/notification/register_device_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RegisterDeviceResponse _$RegisterDeviceResponseFromJson(
  Map<String, dynamic> json,
) => _RegisterDeviceResponse(
  registered: json['registered'] as bool,
  alreadyRegistered: json['already_registered'] as bool?,
  state: json['state'] as String?,
  expiresAt: json['expires_at'] as String?,
);

Map<String, dynamic> _$RegisterDeviceResponseToJson(
  _RegisterDeviceResponse instance,
) => <String, dynamic>{
  'registered': instance.registered,
  'already_registered': instance.alreadyRegistered,
  'state': instance.state,
  'expires_at': instance.expiresAt,
};
