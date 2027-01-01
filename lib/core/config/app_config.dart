import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:kinetix_courier/core/config/dev_env.dart';
import 'package:kinetix_courier/core/config/prod_env.dart';

abstract final class AppConfig {
  static String get httpBase =>
      kReleaseMode ? ProdEnv.httpBase : DevEnv.httpBase;

  static String get wsBase => kReleaseMode ? ProdEnv.wsBase : DevEnv.wsBase;

  static String get mqttBase =>
      kReleaseMode ? ProdEnv.mqttBase : DevEnv.mqttBase;

  static String get appCheckProvider =>
      kReleaseMode ? ProdEnv.appCheckProvider : DevEnv.appCheckProvider;

  static String get firebaseProjectId =>
      kReleaseMode ? ProdEnv.firebaseProjectId : DevEnv.firebaseProjectId;

  static String get firebaseMessagingSenderId => kReleaseMode
      ? ProdEnv.firebaseMessagingSenderId
      : DevEnv.firebaseMessagingSenderId;

  static String get firebaseApiKeyAndroid => kReleaseMode
      ? ProdEnv.firebaseApiKeyAndroid
      : DevEnv.firebaseApiKeyAndroid;

  static String get firebaseAppIdAndroid =>
      kReleaseMode ? ProdEnv.firebaseAppIdAndroid : DevEnv.firebaseAppIdAndroid;

  static String get firebaseApiKeyIos =>
      kReleaseMode ? ProdEnv.firebaseApiKeyIos : DevEnv.firebaseApiKeyIos;

  static String get firebaseAppIdIos =>
      kReleaseMode ? ProdEnv.firebaseAppIdIos : DevEnv.firebaseAppIdIos;

  static Map<String, String> get firebaseDefines => <String, String>{
    'FIREBASE_PROJECT_ID': firebaseProjectId,
    'FIREBASE_MESSAGING_SENDER_ID': firebaseMessagingSenderId,
    'FIREBASE_API_KEY_ANDROID': firebaseApiKeyAndroid,
    'FIREBASE_APP_ID_ANDROID': firebaseAppIdAndroid,
    'FIREBASE_API_KEY_IOS': firebaseApiKeyIos,
    'FIREBASE_APP_ID_IOS': firebaseAppIdIos,
  };

  static const String clientName = 'courier-app';

  static const String appVersion = '1.0.0';

  static const String clientHeader = 'X-Kinetix-Client';

  static const String appVersionHeader = 'X-Kinetix-App-Version';

  static const String clientProofHeader = 'X-Firebase-AppCheck';

  static const String turnstileHeader = 'X-Turnstile-Token';

  static const String authPath = '/api/v1/auth';

  static const String sealPath = '/api/v1/seal';

  static const String couriersPath = '/api/v1/couriers';

  static const String matchingPath = '/api/v1/matching';

  static const String paymentPath = '/api/v1/payment';

  static const String notificationsPath = '/api/v1/notifications';

  static const String conversationsPath = '/api/v1/conversations';

  static const String driverSocketPath = '/ws/v1/events';

  static const int communicationMqttPort = 8883;

  static const String communicationTopicPrefix = 'kinetix/communication';
}
