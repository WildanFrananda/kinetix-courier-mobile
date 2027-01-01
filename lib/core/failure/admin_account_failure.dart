part of 'failure.dart';

@immutable
class AdminAccountFailure extends Failure {
  const AdminAccountFailure();

  @override
  bool operator ==(Object other) => other is AdminAccountFailure;

  @override
  int get hashCode => runtimeType.hashCode;
}
