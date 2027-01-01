import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';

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
  final Failure? error;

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
  const RegisterSubmitted();

  @override
  bool operator ==(Object other) => other is RegisterSubmitted;

  @override
  int get hashCode => runtimeType.hashCode;
}
