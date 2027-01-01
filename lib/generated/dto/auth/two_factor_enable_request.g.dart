// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/auth/two_factor_enable_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorEnableRequest _$TwoFactorEnableRequestFromJson(
  Map<String, dynamic> json,
) => _TwoFactorEnableRequest(
  code: json['code'] as String,
  password: json['password'] as String,
);

Map<String, dynamic> _$TwoFactorEnableRequestToJson(
  _TwoFactorEnableRequest instance,
) => <String, dynamic>{'code': instance.code, 'password': instance.password};
