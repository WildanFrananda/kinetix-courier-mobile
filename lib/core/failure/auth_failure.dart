part of 'failure.dart';

enum AuthFailureReason {
  sessionExpired,
  invalidCredentials,
  fleetRefused,
  otherClient,
  untrustedClient,
  renewalLost,
}

@immutable
class AuthFailure extends Failure {
  const AuthFailure({this.reason = AuthFailureReason.sessionExpired});

  final AuthFailureReason reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AuthFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
