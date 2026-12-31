import 'package:dio/dio.dart' hide Headers;
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/dto/notification/forget_device_request.dart';
import 'package:kinetix_courier/dto/notification/register_device_request.dart';
import 'package:kinetix_courier/dto/notification/verify_device_request.dart';
import 'package:retrofit/retrofit.dart';

part '../../generated/services/notification/notification_api.g.dart';

@RestApi()
abstract interface class NotificationApi {
  factory NotificationApi(Dio dio, {String baseUrl}) = _NotificationApi;

  @POST('${AppConfig.notificationsPath}/devices')
  Future<dynamic> registerDevice(
    @Header('Authorization') String authorization,
    @Body() RegisterDeviceRequest request,
  );

  @POST('${AppConfig.notificationsPath}/devices/verify')
  Future<dynamic> verifyDevice(
    @Header('Authorization') String authorization,
    @Body() VerifyDeviceRequest request,
  );

  @DELETE('${AppConfig.notificationsPath}/devices')
  Future<void> forgetDevice(
    @Header('Authorization') String authorization,
    @Body() ForgetDeviceRequest request,
  );
}
