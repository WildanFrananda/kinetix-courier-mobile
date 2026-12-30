import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';

@immutable
sealed class ApprovalCheckState {
  const ApprovalCheckState();
}

@immutable
class ApprovalWaiting extends ApprovalCheckState {
  const ApprovalWaiting();

  @override
  bool operator ==(Object other) => other is ApprovalWaiting;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class ApprovalChecking extends ApprovalCheckState {
  const ApprovalChecking();

  @override
  bool operator ==(Object other) => other is ApprovalChecking;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class ApprovalStillPending extends ApprovalCheckState {
  const ApprovalStillPending();

  @override
  bool operator ==(Object other) => other is ApprovalStillPending;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class ApprovalCheckFailed extends ApprovalCheckState {
  const ApprovalCheckFailed(this.failure);

  final Failure failure;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ApprovalCheckFailed && other.failure == failure);
  }

  @override
  int get hashCode => failure.hashCode;
}
