part of 'failure.dart';

enum UnreadableAnswerSource {
  generic,
  identity,
  identitySession,
  identityRegistration,
  fleet,
  dispatches,
  wallet,
  notifications,
  chat,
  seal,
}

@immutable
class UnreadableAnswerFailure extends Failure {
  const UnreadableAnswerFailure({this.source = UnreadableAnswerSource.generic});

  final UnreadableAnswerSource source;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UnreadableAnswerFailure && other.source == source);
  }

  @override
  int get hashCode => source.hashCode;
}
