import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/models/two_factor_challenge.dart';

@immutable
sealed class LoginUiState {
  const LoginUiState();
}

@immutable
class LoginCredentials extends LoginUiState {
  const LoginCredentials({
    this.submitting = false,
    this.botChallengeUri,
    this.error,
  });

  final bool submitting;
  final Uri? botChallengeUri;
  final String? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is LoginCredentials &&
            other.submitting == submitting &&
            other.botChallengeUri == botChallengeUri &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(submitting, botChallengeUri, error);
}

@immutable
class LoginTwoFactor extends LoginUiState {
  const LoginTwoFactor({
    required this.challenge,
    this.submitting = false,
    this.error,
  });

  final TwoFactorChallenge challenge;
  final bool submitting;
  final String? error;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is LoginTwoFactor &&
            other.challenge == challenge &&
            other.submitting == submitting &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(challenge, submitting, error);
}
