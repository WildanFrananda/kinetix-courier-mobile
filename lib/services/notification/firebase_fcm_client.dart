import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/notification/remote_push_message.dart';
import 'package:kinetix_courier/services/notification/fcm_client.dart';

@LazySingleton(as: FcmClient)
class FirebaseFcmClient implements FcmClient {
  FirebaseFcmClient();

  FirebaseMessaging? get _messaging =>
      Firebase.apps.isEmpty ? null : FirebaseMessaging.instance;

  @override
  String get platformWireName =>
      defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS
      ? 'IOS'
      : 'ANDROID';

  @override
  Future<String?> fetchToken() async {
    final FirebaseMessaging? messaging = _messaging;
    if (messaging == null) {
      return null;
    }

    try {
      final String? token = await messaging.getToken();
      final String trimmed = token?.trim() ?? '';

      return trimmed.isEmpty ? null : trimmed;
    } on Object catch (e) {
      AppLogger.debug('fcm token fetch failed: $e');

      return null;
    }
  }

  @override
  Future<String?> refreshToken() async {
    final FirebaseMessaging? messaging = _messaging;
    if (messaging == null) {
      return null;
    }

    try {
      await messaging.deleteToken();
      final String? token = await messaging.getToken();
      final String trimmed = token?.trim() ?? '';

      return trimmed.isEmpty ? null : trimmed;
    } on Object catch (e) {
      AppLogger.debug('fcm token refresh failed: $e');

      return null;
    }
  }

  @override
  Stream<String> get onTokenRefresh =>
      _messaging?.onTokenRefresh ?? const Stream<String>.empty();

  @override
  Stream<RemotePushMessage> get onForegroundMessage => Firebase.apps.isEmpty
      ? const Stream<RemotePushMessage>.empty()
      : FirebaseMessaging.onMessage.map(FirebaseFcmClient.fromFirebase);

  @override
  Stream<RemotePushMessage> get onMessageOpenedApp => Firebase.apps.isEmpty
      ? const Stream<RemotePushMessage>.empty()
      : FirebaseMessaging.onMessageOpenedApp.map(
          FirebaseFcmClient.fromFirebase,
        );

  @override
  Future<RemotePushMessage?> getInitialMessage() async {
    final FirebaseMessaging? messaging = _messaging;
    if (messaging == null) {
      return null;
    }

    try {
      final RemoteMessage? message = await messaging.getInitialMessage();
      if (message == null) {
        return null;
      }

      return FirebaseFcmClient.fromFirebase(message);
    } on Object catch (e) {
      AppLogger.debug('fcm initial message fetch failed: $e');

      return null;
    }
  }

  @override
  Future<void> configureForegroundPresentation() async {
    final FirebaseMessaging? messaging = _messaging;
    if (messaging == null) {
      return;
    }

    try {
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    } on Object catch (e) {
      AppLogger.debug('fcm foreground presentation setup skipped: $e');
    }
  }

  static RemotePushMessage fromFirebase(RemoteMessage message) {
    final Map<String, String> normalized = <String, String>{};
    for (final MapEntry<String, dynamic> entry in message.data.entries) {
      final Object? value = entry.value;
      if (value != null) {
        normalized[entry.key] = value.toString();
      }
    }

    return new RemotePushMessage(
      title: message.notification?.title,
      body: message.notification?.body,
      data: Map<String, String>.unmodifiable(normalized),
    );
  }
}
