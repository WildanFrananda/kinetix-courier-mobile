part of 'failure.dart';

enum RefusedReason {
  checkCredentials,
  wrongPassword,
  wrongTwoFactorCode,
  twoFactorCodeReused,
  twoFactorAlreadyEnabled,
  twoFactorNotEnabled,
  twoFactorSetupRequired,
  invalidTwoFactorCodeFormat,
  checkRegistrationDetails,
  emailAlreadyExists,
  invalidDispatchFilter,
  tooManyAttempts,
  notificationDeviceRejected,
  notificationVerificationFailed,
  notificationRateLimited,
  chatConversationNotFound,
  chatUnknownPrincipal,
  chatConversationWithSelf,
  chatRateLimited,
  chatCommandRefused,
  generic,
}

@immutable
class RefusedFailure extends Failure {
  const RefusedFailure({this.reason = RefusedReason.generic, this.errorCode});

  final RefusedReason reason;
  final String? errorCode;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is RefusedFailure &&
            other.reason == reason &&
            other.errorCode == errorCode);
  }

  @override
  int get hashCode => Object.hash(reason, errorCode);
}
