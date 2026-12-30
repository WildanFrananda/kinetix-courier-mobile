import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:kinetix_courier/services/auth/driver_api.dart';
import 'package:kinetix_courier/services/auth/identity_error.dart';

class _Answer implements HttpClientAdapter {
  _Answer(this.status, this.body, this.headers);

  final int status;
  final Map<String, dynamic> body;
  final Map<String, List<String>> headers;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        ...headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Future<Response<dynamic>?> _refusal(
  int status,
  Map<String, dynamic> body, [
  Map<String, List<String>> headers = const <String, List<String>>{},
]) async {
  final DriverApi api = new DriverApi(
    new Dio(new BaseOptions(baseUrl: 'https://edge.test'))
      ..httpClientAdapter = new _Answer(status, body, headers),
  );

  try {
    await api.login('proof', const LoginRequest(email: 'e', password: 'p'));
  } on DioException catch (e) {
    return e.response;
  }

  return null;
}

void main() {
  test(
    "identity's SIGN_IN_DELAYED is read from the body it sends with Retry-After",
    () async {
      final Response<dynamic>? response = await _refusal(
        429,
        <String, dynamic>{
          'error': 'SIGN_IN_DELAYED',
          'message': 'Too many unsuccessful sign-in attempts for this account.',
          'retryAfterSeconds': 16,
          'traceId': 'trace-1',
        },
        <String, List<String>>{
          'Retry-After': <String>['16'],
        },
      );

      expect(IdentityError.delayOf(response), const Duration(seconds: 16));
    },
  );

  test('a 429 with Retry-After alone is read from the header', () async {
    final Response<dynamic>? response = await _refusal(
      429,
      <String, dynamic>{'statusCode': 429, 'message': 'Too Many Requests'},
      <String, List<String>>{
        'retry-after': <String>['42'],
      },
    );

    expect(IdentityError.delayOf(response), const Duration(seconds: 42));
  });

  test('a 429 that names no wait has none', () async {
    final Response<dynamic>? response = await _refusal(429, <String, dynamic>{
      'statusCode': 429,
      'message': 'Too Many Requests',
    });

    expect(IdentityError.delayOf(response), isNull);
  });

  test('only a 429 is a delay', () async {
    final Response<dynamic>? response = await _refusal(
      401,
      <String, dynamic>{'message': 'Invalid email or password credentials'},
      <String, List<String>>{
        'retry-after': <String>['5'],
      },
    );

    expect(IdentityError.delayOf(response), isNull);
  });

  test(
    'the exhausted challenge is told from a wrong code by its message alone',
    () async {
      final Response<dynamic>? exhausted =
          await _refusal(401, <String, dynamic>{
            'statusCode': 401,
            'message': 'This challenge allows no more attempts; sign in again',
            'error': 'Unauthorized',
            'traceId': 'trace-1',
          });
      final Response<dynamic>? wrong = await _refusal(401, <String, dynamic>{
        'statusCode': 401,
        'message': 'That code is not valid',
        'error': 'Unauthorized',
        'traceId': 'trace-2',
      });

      expect(IdentityError.challengeExhausted(exhausted), isTrue);
      expect(IdentityError.wrongCode(exhausted), isFalse);
      expect(IdentityError.wrongCode(wrong), isTrue);
      expect(IdentityError.challengeExhausted(wrong), isFalse);
    },
  );

  test('403 bot challenge and 503 unavailable codes are classified', () async {
    final Response<dynamic>? requiredResp =
        await _refusal(403, <String, dynamic>{
          'error': 'BOT_CHALLENGE_REQUIRED',
          'message': 'verify',
          'challengeUrl': '/api/v1/edge/turnstile/challenge',
        });
    final Response<dynamic>? failedResp = await _refusal(403, <String, dynamic>{
      'error': 'BOT_CHALLENGE_FAILED',
      'message': 'retry',
    });
    final Response<dynamic>? unavailableResp = await _refusal(
      503,
      <String, dynamic>{
        'error': 'BOT_CHALLENGE_UNAVAILABLE',
        'message': 'unavailable',
      },
    );

    expect(
      IdentityError.botChallengeReasonOf(requiredResp),
      BotChallengeReason.required,
    );
    expect(
      IdentityError.botChallengeUrlOf(requiredResp),
      '/api/v1/edge/turnstile/challenge',
    );
    expect(
      IdentityError.botChallengeReasonOf(failedResp),
      BotChallengeReason.failed,
    );
    expect(IdentityError.isBotChallengeUnavailable(unavailableResp), isTrue);
  });

  test(
    '426 UPGRADE_REQUIRED extracts minimumVersion and HTTPS storeUrl',
    () async {
      final Response<dynamic>? upgrade = await _refusal(426, <String, dynamic>{
        'error': 'UPGRADE_REQUIRED',
        'message': 'App version is too old',
        'minimumVersion': '2.0.0',
        'storeUrl':
            'https://play.google.com/store/apps/details?id=com.kinetix.courier',
      });

      expect(IdentityError.outdatedClient(upgrade), isTrue);
      final AppUpdateRequiredFailure failure = IdentityError.updateFailureOf(
        upgrade,
      );
      expect(failure.minimumVersion, '2.0.0');
      expect(
        failure.storeUrl,
        'https://play.google.com/store/apps/details?id=com.kinetix.courier',
      );
    },
  );

  test(
    'structured 2FA error codes are classified regardless of message copy',
    () async {
      final Response<dynamic>? wrong = await _refusal(401, <String, dynamic>{
        'error': 'WRONG_CODE',
        'message': 'Localized copy',
      });
      final Response<dynamic>? exhausted = await _refusal(
        401,
        <String, dynamic>{
          'error': 'CHALLENGE_EXHAUSTED',
          'message': 'Localized copy',
        },
      );
      final Response<dynamic>? spent = await _refusal(401, <String, dynamic>{
        'error': 'CHALLENGE_SPENT',
        'message': 'Localized copy',
      });

      expect(IdentityError.wrongCode(wrong), isTrue);
      expect(IdentityError.challengeExhausted(exhausted), isTrue);
      expect(IdentityError.challengeSpent(spent), isTrue);
    },
  );

  test(
    'parses JSON string error bodies so 401 proof errors are not misclassified',
    () {
      final Response<dynamic> stringProofRefusal = new Response<dynamic>(
        requestOptions: new RequestOptions(path: '/api/v1/auth/login'),
        statusCode: 401,
        data: jsonEncode(<String, dynamic>{
          'error': 'CLIENT_PROOF_INVALID',
          'message': 'Proof expired',
        }),
      );
      final Response<dynamic> stringChallenge = new Response<dynamic>(
        requestOptions: new RequestOptions(path: '/api/v1/auth/login'),
        statusCode: 403,
        data: jsonEncode(<String, dynamic>{
          'error': 'BOT_CHALLENGE_REQUIRED',
          'challengeUrl': '/api/v1/edge/turnstile/challenge',
        }),
      );

      expect(IdentityError.refusesProof(stringProofRefusal), isTrue);
      expect(
        IdentityError.botChallengeReasonOf(stringChallenge),
        BotChallengeReason.required,
      );
      expect(
        IdentityError.botChallengeUrlOf(stringChallenge),
        '/api/v1/edge/turnstile/challenge',
      );
    },
  );
}
