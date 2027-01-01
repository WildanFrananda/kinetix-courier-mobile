import 'package:dio/dio.dart' hide Headers;
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/dto/chat/open_conversation_request_dto.dart';
import 'package:retrofit/retrofit.dart';

part '../../generated/services/chat/communication_api.g.dart';

@RestApi()
abstract interface class CommunicationApi {
  factory CommunicationApi(Dio dio, {String baseUrl}) = _CommunicationApi;

  @POST(AppConfig.conversationsPath)
  Future<dynamic> openConversation(
    @Header('Authorization') String authorization,
    @Body() OpenConversationRequestDto request,
  );

  @GET(AppConfig.conversationsPath)
  Future<dynamic> listConversations(
    @Header('Authorization') String authorization,
    @Query('limit') int? limit,
  );

  @GET('${AppConfig.conversationsPath}/{conversationId}/messages')
  Future<dynamic> listMessages(
    @Header('Authorization') String authorization,
    @Path('conversationId') String conversationId,
    @Query('before') String? before,
    @Query('limit') int? limit,
  );
}
