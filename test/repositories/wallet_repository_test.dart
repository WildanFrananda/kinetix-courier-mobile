import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';
import 'package:kinetix_courier/repositories/wallet/wallet_repository_impl.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/wallet/wallet_api.dart';
import 'package:mocktail/mocktail.dart';

class _MockWalletApi extends Mock implements WalletApi {}

class _MockTokenStore extends Mock implements TokenStore {}

class _MockRenewer extends Mock implements SessionRenewer {}

const DriverSession _storedSession = DriverSession(
  courierPrincipalId: CourierPrincipalId(
    '11111111-1111-4111-8111-111111111111',
  ),
  token: 'access-1',
  refreshToken: 'refresh-1',
);

const DriverSession _renewedSession = DriverSession(
  courierPrincipalId: CourierPrincipalId(
    '11111111-1111-4111-8111-111111111111',
  ),
  token: 'access-2',
  refreshToken: 'refresh-2',
);

DioException _httpError(int status) {
  final RequestOptions req = new RequestOptions(
    path: '/api/v1/payment/wallet/driver/balance',
  );

  return new DioException(
    requestOptions: req,
    response: new Response<dynamic>(requestOptions: req, statusCode: status),
    type: DioExceptionType.badResponse,
  );
}

void main() {
  late _MockWalletApi api;
  late _MockTokenStore store;
  late _MockRenewer renewer;
  late WalletRepositoryImpl repo;

  setUp(() {
    api = new _MockWalletApi();
    store = new _MockTokenStore();
    renewer = new _MockRenewer();
    repo = new WalletRepositoryImpl(api, store, renewer);

    when(() => store.read()).thenAnswer((_) async => _storedSession);
  });

  test('returns parsed DriverWallet on 200 response', () async {
    when(() => api.driverBalance('Bearer access-1')).thenAnswer(
      (_) async => const <String, dynamic>{
        'id': 5,
        'ownerPrincipalId': '11111111-1111-4111-8111-111111111111',
        'ownerType': 'DRIVER',
        'exists': true,
        'availableBalance': 150000.00,
        'heldOrPendingBalance': 25000.00,
        'currency': 'IDR',
      },
    );

    final Result<DriverWallet> res = await repo.balance();
    expect(res, isA<Ok<DriverWallet>>());
    final DriverWallet wallet = (res as Ok<DriverWallet>).value;
    expect(wallet.availableMinor, 15000000);
    expect(wallet.pendingMinor, 2500000);
    expect(wallet.currency, 'IDR');
  });

  test('renews token once and retries after 401 unauthorized', () async {
    when(() => api.driverBalance('Bearer access-1')).thenThrow(_httpError(401));
    when(
      () => renewer.renew(),
    ).thenAnswer((_) async => const Ok<DriverSession>(_renewedSession));
    when(() => api.driverBalance('Bearer access-2')).thenAnswer(
      (_) async => const <String, dynamic>{
        'id': null,
        'ownerPrincipalId': '11111111-1111-4111-8111-111111111111',
        'ownerType': 'DRIVER',
        'exists': false,
        'availableBalance': 0.00,
        'heldOrPendingBalance': 0.00,
        'currency': 'IDR',
      },
    );

    final Result<DriverWallet> res = await repo.balance();
    expect(res, isA<Ok<DriverWallet>>());
    expect((res as Ok<DriverWallet>).value.availableMinor, 0);
    verify(() => renewer.renew()).called(1);
  });

  test('rejects non-driver wallet payload as unreadable', () async {
    when(() => api.driverBalance('Bearer access-1')).thenAnswer(
      (_) async => const <String, dynamic>{
        'id': 1,
        'ownerPrincipalId': '11111111-1111-4111-8111-111111111111',
        'ownerType': 'MERCHANT',
        'exists': true,
        'availableBalance': 100.00,
        'heldOrPendingBalance': 0.00,
        'currency': 'IDR',
      },
    );

    final Result<DriverWallet> res = await repo.balance();
    expect(
      res,
      const Err<DriverWallet>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.wallet),
      ),
    );
  });

  test('maps 503 to wallet ServiceUnavailableFailure', () async {
    when(() => api.driverBalance('Bearer access-1')).thenThrow(_httpError(503));

    final Result<DriverWallet> res = await repo.balance();
    expect(
      res,
      const Err<DriverWallet>(
        ServiceUnavailableFailure(reason: ServiceUnavailableReason.wallet),
      ),
    );
  });
}
