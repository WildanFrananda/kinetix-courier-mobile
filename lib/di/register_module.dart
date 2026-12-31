import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/config/turnstile_config.dart';
import 'package:kinetix_courier/services/auth/driver_api.dart';
import 'package:kinetix_courier/services/chat/communication_api.dart';
import 'package:kinetix_courier/services/notification/notification_api.dart';
import 'package:kinetix_courier/services/seal/seal_api.dart';
import 'package:kinetix_courier/services/wallet/wallet_api.dart';

@module
abstract class RegisterModule {
  @lazySingleton
  TurnstileConfig get turnstileConfig => new TurnstileConfig.fromEnvironment();

  @lazySingleton
  Dio get dio => new Dio(
    new BaseOptions(
      baseUrl: AppConfig.httpBase,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: const <String, String>{'Content-Type': 'application/json'},
    ),
  );

  @lazySingleton
  @Named('storage')
  Dio get storageDio => new Dio(
    new BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  @lazySingleton
  DriverApi driverApi(Dio dio) => new DriverApi(dio);

  @lazySingleton
  SealApi sealApi(Dio dio) => new SealApi(dio);

  @lazySingleton
  WalletApi walletApi(Dio dio) => new WalletApi(dio);

  @lazySingleton
  NotificationApi notificationApi(Dio dio) => new NotificationApi(dio);

  @lazySingleton
  CommunicationApi communicationApi(Dio dio) => new CommunicationApi(dio);

  @lazySingleton
  FlutterSecureStorage get secureStorage => const FlutterSecureStorage();
}
