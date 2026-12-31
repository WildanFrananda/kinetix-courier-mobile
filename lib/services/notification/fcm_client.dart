import 'package:kinetix_courier/models/notification/remote_push_message.dart';

abstract interface class FcmClient {
  String get platformWireName;

  Future<String?> fetchToken();

  Future<String?> refreshToken();

  Stream<String> get onTokenRefresh;

  Stream<RemotePushMessage> get onForegroundMessage;

  Stream<RemotePushMessage> get onMessageOpenedApp;

  Future<RemotePushMessage?> getInitialMessage();

  Future<void> configureForegroundPresentation();
}
