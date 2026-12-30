part of 'failure.dart';

enum PermissionFailureReason {
  denied,
  deniedForever,
  serviceDisabled,
  unavailable,
}

@immutable
class PermissionFailure extends Failure {
  const PermissionFailure({this.reason = PermissionFailureReason.denied});

  final PermissionFailureReason reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is PermissionFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
