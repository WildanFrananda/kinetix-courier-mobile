import 'package:dio/dio.dart' hide Headers;
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:retrofit/retrofit.dart';

part '../../generated/services/auth/driver_api.g.dart';

@RestApi()
abstract interface class DriverApi {
  factory DriverApi(Dio dio, {String baseUrl}) = _DriverApi;

  @POST('${AppConfig.couriersPath}/register')
  @Headers(<String, dynamic>{
    AppConfig.clientHeader: AppConfig.clientName,
    AppConfig.appVersionHeader: AppConfig.appVersion,
  })
  Future<dynamic> registerCourier(
    @Header(AppConfig.clientProofHeader) String proof,
    @Body() RegisterCourierRequest body, [
    @Header(AppConfig.turnstileHeader) String? turnstileToken,
  ]);

  @POST('${AppConfig.authPath}/login')
  @Headers(<String, dynamic>{
    AppConfig.clientHeader: AppConfig.clientName,
    AppConfig.appVersionHeader: AppConfig.appVersion,
  })
  Future<dynamic> login(
    @Header(AppConfig.clientProofHeader) String proof,
    @Body() LoginRequest body, [
    @Header(AppConfig.turnstileHeader) String? turnstileToken,
  ]);

  @POST('${AppConfig.authPath}/2fa/verify')
  @Headers(<String, dynamic>{
    AppConfig.clientHeader: AppConfig.clientName,
    AppConfig.appVersionHeader: AppConfig.appVersion,
  })
  Future<dynamic> verifyTwoFactor(
    @Header(AppConfig.clientProofHeader) String proof,
    @Body() TwoFactorVerifyRequest body,
  );

  @POST('${AppConfig.authPath}/refresh')
  @Headers(<String, dynamic>{
    AppConfig.clientHeader: AppConfig.clientName,
    AppConfig.appVersionHeader: AppConfig.appVersion,
  })
  Future<dynamic> refresh(
    @Header(AppConfig.clientProofHeader) String proof,
    @Body() RefreshRequest body,
  );

  @POST('${AppConfig.authPath}/logout')
  Future<void> logout(
    @Header('Authorization') String authorization,
    @Body() LogoutRequest body,
  );

  @GET('${AppConfig.authPath}/me')
  Future<dynamic> authMe(@Header('Authorization') String authorization);

  @POST('${AppConfig.authPath}/2fa/setup/{id}')
  Future<dynamic> setupTwoFactor(
    @Header('Authorization') String authorization,
    @Path('id') int userId,
    @Body() TwoFactorSetupRequest body,
  );

  @POST('${AppConfig.authPath}/2fa/enable/{id}')
  Future<dynamic> enableTwoFactor(
    @Header('Authorization') String authorization,
    @Path('id') int userId,
    @Body() TwoFactorEnableRequest body,
  );

  @POST('${AppConfig.authPath}/2fa/disable/{id}')
  Future<dynamic> disableTwoFactor(
    @Header('Authorization') String authorization,
    @Path('id') int userId,
    @Body() TwoFactorDisableRequest body,
  );

  @GET('${AppConfig.matchingPath}/driver/me')
  Future<dynamic> me(@Header('Authorization') String authorization);

  @GET('${AppConfig.matchingPath}/driver/dispatches')
  Future<dynamic> dispatches(
    @Header('Authorization') String authorization, {
    @Query('status') String? status,
    @Query('limit') int? limit,
    @Query('before') int? before,
  });
}
