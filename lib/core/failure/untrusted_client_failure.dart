part of 'failure.dart';

@immutable
class UntrustedClientFailure extends Failure {
  const UntrustedClientFailure();

  @override
  bool operator ==(Object other) => other is UntrustedClientFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
