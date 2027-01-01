import 'dart:async';
import 'dart:io' show HttpStatus;

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository_impl.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/notification/fcm_client.dart';
import 'package:kinetix_courier/services/notification/local_notification_service.dart';
import 'package:kinetix_courier/services/notification/notification_api.dart';
import 'package:kinetix_courier/services/notification/notification_permission_service.dart';
import 'package:kinetix_courier/services/notification/push_token_store.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotificationApi extends Mock implements NotificationApi {}

class _MockTokenStore extends Mock implements TokenStore {}

class _MockSessionRenewer extends Mock implements SessionRenewer {}

class _MockFcmClient extends Mock implements FcmClient {}

class _MockLocalNotifications extends Mock
    implements LocalNotificationService {}

class _MockPermissionService extends Mock
    implements NotificationPermissionService {}

class _InMemoryPushTokenStore extends PushTokenStore {
  _InMemoryPushTokenStore()
    : super.withOpener(() => throw new UnsupportedError('memory only'));

  PushTokenState value = const PushTokenState();

  @override
  Future<PushTokenState> read() async => value;

  @override
  Future<void> write(PushTokenState state) async {
    value = state;
  }

  @override
  Future<void> dispose() async {}
}

const CourierPrincipalId _principal = CourierPrincipalId(
  '11111111-2222-4333-8444-555555555555',
);

const DriverSession _session = DriverSession(
  courierPrincipalId: _principal,
  token: 'access-token-1',
  refreshToken: 'refresh-token-1',
);

const DriverSession _renewedSession = DriverSession(
  courierPrincipalId: _principal,
  token: 'access-token-2',
  refreshToken: 'refresh-token-2',
);

DioException _httpError(
  int statusCode, {
  Map<String, dynamic>? body,
  Map<String, List<String>> headers = const <String, List<String>>{},
}) {
  final RequestOptions req = new RequestOptions(
    path: '/api/v1/notifications/devices',
  );

  return new DioException(
    requestOptions: req,
    response: new Response<dynamic>(
      requestOptions: req,
      statusCode: statusCode,
      data: body,
      headers: Headers.fromMap(headers),
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  late _MockNotificationApi api;
  late _MockTokenStore tokenStore;
  late _MockSessionRenewer renewer;
  late _InMemoryPushTokenStore pushStore;
  late _MockFcmClient fcm;
  late _MockLocalNotifications local;
  late _MockPermissionService permissions;
  late PushNotificationRepositoryImpl repo;

  late StreamController<String> tokenRefreshCtrl;
  late StreamController<RemotePushMessage> fgCtrl;
  late StreamController<RemotePushMessage> openedCtrl;
  late StreamController<PushNotificationTap> localTapCtrl;

  setUpAll(() {
    registerFallbackValue(
      const RegisterDeviceRequest(deviceToken: '', platform: 'ANDROID'),
    );
    registerFallbackValue(
      const VerifyDeviceRequest(deviceToken: '', nonce: ''),
    );
    registerFallbackValue(const ForgetDeviceRequest(deviceToken: ''));
    registerFallbackValue(
      const IncomingCallWakeup(
        kind: CallWakeupKind.incoming,
        callId: 'c1',
        conversationId: 'conv1',
        orderNumber: 'ORD-1',
        callerPrincipalId: 'p1',
        expiresAtEpochMillis: 1000,
      ),
    );
  });

  setUp(() {
    api = new _MockNotificationApi();
    tokenStore = new _MockTokenStore();
    renewer = new _MockSessionRenewer();
    pushStore = new _InMemoryPushTokenStore();
    fcm = new _MockFcmClient();
    local = new _MockLocalNotifications();
    permissions = new _MockPermissionService();

    tokenRefreshCtrl = new StreamController<String>.broadcast();
    fgCtrl = new StreamController<RemotePushMessage>.broadcast();
    openedCtrl = new StreamController<RemotePushMessage>.broadcast();
    localTapCtrl = new StreamController<PushNotificationTap>.broadcast();

    when(() => fcm.platformWireName).thenReturn('ANDROID');
    when(() => fcm.fetchToken()).thenAnswer((_) async => 'fcm-token-abc123');
    when(() => fcm.onTokenRefresh).thenAnswer((_) => tokenRefreshCtrl.stream);
    when(() => fcm.onForegroundMessage).thenAnswer((_) => fgCtrl.stream);
    when(() => fcm.onMessageOpenedApp).thenAnswer((_) => openedCtrl.stream);
    when(() => fcm.getInitialMessage()).thenAnswer((_) async => null);
    when(() => fcm.configureForegroundPresentation()).thenAnswer((_) async {});

    when(() => local.taps).thenAnswer((_) => localTapCtrl.stream);
    when(() => local.initialize()).thenAnswer((_) async {});
    when(
      () => local.showDispatchOrGeneral(
        title: any(named: 'title'),
        body: any(named: 'body'),
        data: any(named: 'data'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => local.showIncomingCall(wakeup: any(named: 'wakeup')),
    ).thenAnswer((_) async {});
    when(
      () => local.cancelIncomingCall(callId: any(named: 'callId')),
    ).thenAnswer((_) async {});

    when(() => tokenStore.read()).thenAnswer((_) async => _session);
    when(() => tokenStore.accessExpired()).thenAnswer((_) async => false);

    repo = new PushNotificationRepositoryImpl(
      api,
      tokenStore,
      renewer,
      pushStore,
      fcm,
      local,
      permissions,
    );
  });

  tearDown(() async {
    await repo.dispose();
    await tokenRefreshCtrl.close();
    await fgCtrl.close();
    await openedCtrl.close();
    await localTapCtrl.close();
  });

  test('registers device immediately on 200 response', () async {
    when(() => api.registerDevice('Bearer access-token-1', any())).thenAnswer(
      (_) async => const <String, dynamic>{
        'registered': true,
        'already_registered': false,
      },
    );

    final Result<PushDeviceSnapshot> res = await repo.registerDeviceIfNeeded();

    expect(res, isA<Ok<PushDeviceSnapshot>>());
    final PushDeviceSnapshot snap = (res as Ok<PushDeviceSnapshot>).value;
    expect(snap.status, PushRegistrationStatus.registered);
    expect(snap.currentToken, 'fcm-token-abc123');
    expect(snap.registeredPrincipalId, _principal.value);
    expect(pushStore.value.registeredToken, 'fcm-token-abc123');
  });

  test(
    'handles 202 VERIFICATION_PENDING and completes via silent FCM nonce',
    () async {
      final DateTime fixedNow = DateTime.utc(2026, 12, 31, 10, 0, 0);
      final String expiresAt = fixedNow
          .add(const Duration(minutes: 5))
          .toIso8601String();

      when(() => api.registerDevice('Bearer access-token-1', any())).thenAnswer(
        (_) async => <String, dynamic>{
          'registered': false,
          'state': 'VERIFICATION_PENDING',
          'expires_at': expiresAt,
        },
      );
      when(() => api.verifyDevice('Bearer access-token-1', any())).thenAnswer(
        (_) async => const <String, dynamic>{
          'registered': true,
          'already_registered': false,
        },
      );

      await withClock(new Clock.fixed(fixedNow), () async {
        await repo.start();

        final Result<PushDeviceSnapshot> pendingRes = await repo
            .registerDeviceIfNeeded();
        expect(
          (pendingRes as Ok<PushDeviceSnapshot>).value.status,
          PushRegistrationStatus.verificationPending,
        );

        fgCtrl.add(
          new RemotePushMessage(
            data: <String, String>{
              'kind': 'DEVICE_VERIFICATION',
              'nonce': 'nonce-xyz-99',
              'expires_at': expiresAt,
            },
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(repo.currentSnapshot.status, PushRegistrationStatus.registered);
        verify(
          () => api.verifyDevice(
            'Bearer access-token-1',
            const VerifyDeviceRequest(
              deviceToken: 'fcm-token-abc123',
              nonce: 'nonce-xyz-99',
            ),
          ),
        ).called(1);
      });
    },
  );

  test(
    'redeems buffered challenge nonce immediately when 202 arrives afterward',
    () async {
      final DateTime fixedNow = DateTime.utc(2026, 12, 31, 10, 0, 0);
      final String expiresAt = fixedNow
          .add(const Duration(minutes: 5))
          .toIso8601String();

      pushStore.value = new PushTokenState(
        currentToken: 'fcm-token-abc123',
        pendingChallengeNonce: 'early-nonce-1',
        pendingChallengeExpiresAtIso: expiresAt,
      );

      when(() => api.registerDevice('Bearer access-token-1', any())).thenAnswer(
        (_) async => <String, dynamic>{
          'registered': false,
          'state': 'VERIFICATION_PENDING',
          'expires_at': expiresAt,
        },
      );
      when(() => api.verifyDevice('Bearer access-token-1', any())).thenAnswer(
        (_) async => const <String, dynamic>{
          'registered': true,
          'already_registered': false,
        },
      );

      await withClock(new Clock.fixed(fixedNow), () async {
        final Result<PushDeviceSnapshot> res = await repo
            .registerDeviceIfNeeded();

        expect(
          (res as Ok<PushDeviceSnapshot>).value.status,
          PushRegistrationStatus.registered,
        );
        verify(
          () => api.verifyDevice(
            'Bearer access-token-1',
            const VerifyDeviceRequest(
              deviceToken: 'fcm-token-abc123',
              nonce: 'early-nonce-1',
            ),
          ),
        ).called(1);
      });
    },
  );

  test('refreshes FCM token once and retries on ADDRESS_GONE', () async {
    when(
      () => api.registerDevice(
        'Bearer access-token-1',
        const RegisterDeviceRequest(
          deviceToken: 'fcm-token-abc123',
          platform: 'ANDROID',
        ),
      ),
    ).thenThrow(
      _httpError(
        HttpStatus.unprocessableEntity,
        body: const <String, dynamic>{'error': 'ADDRESS_GONE'},
      ),
    );
    when(() => fcm.refreshToken()).thenAnswer((_) async => 'fcm-token-fresh');
    when(
      () => api.registerDevice(
        'Bearer access-token-1',
        const RegisterDeviceRequest(
          deviceToken: 'fcm-token-fresh',
          platform: 'ANDROID',
        ),
      ),
    ).thenAnswer(
      (_) async => const <String, dynamic>{
        'registered': true,
        'already_registered': false,
      },
    );

    final Result<PushDeviceSnapshot> res = await repo.registerDeviceIfNeeded();

    expect(
      (res as Ok<PushDeviceSnapshot>).value.status,
      PushRegistrationStatus.registered,
    );
    expect(res.value.currentToken, 'fcm-token-fresh');
  });

  test('renews expired access token once on 401 during register', () async {
    when(
      () => api.registerDevice('Bearer access-token-1', any()),
    ).thenThrow(_httpError(HttpStatus.unauthorized));
    when(
      () => renewer.renew(),
    ).thenAnswer((_) async => const Ok<DriverSession>(_renewedSession));
    when(() => api.registerDevice('Bearer access-token-2', any())).thenAnswer(
      (_) async => const <String, dynamic>{
        'registered': true,
        'already_registered': true,
      },
    );

    final Result<PushDeviceSnapshot> res = await repo.registerDeviceIfNeeded();

    expect(
      (res as Ok<PushDeviceSnapshot>).value.status,
      PushRegistrationStatus.registered,
    );
    verify(() => renewer.renew()).called(1);
  });

  test(
    'records rejected status on FOREIGN_DEVICE_TOKEN and rateLimited on 429',
    () async {
      when(() => api.registerDevice(any(), any())).thenThrow(
        _httpError(
          HttpStatus.unprocessableEntity,
          body: const <String, dynamic>{'error': 'FOREIGN_DEVICE_TOKEN'},
        ),
      );

      final Result<PushDeviceSnapshot> rejected = await repo
          .registerDeviceIfNeeded();
      expect(rejected, isA<Err<PushDeviceSnapshot>>());
      expect(repo.currentSnapshot.status, PushRegistrationStatus.rejected);

      when(() => api.registerDevice(any(), any())).thenThrow(
        _httpError(
          HttpStatus.tooManyRequests,
          body: const <String, dynamic>{'error': 'VERIFICATION_LIMIT_REACHED'},
          headers: const <String, List<String>>{
            'retry-after': <String>['120'],
          },
        ),
      );

      final Result<PushDeviceSnapshot> limited = await repo
          .registerDeviceIfNeeded(force: true);
      expect(limited, isA<Err<PushDeviceSnapshot>>());
      expect(repo.currentSnapshot.status, PushRegistrationStatus.rateLimited);
    },
  );

  test(
    'forgets registered device on logout and clears local registration',
    () async {
      pushStore.value = new PushTokenState(
        currentToken: 'fcm-token-abc123',
        registeredToken: 'fcm-token-abc123',
        registeredPrincipalId: _principal.value,
      );
      when(
        () => api.forgetDevice('Bearer access-token-1', any()),
      ).thenAnswer((_) async {});

      await repo.forgetCurrentDevice(_session);

      verify(
        () => api.forgetDevice(
          'Bearer access-token-1',
          const ForgetDeviceRequest(deviceToken: 'fcm-token-abc123'),
        ),
      ).called(1);
      expect(pushStore.value.registeredToken, isNull);
      expect(repo.currentSnapshot.status, PushRegistrationStatus.unregistered);
    },
  );

  test(
    'handles foreground dispatch alert and CALL_INCOMING/CALL_CANCELLED wakeups',
    () async {
      final List<IncomingCallWakeup> receivedCalls = <IncomingCallWakeup>[];
      final StreamSubscription<IncomingCallWakeup> sub = repo.incomingCalls
          .listen(receivedCalls.add);
      addTearDown(sub.cancel);

      await repo.start();

      fgCtrl
        ..add(
          const RemotePushMessage(
            title: 'Kurir ditugaskan',
            body: 'Pesanan ORD-99 dalam perjalanan.',
            data: <String, String>{
              'template': 'COURIER_ASSIGNED',
              'order_id': '99',
              'order_number': 'ORD-99',
            },
          ),
        )
        ..add(
          const RemotePushMessage(
            data: <String, String>{
              'kind': 'CALL_INCOMING',
              'call_id': 'call-1',
              'conversation_id': 'conv-1',
              'order_number': 'ORD-99',
              'caller_principal_id': 'buyer-1',
              'expires_at_ms': '1800000000000',
            },
          ),
        )
        ..add(
          const RemotePushMessage(
            data: <String, String>{
              'kind': 'CALL_CANCELLED',
              'call_id': 'call-1',
              'conversation_id': 'conv-1',
              'order_number': 'ORD-99',
              'caller_principal_id': 'buyer-1',
              'expires_at_ms': '1800000000000',
            },
          ),
        );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      verify(
        () => local.showDispatchOrGeneral(
          title: 'Kurir ditugaskan',
          body: 'Pesanan ORD-99 dalam perjalanan.',
          data: any(named: 'data'),
        ),
      ).called(1);
      verify(
        () => local.showIncomingCall(wakeup: any(named: 'wakeup')),
      ).called(1);
      verify(() => local.cancelIncomingCall(callId: 'call-1')).called(1);
      expect(receivedCalls, hasLength(2));
      expect(receivedCalls.first.kind, CallWakeupKind.incoming);
      expect(receivedCalls.last.kind, CallWakeupKind.cancelled);
    },
  );
}
