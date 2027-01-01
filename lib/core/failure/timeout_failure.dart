part of 'failure.dart';

@immutable
class TimeoutFailure extends Failure {
  const TimeoutFailure();

  @override
  bool operator ==(Object other) => other is TimeoutFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
