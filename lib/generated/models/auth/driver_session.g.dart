// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/auth/driver_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DriverSession _$DriverSessionFromJson(Map<String, dynamic> json) =>
    _DriverSession(
      courierPrincipalId: _$JsonConverterFromJson<String, CourierPrincipalId>(
        json['courier_principal_id'],
        const CourierPrincipalIdConverter().fromJson,
      ),
      token: json['token'] as String,
      refreshToken: json['refresh_token'] as String,
    );

Map<String, dynamic> _$DriverSessionToJson(_DriverSession instance) =>
    <String, dynamic>{
      'courier_principal_id': _$JsonConverterToJson<String, CourierPrincipalId>(
        instance.courierPrincipalId,
        const CourierPrincipalIdConverter().toJson,
      ),
      'token': instance.token,
      'refresh_token': instance.refreshToken,
    };

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
