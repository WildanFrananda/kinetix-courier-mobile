import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository_impl.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/services/attestation/client_proof.dart';
import 'package:kinetix_courier/services/auth/driver_api.dart';
import 'package:kinetix_courier/services/auth/fleet_standing.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/seal/holder_vault.dart';
import 'package:mocktail/mocktail.dart';

class _MockApi extends Mock implements DriverApi {}

class _MockStore extends Mock implements TokenStore {}

class _MockRenewer extends Mock implements SessionRenewer {}

class _MockFleet extends Mock implements FleetStanding {}

class _MockProof extends Mock implements ClientProof {}

class _MockVault extends Mock implements HolderVault {}

class _MockPush extends Mock implements PushNotificationRepository {}

class _MockChat extends Mock implements ChatRepository {}

const DriverSession _session = DriverSession(
  courierPrincipalId: CourierPrincipalId(
    '11111111-1111-4111-8111-111111111111',
  ),
  token: 'access-1',
  refreshToken: 'refresh-1',
);

const DriverSession _renewed = DriverSession(
  courierPrincipalId: CourierPrincipalId(
    '11111111-1111-4111-8111-111111111111',
  ),
  token: 'access-2',
  refreshToken: 'refresh-2',
);

DioException _error(int status, Map<String, dynamic> body) {
  final RequestOptions req = new RequestOptions(path: '/api/v1/auth/2fa');

  return new DioException(
    requestOptions: req,
    response: new Response<dynamic>(
      requestOptions: req,
      statusCode: status,
      data: body,
    ),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  late _MockApi api;
  late _MockStore store;
  late _MockRenewer renewer;
  late _MockFleet fleet;
  late _MockProof proof;
  late _MockVault vault;
  late _MockPush push;
  late _MockChat chat;
  late SessionRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(const TwoFactorSetupRequest(password: 'pw'));
    registerFallbackValue(
      const TwoFactorEnableRequest(code: '123456', password: 'pw'),
    );
    registerFallbackValue(
      const TwoFactorDisableRequest(code: '123456', password: 'pw'),
    );
  });

  setUp(() {
    api = new _MockApi();
    store = new _MockStore();
    renewer = new _MockRenewer();
    fleet = new _MockFleet();
    proof = new _MockProof();
    vault = new _MockVault();
    push = new _MockPush();
    chat = new _MockChat();
    repo = new SessionRepositoryImpl(
      api,
      store,
      renewer,
      fleet,
      proof,
      vault,
      push,
      chat,
    );
    when(() => chat.disconnectRealtime()).thenAnswer((_) async {});

    when(() => store.read()).thenAnswer((_) async => _session);
    when(() => store.accessExpired()).thenAnswer((_) async => false);
  });

  tearDown(() async {
    await repo.dispose();
  });

  test('setupTwoFactor returns secret and qrCodeUrl', () async {
    when(() => api.setupTwoFactor('Bearer access-1', 7, any())).thenAnswer(
      (_) async => const <String, dynamic>{
        'twoFactorSecret': 'JBSWY3DPEHPK3PXP',
        'qrCodeUrl':
            'otpauth://totp/Kinetix:driver@kinetix.test?secret=JBSWY3DPEHPK3PXP',
        'enabled': false,
      },
    );

    final Result<TwoFactorSetup> res = await repo.setupTwoFactor(
      userId: 7,
      password: 'Password1234!',
    );

    expect(res, isA<Ok<TwoFactorSetup>>());
    expect((res as Ok<TwoFactorSetup>).value.secret, 'JBSWY3DPEHPK3PXP');
  });

  test(
    'setupTwoFactor treats 401 WRONG_PASSWORD as wrongPassword without renewing token',
    () async {
      when(() => api.setupTwoFactor('Bearer access-1', 7, any())).thenThrow(
        _error(401, const <String, dynamic>{
          'error': 'WRONG_PASSWORD',
          'message': 'Invalid email or password credentials',
        }),
      );

      final Result<TwoFactorSetup> res = await repo.setupTwoFactor(
        userId: 7,
        password: 'bad-password',
      );

      expect(res, isA<Err<TwoFactorSetup>>());
      expect(
        (res as Err<TwoFactorSetup>).failure,
        const RefusedFailure(
          reason: RefusedReason.wrongPassword,
          errorCode: 'WRONG_PASSWORD',
        ),
      );
      verifyNever(() => renewer.renew());
    },
  );

  test(
    'setupTwoFactor renews token once when 401 is an expired access token',
    () async {
      when(() => api.setupTwoFactor('Bearer access-1', 7, any())).thenThrow(
        _error(401, const <String, dynamic>{'error': 'UNAUTHORIZED'}),
      );
      when(
        () => renewer.renew(),
      ).thenAnswer((_) async => const Ok<DriverSession>(_renewed));
      when(() => api.setupTwoFactor('Bearer access-2', 7, any())).thenAnswer(
        (_) async => const <String, dynamic>{
          'twoFactorSecret': 'ABCDEF123456',
          'qrCodeUrl': 'otpauth://totp/Kinetix:driver@kinetix.test',
          'enabled': false,
        },
      );

      final Result<TwoFactorSetup> res = await repo.setupTwoFactor(
        userId: 7,
        password: 'Password1234!',
      );

      expect(res, isA<Ok<TwoFactorSetup>>());
      verify(() => renewer.renew()).called(1);
    },
  );

  test(
    'enableTwoFactor emits true on twoFactorEnabledChanges stream',
    () async {
      when(
        () => api.enableTwoFactor('Bearer access-1', 7, any()),
      ).thenAnswer((_) async => const <String, dynamic>{'enabled': true});

      final List<bool> emitted = <bool>[];
      final sub = repo.twoFactorEnabledChanges.listen(emitted.add);

      final Result<Unit> res = await repo.enableTwoFactor(
        userId: 7,
        password: 'Password1234!',
        code: '123456',
      );
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(res, const Ok<Unit>(Unit.unit));
      expect(emitted, <bool>[true]);
    },
  );

  test('enableTwoFactor maps 422 reused code refusal accurately', () async {
    when(() => api.enableTwoFactor('Bearer access-1', 7, any())).thenThrow(
      _error(422, const <String, dynamic>{
        'message': 'That code has already been used; wait for the next one',
      }),
    );

    final Result<Unit> res = await repo.enableTwoFactor(
      userId: 7,
      password: 'Password1234!',
      code: '123456',
    );

    expect(res, isA<Err<Unit>>());
    expect(
      (res as Err<Unit>).failure,
      const RefusedFailure(reason: RefusedReason.twoFactorCodeReused),
    );
  });

  test(
    'disableTwoFactor emits false on twoFactorEnabledChanges stream',
    () async {
      when(
        () => api.disableTwoFactor('Bearer access-1', 7, any()),
      ).thenAnswer((_) async => const <String, dynamic>{'enabled': false});

      final List<bool> emitted = <bool>[];
      final sub = repo.twoFactorEnabledChanges.listen(emitted.add);

      final Result<Unit> res = await repo.disableTwoFactor(
        userId: 7,
        password: 'Password1234!',
        code: '654321',
      );
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();

      expect(res, const Ok<Unit>(Unit.unit));
      expect(emitted, <bool>[false]);
    },
  );
}
