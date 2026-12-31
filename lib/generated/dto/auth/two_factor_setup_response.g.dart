// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/auth/two_factor_setup_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorSetupResponse _$TwoFactorSetupResponseFromJson(
  Map<String, dynamic> json,
) => _TwoFactorSetupResponse(
  twoFactorSecret: json['twoFactorSecret'] as String,
  qrCodeUrl: json['qrCodeUrl'] as String,
  enabled: json['enabled'] as bool,
);

Map<String, dynamic> _$TwoFactorSetupResponseToJson(
  _TwoFactorSetupResponse instance,
) => <String, dynamic>{
  'twoFactorSecret': instance.twoFactorSecret,
  'qrCodeUrl': instance.qrCodeUrl,
  'enabled': instance.enabled,
};
