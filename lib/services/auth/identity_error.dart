import 'dart:convert';
import 'dart:io' show HttpHeaders, HttpStatus;

import 'package:dio/dio.dart';
import 'package:kinetix_courier/core/failure/bot_challenge_reason.dart';
import 'package:kinetix_courier/core/failure/failure.dart';

abstract final class IdentityError {
  static const String proofRequired = 'CLIENT_PROOF_REQUIRED';
  static const String proofInvalid = 'CLIENT_PROOF_INVALID';
  static const String proofUnavailable = 'CLIENT_PROOF_UNAVAILABLE';
  static const String botChallengeRequired = 'BOT_CHALLENGE_REQUIRED';
  static const String botChallengeFailed = 'BOT_CHALLENGE_FAILED';
  static const String botChallengeUnavailable = 'BOT_CHALLENGE_UNAVAILABLE';
  static const String clientMismatch = 'CLIENT_MISMATCH';
  static const String unknownClient = 'UNKNOWN_CLIENT';
  static const String clientRequired = 'CLIENT_REQUIRED';
  static const String upgradeRequired = 'UPGRADE_REQUIRED';
  static const String signInDelayed = 'SIGN_IN_DELAYED';
  static const String wrongPasswordError = 'WRONG_PASSWORD';
  static const String passwordRequiredError = 'PASSWORD_REQUIRED';
  static const String wrongCodeError = 'WRONG_CODE';
  static const String challengeSpentError = 'CHALLENGE_SPENT';
  static const String challengeExhaustedError = 'CHALLENGE_EXHAUSTED';
  static const String challengeInvalidError = 'CHALLENGE_INVALID';
  static const String wrongCodeMessage = 'That code is not valid';
  static const String codeReusedMessage =
      'That code has already been used; wait for the next one';
  static const String exhaustedChallengeMessage =
      'This challenge allows no more attempts; sign in again';

  static Map<dynamic, dynamic>? _bodyOf(Response<dynamic>? response) {
    final Object? body = response?.data;
    if (body is Map<dynamic, dynamic>) {
      return body;
    }

    if (body is String) {
      final String trimmed = body.trim();
      if (trimmed.isEmpty) {
        return null;
      }

      try {
        final Object? decoded = jsonDecode(trimmed);
        return decoded is Map<dynamic, dynamic> ? decoded : null;
      } on Object {
        return null;
      }
    }

    return null;
  }

  static String? codeOf(Response<dynamic>? response) {
    final Map<dynamic, dynamic>? body = _bodyOf(response);
    if (body == null) {
      return null;
    }

    final Object? code = body['error'];

    return code is String ? code : null;
  }

  static bool refusesProof(Response<dynamic>? response) {
    final String? code = codeOf(response);

    return response?.statusCode == HttpStatus.unauthorized &&
        (code == proofRequired || code == proofInvalid);
  }

  static bool mismatchedClient(Response<dynamic>? response) {
    return response?.statusCode == HttpStatus.unauthorized &&
        codeOf(response) == clientMismatch;
  }

  static bool outdatedClient(Response<dynamic>? response) {
    final String? code = codeOf(response);

    if (response?.statusCode == HttpStatus.upgradeRequired &&
        code == upgradeRequired) {
      return true;
    }

    return response?.statusCode == HttpStatus.badRequest &&
        (code == unknownClient || code == clientRequired);
  }

  static AppUpdateRequiredFailure updateFailureOf(Response<dynamic>? response) {
    return new AppUpdateRequiredFailure(
      minimumVersion: minimumVersionOf(response),
      storeUrl: storeUrlOf(response),
    );
  }

  static String? minimumVersionOf(Response<dynamic>? response) {
    final Map<dynamic, dynamic>? body = _bodyOf(response);
    if (body == null) {
      return null;
    }

    final Object? version = body['minimumVersion'];

    return version is String && version.trim().isNotEmpty
        ? version.trim()
        : null;
  }

  static String? storeUrlOf(Response<dynamic>? response) {
    final Map<dynamic, dynamic>? body = _bodyOf(response);
    if (body == null) {
      return null;
    }

    final Object? raw = body['storeUrl'];
    if (raw is! String) {
      return null;
    }

    final Uri? uri = Uri.tryParse(raw.trim());
    if (uri == null ||
        uri.scheme.toLowerCase() != 'https' ||
        uri.host.isEmpty) {
      return null;
    }

    return uri.toString();
  }

  static bool proofUnverifiable(Response<dynamic>? response) {
    return response?.statusCode == HttpStatus.serviceUnavailable &&
        codeOf(response) == proofUnavailable;
  }

  static BotChallengeReason? botChallengeReasonOf(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.forbidden) {
      return null;
    }

    return switch (codeOf(response)) {
      botChallengeRequired => BotChallengeReason.required,
      botChallengeFailed => BotChallengeReason.failed,
      _ => null,
    };
  }

  static bool isBotChallengeUnavailable(Response<dynamic>? response) {
    return response?.statusCode == HttpStatus.serviceUnavailable &&
        codeOf(response) == botChallengeUnavailable;
  }

  static String? botChallengeUrlOf(Response<dynamic>? response) {
    final Map<dynamic, dynamic>? body = _bodyOf(response);
    if (body == null) {
      return null;
    }

    final Object? url = body['challengeUrl'];
    return url is String && url.trim().isNotEmpty ? url.trim() : null;
  }

  static Duration? delayOf(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.tooManyRequests) {
      return null;
    }

    final Map<dynamic, dynamic>? body = _bodyOf(response);
    if (codeOf(response) == signInDelayed && body != null) {
      final Object? stated = body['retryAfterSeconds'];
      if (stated is num && stated > 0) {
        return new Duration(seconds: stated.ceil());
      }
    }

    final String? header = response
        ?.headers[HttpHeaders.retryAfterHeader]
        ?.firstOrNull
        ?.trim();
    final int? seconds = header == null ? null : int.tryParse(header);

    return seconds != null && seconds > 0
        ? new Duration(seconds: seconds)
        : null;
  }

  static bool wrongCode(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.unauthorized) {
      return false;
    }

    final String? code = codeOf(response);
    if (code == wrongCodeError) {
      return true;
    }

    if (code == challengeExhaustedError ||
        code == challengeSpentError ||
        code == challengeInvalidError) {
      return false;
    }

    return _messageOf(response) == wrongCodeMessage;
  }

  static bool challengeExhausted(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.unauthorized) {
      return false;
    }

    final String? code = codeOf(response);
    if (code == challengeExhaustedError) {
      return true;
    }

    if (code == wrongCodeError ||
        code == challengeSpentError ||
        code == challengeInvalidError) {
      return false;
    }

    return _messageOf(response) == exhaustedChallengeMessage;
  }

  static bool challengeSpent(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.unauthorized) {
      return false;
    }

    final String? code = codeOf(response);

    return code == challengeSpentError || code == challengeInvalidError;
  }

  static bool wrongPassword(Response<dynamic>? response) {
    return response?.statusCode == HttpStatus.unauthorized &&
        codeOf(response) == wrongPasswordError;
  }

  static bool unprocessableWrongCode(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.unprocessableEntity) {
      return false;
    }

    final String? code = codeOf(response);
    if (code == wrongCodeError) {
      return true;
    }

    final String? message = _messageOf(response);

    return message == wrongCodeMessage;
  }

  static bool unprocessableCodeReused(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.unprocessableEntity) {
      return false;
    }

    final String? message = _messageOf(response)?.toLowerCase();

    return message != null && message.contains('already been used');
  }

  static bool alreadyTwoFactorEnabled(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.conflict) {
      return false;
    }

    final String? message = _messageOf(response)?.toLowerCase();

    return message != null && message.contains('already enabled');
  }

  static bool twoFactorNotEnabled(Response<dynamic>? response) {
    if (response?.statusCode != HttpStatus.conflict) {
      return false;
    }

    final String? message = _messageOf(response)?.toLowerCase();

    return message != null && message.contains('not enabled');
  }

  static String? _messageOf(Response<dynamic>? response) {
    final Map<dynamic, dynamic>? body = _bodyOf(response);
    if (body == null) {
      return null;
    }

    final Object? message = body['message'];

    return message is String ? message : null;
  }
}
