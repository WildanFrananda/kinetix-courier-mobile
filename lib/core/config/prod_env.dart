import 'package:envied/envied.dart';

part '../../generated/core/config/prod_env.g.dart';

@Envied(
  path: '.env.prod',
  obfuscate: true,
  requireEnvFile: true,
  useConstantCase: true,
  interpolate: false,
)
abstract final class ProdEnv {
  @EnviedField()
  static final String httpBase = _ProdEnv.httpBase;

  @EnviedField()
  static final String wsBase = _ProdEnv.wsBase;

  @EnviedField()
  static final String mqttBase = _ProdEnv.mqttBase;

  @EnviedField()
  static final String appCheckProvider = _ProdEnv.appCheckProvider;

  @EnviedField()
  static final String firebaseProjectId = _ProdEnv.firebaseProjectId;

  @EnviedField()
  static final String firebaseMessagingSenderId =
      _ProdEnv.firebaseMessagingSenderId;

  @EnviedField()
  static final String firebaseApiKeyAndroid = _ProdEnv.firebaseApiKeyAndroid;

  @EnviedField()
  static final String firebaseAppIdAndroid = _ProdEnv.firebaseAppIdAndroid;

  @EnviedField()
  static final String firebaseApiKeyIos = _ProdEnv.firebaseApiKeyIos;

  @EnviedField()
  static final String firebaseAppIdIos = _ProdEnv.firebaseAppIdIos;
}
