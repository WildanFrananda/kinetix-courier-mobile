part of 'failure.dart';

@immutable
class NetworkFailure extends Failure {
  const NetworkFailure();

  @override
  bool operator ==(Object other) => other is NetworkFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
