part of 'failure.dart';

enum ValidationReason {
  emailAndPasswordRequired,
  passwordRequired,
  twoFactorCodeSixDigits,
  twoFactorCodeExpired,
  allFieldsRequired,
  invalidEmail,
  fullNameLength,
  invalidPhone,
  vehiclePlateTooLong,
  capacityOutOfRange,
  passwordTooShort,
  passwordTooLongBytes,
  chatMessageEmpty,
  chatMessageTooLong,
  chatMessageInvalidChars,
  chatConversationInvalid,
}

@immutable
class ValidationFailure extends Failure {
  const ValidationFailure(this.reason);

  final ValidationReason reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ValidationFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
