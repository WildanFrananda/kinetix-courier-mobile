// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/notification/push_token_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PushTokenState _$PushTokenStateFromJson(
  Map<String, dynamic> json,
) => _PushTokenState(
  currentToken: json['currentToken'] as String?,
  registeredToken: json['registeredToken'] as String?,
  registeredPrincipalId: json['registeredPrincipalId'] as String?,
  pendingVerificationToken: json['pendingVerificationToken'] as String?,
  pendingVerificationPrincipalId:
      json['pendingVerificationPrincipalId'] as String?,
  pendingVerificationExpiresAtIso:
      json['pendingVerificationExpiresAtIso'] as String?,
  pendingChallengeNonce: json['pendingChallengeNonce'] as String?,
  pendingChallengeExpiresAtIso: json['pendingChallengeExpiresAtIso'] as String?,
  lastRejectedNonce: json['lastRejectedNonce'] as String?,
  pendingForgetToken: json['pendingForgetToken'] as String?,
  pendingForgetPrincipalId: json['pendingForgetPrincipalId'] as String?,
  retryAfterEpochSeconds: (json['retryAfterEpochSeconds'] as num?)?.toInt(),
  permissionRequestedOnce: json['permissionRequestedOnce'] as bool? ?? false,
);

Map<String, dynamic> _$PushTokenStateToJson(
  _PushTokenState instance,
) => <String, dynamic>{
  'currentToken': instance.currentToken,
  'registeredToken': instance.registeredToken,
  'registeredPrincipalId': instance.registeredPrincipalId,
  'pendingVerificationToken': instance.pendingVerificationToken,
  'pendingVerificationPrincipalId': instance.pendingVerificationPrincipalId,
  'pendingVerificationExpiresAtIso': instance.pendingVerificationExpiresAtIso,
  'pendingChallengeNonce': instance.pendingChallengeNonce,
  'pendingChallengeExpiresAtIso': instance.pendingChallengeExpiresAtIso,
  'lastRejectedNonce': instance.lastRejectedNonce,
  'pendingForgetToken': instance.pendingForgetToken,
  'pendingForgetPrincipalId': instance.pendingForgetPrincipalId,
  'retryAfterEpochSeconds': instance.retryAfterEpochSeconds,
  'permissionRequestedOnce': instance.permissionRequestedOnce,
};
