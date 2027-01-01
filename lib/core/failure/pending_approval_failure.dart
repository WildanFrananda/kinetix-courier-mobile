part of 'failure.dart';

@immutable
class PendingApprovalFailure extends Failure {
  const PendingApprovalFailure();

  @override
  bool operator ==(Object other) => other is PendingApprovalFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
