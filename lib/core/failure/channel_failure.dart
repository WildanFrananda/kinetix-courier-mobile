part of 'failure.dart';

@immutable
class ChannelFailure extends Failure {
  const ChannelFailure(this.reason);

  final String reason;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ChannelFailure && other.reason == reason);
  }

  @override
  int get hashCode => reason.hashCode;
}
