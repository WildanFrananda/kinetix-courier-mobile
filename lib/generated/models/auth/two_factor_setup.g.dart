// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/auth/two_factor_setup.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorSetup _$TwoFactorSetupFromJson(Map<String, dynamic> json) =>
    _TwoFactorSetup(
      secret: json['secret'] as String,
      qrCodeUrl: json['qrCodeUrl'] as String,
    );

Map<String, dynamic> _$TwoFactorSetupToJson(_TwoFactorSetup instance) =>
    <String, dynamic>{
      'secret': instance.secret,
      'qrCodeUrl': instance.qrCodeUrl,
    };
