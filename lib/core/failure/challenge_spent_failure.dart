part of 'failure.dart';

enum ChallengeSpentReason { spent, exhausted }

@immutable
class ChallengeSpentFailure extends Failure {
  const ChallengeSpentFailure({this.reason = ChallengeSpentReason.spent});

  final ChallengeSpentReason reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChallengeSpentFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
