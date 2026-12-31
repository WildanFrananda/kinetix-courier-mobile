import 'dart:convert';
import 'dart:io' show HttpStatus;

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';

@lazySingleton
class CommunicationErrorClassifier {
  const CommunicationErrorClassifier();

  Failure classifyDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout ||
          DioExceptionType.transformTimeout:
        return const TimeoutFailure();
      case DioExceptionType.connectionError ||
          DioExceptionType.badCertificate ||
          DioExceptionType.cancel ||
          DioExceptionType.unknown:
        return const NetworkFailure();
      case DioExceptionType.badResponse:
        final Response<dynamic>? response = exception.response;
        final int statusCode = response?.statusCode ?? 0;
        final String? rawCode = _extractErrorCode(response?.data);

        return classifyHttpError(statusCode: statusCode, rawErrorCode: rawCode);
    }
  }

  Failure classifyHttpError({required int statusCode, String? rawErrorCode}) {
    final Failure? byCode = _classifyCode(rawErrorCode);
    if (byCode != null) {
      return byCode;
    }

    if (statusCode == HttpStatus.unauthorized) {
      return const AuthFailure();
    }

    if (statusCode == HttpStatus.forbidden) {
      return const RefusedFailure(
        reason: RefusedReason.chatConversationNotFound,
        errorCode: 'CHAT_FORBIDDEN',
      );
    }

    if (statusCode == HttpStatus.notFound) {
      return const RefusedFailure(
        reason: RefusedReason.chatConversationNotFound,
        errorCode: 'CHAT_CONVERSATION_NOT_FOUND',
      );
    }

    if (statusCode == HttpStatus.tooManyRequests) {
      return const RefusedFailure(
        reason: RefusedReason.chatRateLimited,
        errorCode: 'CHAT_RATE_LIMITED',
      );
    }

    if (statusCode >= HttpStatus.internalServerError) {
      return const ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.chat,
      );
    }

    return const RefusedFailure(
      reason: RefusedReason.chatCommandRefused,
      errorCode: 'CHAT_COMMAND_REFUSED',
    );
  }

  Failure classifyCommandError(String? rawErrorCode) {
    return _classifyCode(rawErrorCode) ??
        const RefusedFailure(
          reason: RefusedReason.chatCommandRefused,
          errorCode: 'CHAT_COMMAND_REFUSED',
        );
  }

  Failure? _classifyCode(String? rawErrorCode) {
    final String normalized = rawErrorCode?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) {
      return null;
    }

    return switch (normalized) {
      'malformed_input' => const ValidationFailure(
        ValidationReason.chatConversationInvalid,
      ),
      'conversation_with_self' => const RefusedFailure(
        reason: RefusedReason.chatConversationWithSelf,
        errorCode: 'CHAT_CONVERSATION_WITH_SELF',
      ),
      'not_authenticated' => const AuthFailure(),
      'conversation_not_found' ||
      'not_a_participant' ||
      'message_not_found' => const RefusedFailure(
        reason: RefusedReason.chatConversationNotFound,
        errorCode: 'CHAT_CONVERSATION_NOT_FOUND',
      ),
      'unknown_principal' => const RefusedFailure(
        reason: RefusedReason.chatUnknownPrincipal,
        errorCode: 'CHAT_UNKNOWN_PRINCIPAL',
      ),
      'rate_limited' => const RefusedFailure(
        reason: RefusedReason.chatRateLimited,
        errorCode: 'CHAT_RATE_LIMITED',
      ),
      'corrupt_record' || 'dependency_unavailable' =>
        const ServiceUnavailableFailure(reason: ServiceUnavailableReason.chat),
      _ => null,
    };
  }

  String? _extractErrorCode(Object? data) {
    if (data is Map<dynamic, dynamic>) {
      final Object? error = data['error'] ?? data['code'];
      if (error is String && error.trim().isNotEmpty) {
        return error.trim();
      }
      if (error is Map<dynamic, dynamic>) {
        final Object? nested = error['code'] ?? error['error'];
        if (nested is String && nested.trim().isNotEmpty) {
          return nested.trim();
        }
      }
    } else if (data is String && data.trim().isNotEmpty) {
      try {
        final Object? decoded = jsonDecode(data);
        if (decoded is Map<dynamic, dynamic>) {
          return _extractErrorCode(decoded);
        }
      } on FormatException {
        return null;
      }
    }

    return null;
  }
}
