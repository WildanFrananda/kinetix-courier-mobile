import 'dart:async';

import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/dto/notification/verify_device_request.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/notification/incoming_call_wakeup.dart';
import 'package:kinetix_courier/models/notification/push_token_state.dart';
import 'package:kinetix_courier/models/notification/remote_push_message.dart';
import 'package:kinetix_courier/services/attestation/app_check_activation.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/notification/firebase_fcm_client.dart';
import 'package:kinetix_courier/services/notification/flutter_local_notification_service.dart';
import 'package:kinetix_courier/services/notification/notification_api.dart';
import 'package:kinetix_courier/services/notification/push_token_store.dart';

abstract final class PushBackgroundHandler {
  static const String deviceVerificationKind = 'DEVICE_VERIFICATION';

  @pragma('vm:entry-point')
  static Future<void> handle(RemoteMessage message) async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: AppCheckActivation.optionsFor(
            defaultTargetPlatform,
            AppConfig.firebaseDefines,
          ),
        );
      }
    } on Object catch (e) {
      AppLogger.debug('background firebase init skipped: $e');
    }

    final RemotePushMessage normalized = FirebaseFcmClient.fromFirebase(
      message,
    );
    final String? kind = normalized.data['kind']?.trim();

    if (kind == deviceVerificationKind) {
      await _handleBackgroundVerificationChallenge(normalized.data);

      return;
    }

    final IncomingCallWakeup? wakeup = IncomingCallWakeup.fromFcmData(
      normalized.data,
    );
    if (wakeup != null) {
      final FlutterLocalNotificationService local =
          new FlutterLocalNotificationService();
      try {
        if (wakeup.kind == CallWakeupKind.incoming) {
          await local.showIncomingCall(wakeup: wakeup);
        } else {
          await local.cancelIncomingCall(callId: wakeup.callId);
        }
      } finally {
        await local.dispose();
      }
    }
  }

  static Future<void> _handleBackgroundVerificationChallenge(
    Map<String, String> data,
  ) async {
    final String nonce = data['nonce']?.trim() ?? '';
    final String expiresAtIso = data['expires_at']?.trim() ?? '';
    if (nonce.isEmpty || expiresAtIso.isEmpty) {
      return;
    }

    final PushTokenStore store = new PushTokenStore();
    try {
      final PushTokenState existing = await store.read();
      if (nonce == existing.lastRejectedNonce) {
        return;
      }

      final PushTokenState buffered = existing.copyWith(
        pendingChallengeNonce: nonce,
        pendingChallengeExpiresAtIso: expiresAtIso,
      );
      await store.write(buffered);

      final TokenStore tokenStore = new TokenStore(
        const FlutterSecureStorage(),
      );
      final DriverSession? session = await tokenStore.read();
      final String? deviceToken =
          buffered.pendingVerificationToken ?? buffered.currentToken;
      if (session == null ||
          await tokenStore.accessExpired() ||
          deviceToken == null ||
          deviceToken.isEmpty) {
        return;
      }

      final Dio dio = new Dio(
        new BaseOptions(
          baseUrl: AppConfig.httpBase,
          connectTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          headers: const <String, String>{'Content-Type': 'application/json'},
        ),
      );
      final NotificationApi api = new NotificationApi(dio);
      await api.verifyDevice(
        'Bearer ${session.token}',
        new VerifyDeviceRequest(deviceToken: deviceToken, nonce: nonce),
      );

      await store.write(
        buffered.copyWith(
          currentToken: deviceToken,
          registeredToken: deviceToken,
          registeredPrincipalId: session.courierPrincipalId?.value,
          pendingVerificationToken: null,
          pendingVerificationPrincipalId: null,
          pendingVerificationExpiresAtIso: null,
          pendingChallengeNonce: null,
          pendingChallengeExpiresAtIso: null,
          retryAfterEpochSeconds: null,
        ),
      );
    } on Object catch (e) {
      AppLogger.debug('background device verification deferred to resume: $e');
    } finally {
      await store.dispose();
    }
  }
}
