// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/auth/current_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CurrentUser _$CurrentUserFromJson(Map<String, dynamic> json) => _CurrentUser(
  principalId: const CourierPrincipalIdConverter().fromJson(
    json['principalId'] as String,
  ),
  userId: (json['userId'] as num).toInt(),
  email: json['email'] as String,
  role: json['role'] as String,
  isTwoFactorEnabled: json['isTwoFactorEnabled'] as bool,
  expiresAt: json['expiresAt'] == null
      ? null
      : DateTime.parse(json['expiresAt'] as String),
);

Map<String, dynamic> _$CurrentUserToJson(_CurrentUser instance) =>
    <String, dynamic>{
      'principalId': const CourierPrincipalIdConverter().toJson(
        instance.principalId,
      ),
      'userId': instance.userId,
      'email': instance.email,
      'role': instance.role,
      'isTwoFactorEnabled': instance.isTwoFactorEnabled,
      'expiresAt': instance.expiresAt?.toIso8601String(),
    };
