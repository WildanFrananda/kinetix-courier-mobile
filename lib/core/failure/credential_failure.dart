part of 'failure.dart';

@immutable
class CredentialFailure extends Failure {
  const CredentialFailure(this.reason);

  final String reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CredentialFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
