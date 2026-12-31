// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/auth/two_factor_disable_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TwoFactorDisableRequest _$TwoFactorDisableRequestFromJson(
  Map<String, dynamic> json,
) => _TwoFactorDisableRequest(
  code: json['code'] as String,
  password: json['password'] as String,
);

Map<String, dynamic> _$TwoFactorDisableRequestToJson(
  _TwoFactorDisableRequest instance,
) => <String, dynamic>{'code': instance.code, 'password': instance.password};
