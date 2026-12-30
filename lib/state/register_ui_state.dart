import 'package:flutter/foundation.dart';

@immutable
sealed class RegisterUiState {
  const RegisterUiState();
}

@immutable
class RegisterEditing extends RegisterUiState {
  const RegisterEditing({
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
        (other is RegisterEditing &&
            other.submitting == submitting &&
            other.botChallengeUri == botChallengeUri &&
            other.error == error);
  }

  @override
  int get hashCode => Object.hash(submitting, botChallengeUri, error);
}

@immutable
class RegisterSubmitted extends RegisterUiState {
  const RegisterSubmitted(this.message);

  final String message;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is RegisterSubmitted && other.message == message);
  }

  @override
  int get hashCode => message.hashCode;
}
