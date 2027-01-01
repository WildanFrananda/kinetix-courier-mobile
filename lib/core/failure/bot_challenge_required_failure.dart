part of 'failure.dart';

@immutable
class BotChallengeRequiredFailure extends Failure {
  const BotChallengeRequiredFailure(this.reason, {this.challengePath});

  final BotChallengeReason reason;
  final String? challengePath;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BotChallengeRequiredFailure &&
            other.reason == reason &&
            other.challengePath == challengePath);
  }

  @override
  int get hashCode => Object.hash(reason, challengePath);
}
