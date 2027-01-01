import 'package:envied/envied.dart';

part '../../generated/core/config/dev_env.g.dart';

@Envied(
  path: '.env.dev',
  obfuscate: true,
  requireEnvFile: true,
  useConstantCase: true,
  interpolate: false,
)
abstract final class DevEnv {
  @EnviedField()
  static final String httpBase = _DevEnv.httpBase;

  @EnviedField()
  static final String wsBase = _DevEnv.wsBase;

  @EnviedField()
  static final String mqttBase = _DevEnv.mqttBase;

  @EnviedField()
  static final String appCheckProvider = _DevEnv.appCheckProvider;

  @EnviedField()
  static final String firebaseProjectId = _DevEnv.firebaseProjectId;

  @EnviedField()
  static final String firebaseMessagingSenderId =
      _DevEnv.firebaseMessagingSenderId;

  @EnviedField()
  static final String firebaseApiKeyAndroid = _DevEnv.firebaseApiKeyAndroid;

  @EnviedField()
  static final String firebaseAppIdAndroid = _DevEnv.firebaseAppIdAndroid;

  @EnviedField()
  static final String firebaseApiKeyIos = _DevEnv.firebaseApiKeyIos;

  @EnviedField()
  static final String firebaseAppIdIos = _DevEnv.firebaseAppIdIos;
}
