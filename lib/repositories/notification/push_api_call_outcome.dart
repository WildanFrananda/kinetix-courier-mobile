part of 'push_notification_repository_impl.dart';

class _ApiCallOutcome<T> {
  const _ApiCallOutcome.ok(T this.value)
    : failure = null,
      statusCode = null,
      errorCode = null,
      retryAfterSeconds = null;

  const _ApiCallOutcome.failure(
    Failure this.failure, {
    this.statusCode,
    this.errorCode,
    this.retryAfterSeconds,
  }) : value = null;

  final T? value;
  final Failure? failure;
  final int? statusCode;
  final String? errorCode;
  final int? retryAfterSeconds;
}
