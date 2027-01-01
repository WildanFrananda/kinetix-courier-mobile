part of 'failure.dart';

@immutable
class RegistrationIncompleteFailure extends Failure {
  const RegistrationIncompleteFailure();

  @override
  bool operator ==(Object other) => other is RegistrationIncompleteFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
