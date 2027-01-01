import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/chat/open_conversation_request_dto.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/chat/chat_conversation.dart';
import 'package:kinetix_courier/models/chat/chat_message_page.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository_impl.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/chat/chat_mqtt_client.dart';
import 'package:kinetix_courier/services/chat/communication_api.dart';
import 'package:kinetix_courier/services/chat/communication_error_classifier.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements CommunicationApi {}

class _MockMqtt extends Mock implements ChatMqttClient {}

class _MockTokenStore extends Mock implements TokenStore {}

class _MockRenewer extends Mock implements SessionRenewer {}

void main() {
  late _MockApi api;
  late _MockMqtt mqtt;
  late _MockTokenStore tokenStore;
  late _MockRenewer renewer;
  late ChatRepositoryImpl sut;

  const DriverSession session = DriverSession(
    courierPrincipalId: CourierPrincipalId('courier-1'),
    token: 'tok-1',
    refreshToken: 'ref-1',
  );

  setUpAll(() {
    registerFallbackValue(
      const OpenConversationRequestDto(counterpart: 'merchant-1'),
    );
  });

  setUp(() {
    api = new _MockApi();
    mqtt = new _MockMqtt();
    tokenStore = new _MockTokenStore();
    renewer = new _MockRenewer();
    when(() => tokenStore.read()).thenAnswer((_) async => session);
    when(() => tokenStore.accessExpired()).thenAnswer((_) async => false);

    sut = new ChatRepositoryImpl(
      api,
      mqtt,
      tokenStore,
      renewer,
      const CommunicationErrorClassifier(),
    );
  });

  test(
    'decodes listConversations with ProtoJSON string int64 timestamps',
    () async {
      when(() => api.listConversations('Bearer tok-1', 50)).thenAnswer(
        (_) async => <String, dynamic>{
          'conversations': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 'conv-1',
              'counterpart': 'merchant-1',
              'orderNumber': 'ORD-100',
              'startedAtMs': '1735600000000',
              'unreadCount': '3',
              'counterpartOnline': true,
            },
          ],
        },
      );

      final Result<List<ChatConversation>> res = await sut.listConversations();
      expect(res, isA<Ok<List<ChatConversation>>>());
      final ChatConversation first =
          (res as Ok<List<ChatConversation>>).value.single;
      expect(first.id, 'conv-1');
      expect(first.startedAtEpochMillis, 1735600000000);
      expect(first.unreadCount, 3);
      expect(first.counterpartOnline, isTrue);
    },
  );

  test('retries once after refreshing session on HTTP 401', () async {
    const DriverSession refreshed = DriverSession(
      courierPrincipalId: CourierPrincipalId('courier-1'),
      token: 'tok-2',
      refreshToken: 'ref-2',
    );
    when(() => api.listMessages('Bearer tok-1', 'conv-1', null, 50)).thenThrow(
      new DioException(
        requestOptions: new RequestOptions(
          path: '/api/v1/conversations/conv-1/messages',
        ),
        response: new Response<Map<String, dynamic>>(
          requestOptions: new RequestOptions(
            path: '/api/v1/conversations/conv-1/messages',
          ),
          statusCode: 401,
          data: const <String, dynamic>{'error': 'not_authenticated'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );
    when(
      () => renewer.renew(),
    ).thenAnswer((_) async => const Ok<DriverSession>(refreshed));
    when(() => api.listMessages('Bearer tok-2', 'conv-1', null, 50)).thenAnswer(
      (_) async => <String, dynamic>{
        'messages': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'm-1',
            'conversationId': 'conv-1',
            'sender': 'merchant-1',
            'body': 'Ready',
            'sentAtMs': 1735600100000,
          },
        ],
        'nextBefore': 'm-0',
      },
    );

    final Result<ChatMessagePage> res = await sut.listMessages(
      conversationId: 'conv-1',
    );
    expect(res, isA<Ok<ChatMessagePage>>());
    final ChatMessagePage page = (res as Ok<ChatMessagePage>).value;
    expect(page.messages, hasLength(1));
    expect(page.nextBefore, 'm-0');
    verify(() => renewer.renew()).called(1);
  });

  test('maps conversation_with_self HTTP 400 to RefusedFailure', () async {
    when(() => api.openConversation('Bearer tok-1', any())).thenThrow(
      new DioException(
        requestOptions: new RequestOptions(path: '/api/v1/conversations'),
        response: new Response<Map<String, dynamic>>(
          requestOptions: new RequestOptions(path: '/api/v1/conversations'),
          statusCode: 400,
          data: const <String, dynamic>{'error': 'conversation_with_self'},
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    final Result<ChatConversation> res = await sut.openConversation(
      counterpartPrincipalId: 'courier-1',
    );
    expect(res, isA<Err<ChatConversation>>());
    expect(
      (res as Err<ChatConversation>).failure,
      const RefusedFailure(
        reason: RefusedReason.chatConversationWithSelf,
        errorCode: 'CHAT_CONVERSATION_WITH_SELF',
      ),
    );
  });
}
