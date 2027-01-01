import 'package:dio/dio.dart' hide Headers;
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:retrofit/retrofit.dart';

part '../../generated/services/wallet/wallet_api.g.dart';

@RestApi()
abstract interface class WalletApi {
  factory WalletApi(Dio dio, {String baseUrl}) = _WalletApi;

  @GET('${AppConfig.paymentPath}/wallet/driver/balance')
  Future<dynamic> driverBalance(@Header('Authorization') String authorization);
}
