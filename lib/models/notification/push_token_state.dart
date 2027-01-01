import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/models/notification/push_token_state.freezed.dart';
part '../../generated/models/notification/push_token_state.g.dart';

@freezed
abstract class PushTokenState with _$PushTokenState {
  const factory PushTokenState({
    String? currentToken,
    String? registeredToken,
    String? registeredPrincipalId,
    String? pendingVerificationToken,
    String? pendingVerificationPrincipalId,
    String? pendingVerificationExpiresAtIso,
    String? pendingChallengeNonce,
    String? pendingChallengeExpiresAtIso,
    String? lastRejectedNonce,
    String? pendingForgetToken,
    String? pendingForgetPrincipalId,
    int? retryAfterEpochSeconds,
    @Default(false) bool permissionRequestedOnce,
  }) = _PushTokenState;

  factory PushTokenState.fromJson(Map<String, dynamic> json) =>
      _$PushTokenStateFromJson(json);
}
