part of 'failure.dart';

@immutable
class BotChallengeUnavailableFailure extends Failure {
  const BotChallengeUnavailableFailure();

  @override
  bool operator ==(Object other) => other is BotChallengeUnavailableFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
