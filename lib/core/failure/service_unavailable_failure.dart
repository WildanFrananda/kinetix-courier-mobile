part of 'failure.dart';

enum ServiceUnavailableReason {
  generic,
  fleet,
  signIn,
  secondFactor,
  registration,
  dispatches,
  wallet,
  notifications,
  chat,
  noProof,
  proofUnverifiable,
}

@immutable
class ServiceUnavailableFailure extends Failure {
  const ServiceUnavailableFailure({
    this.reason = ServiceUnavailableReason.generic,
  });

  final ServiceUnavailableReason reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ServiceUnavailableFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
