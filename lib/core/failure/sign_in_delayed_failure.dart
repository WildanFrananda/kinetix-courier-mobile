part of 'failure.dart';

@immutable
class SignInDelayedFailure extends Failure {
  const SignInDelayedFailure(this.wait);

  final Duration wait;

  int get waitSeconds {
    final int milliseconds = wait.inMilliseconds;
    return milliseconds <= Duration.millisecondsPerSecond
        ? 1
        : (milliseconds + Duration.millisecondsPerSecond - 1) ~/
              Duration.millisecondsPerSecond;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is SignInDelayedFailure && other.wait == wait);
  }

  @override
  int get hashCode => wait.hashCode;
}
