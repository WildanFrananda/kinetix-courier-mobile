import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/extensions/order_display_extensions.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/credential/credential_repository_impl.dart';
import 'package:kinetix_courier/repositories/order/order_repository_impl.dart';
import 'package:kinetix_courier/services/auth/driver_api.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/channel/channel_client.dart';
import 'package:kinetix_courier/services/channel/channel_event.dart';
import 'package:kinetix_courier/services/seal/holder_answers.dart';
import 'package:kinetix_courier/services/seal/holder_runtime.dart';
import 'package:kinetix_courier/services/seal/holder_vault.dart';
import 'package:kinetix_courier/services/seal/seal_api.dart';
import 'package:kinetix_courier/services/storage/pod_photo_picker.dart';
import 'package:kinetix_courier/services/storage/pod_photo_uploader.dart';
import 'package:kinetix_courier/services/storage/proof_draft_store.dart';
import 'package:kinetix_courier/state/order/job_update.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:mocktail/mocktail.dart';

class _MockSealApi extends Mock implements SealApi {}

class _MockDriverApi extends Mock implements DriverApi {}

class _MockTokens extends Mock implements TokenStore {}

class _MockRenewer extends Mock implements SessionRenewer {}

class _MockRuntime extends Mock implements HolderRuntime {}

class _MockChannel extends Mock implements ChannelClient {}

class _MockUploader extends Mock implements PodPhotoUploader {}

class _MockDrafts extends Mock implements ProofDraftStore {}

class _MockPicker extends Mock implements PodPhotoPicker {}

void main() {
  group('TurnstileMessageParser & HolderRuntime URL allowlists', () {
    test('parses valid token, error, and invalid bridge payloads safely', () {
      expect(
        TurnstileMessageParser.parse('{"type":"token","value":" tok-1 "}'),
        isA<TurnstileTokenReceived>().having(
          (TurnstileTokenReceived e) => e.token,
          'token',
          'tok-1',
        ),
      );
      expect(
        TurnstileMessageParser.parse('{"type":"token","value":"   "}'),
        isA<TurnstileChallengeFailed>(),
      );
      expect(
        TurnstileMessageParser.parse('{"type":"error"}'),
        isA<TurnstileChallengeFailed>(),
      );
      expect(
        TurnstileMessageParser.parse('not-json'),
        isA<TurnstileChallengeFailed>(),
      );
      expect(
        TurnstileMessageParser.parse('{"type":"ready"}'),
        isA<TurnstileBridgeIgnored>(),
      );
    });

    test(
      'Turnstile URL and main-frame allowlist blocks Cloudflare marketing links',
      () {
        final Uri challengeUri = Uri.parse(
          'https://api.wildanfrananda.my.id/api/v1/edge/turnstile/challenge',
        );

        expect(
          TurnstileMessageParser.shouldAllowUrl(
            'https://challenges.cloudflare.com/cdn-cgi/challenge',
            'api.wildanfrananda.my.id',
          ),
          isTrue,
        );
        expect(
          TurnstileMessageParser.shouldAllowUrl(
            'https://api.wildanfrananda.my.id/api/v1/edge/turnstile/challenge',
            'api.wildanfrananda.my.id',
          ),
          isTrue,
        );
        expect(
          TurnstileMessageParser.shouldAllowUrl(
            'https://www.cloudflare.com/products/turnstile/?utm_source=turnstile&utm_campaign=widget',
            'api.wildanfrananda.my.id',
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.shouldAllowUrl(
            'https://www.cloudflare.com/privacypolicy/',
            'api.wildanfrananda.my.id',
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.shouldAllowUrl(
            'http://api.wildanfrananda.my.id/challenge',
            'api.wildanfrananda.my.id',
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.shouldAllowUrl(
            'https://evil.example/phish',
            'api.wildanfrananda.my.id',
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.shouldAllowNavigation(
            rawUrl: challengeUri.toString(),
            challengeUri: challengeUri,
            isMainFrame: true,
          ),
          isTrue,
        );
        expect(
          TurnstileMessageParser.shouldAllowNavigation(
            rawUrl: 'about:blank',
            challengeUri: challengeUri,
            isMainFrame: true,
          ),
          isTrue,
        );
        expect(
          TurnstileMessageParser.shouldAllowNavigation(
            rawUrl:
                'https://www.cloudflare.com/products/turnstile/?utm_source=turnstile&utm_campaign=widget',
            challengeUri: challengeUri,
            isMainFrame: true,
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.shouldAllowNavigation(
            rawUrl: 'https://challenges.cloudflare.com/cdn-cgi/challenge',
            challengeUri: challengeUri,
            isMainFrame: true,
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.shouldAllowNavigation(
            rawUrl: 'https://challenges.cloudflare.com/cdn-cgi/challenge',
            challengeUri: challengeUri,
            isMainFrame: false,
          ),
          isTrue,
        );
        expect(
          TurnstileMessageParser.isMainChallengeHttpError(
            challengeUri,
            challengeUri,
          ),
          isTrue,
        );
        expect(
          TurnstileMessageParser.isMainChallengeHttpError(
            Uri.parse('https://api.wildanfrananda.my.id/favicon.ico'),
            challengeUri,
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.isMainChallengeHttpError(
            Uri.parse('https://challenges.cloudflare.com/cdn-cgi/probe'),
            challengeUri,
          ),
          isFalse,
        );
        expect(
          TurnstileMessageParser.isMainChallengeHttpError(null, challengeUri),
          isTrue,
        );
      },
    );

    test(
      'HolderRuntime URL allowlist restricts navigation to HTTPS entry host',
      () {
        expect(
          HolderRuntime.shouldAllowUrl(
            'https://api.wildanfrananda.my.id/api/v1/seal/holder/abc/index.html',
            'api.wildanfrananda.my.id',
          ),
          isTrue,
        );
        expect(HolderRuntime.shouldAllowUrl('about:blank', 'api.test'), isTrue);
        expect(
          HolderRuntime.shouldAllowUrl(
            'https://evil.example/steal',
            'api.wildanfrananda.my.id',
          ),
          isFalse,
        );
        expect(
          HolderRuntime.shouldAllowUrl(
            'http://api.wildanfrananda.my.id/holder',
            'api.wildanfrananda.my.id',
          ),
          isFalse,
        );
      },
    );

    test('HolderAnswers ignores malformed JSON without throwing', () {
      final HolderAnswers answers = new HolderAnswers();
      expect(() => answers.received('{malformed'), returnsNormally);
    });
  });

  group('OrderDisplayX formatting', () {
    test('formats titles, addresses, tiers, and IDR/USD shipping fees', () {
      final Order order = new Order(
        id: const OrderId(12),
        orderNumber: 'ORD-2026-012',
        awbNumber: 'KX-12',
        status: OrderStatus.pickedUp,
        weightKg: 2,
        pickup: const LatLng(latitude: -6.1754, longitude: 106.8272),
        dropoff: const LatLng(latitude: -6.2297, longitude: 106.8295),
        pickupAddress: 'Jl. Thamrin No. 1',
        dropoffAddress: 'Jl. Senopati No. 8',
        shippingServiceTier: 'same_day',
        shippingFeeMinor: 2500000,
        shippingFeeCurrency: 'IDR',
        assignedAt: DateTime.utc(2026),
      );

      final AppLocalizations en = lookupAppLocalizations(const Locale('en'));
      final AppLocalizations id = lookupAppLocalizations(const Locale('id'));

      expect(order.localizedTitle(en), 'ORD-2026-012');
      expect(order.status.localizedLabel(en), 'Picked up');
      expect(order.status.localizedLabel(id), 'Diambil');
      expect(order.pickupSummary, 'Jl. Thamrin No. 1');
      expect(order.dropoffSummary, 'Jl. Senopati No. 8');
      expect(order.localizedServiceTier(en), 'Same Day');
      expect(order.localizedServiceTier(id), 'Hari Sama');
      expect(order.formattedShippingFee, 'Rp 25,000');

      final Order fallback = new Order(
        id: const OrderId(99),
        awbNumber: 'KX-99',
        status: OrderStatus.assigned,
        weightKg: 1,
        pickup: const LatLng(latitude: -6.1, longitude: 106.8),
        dropoff: const LatLng(latitude: -6.2, longitude: 106.9),
        shippingFeeMinor: 1250,
        shippingFeeCurrency: 'USD',
        assignedAt: DateTime.utc(2026),
      );

      expect(fallback.localizedTitle(en), 'KX-99');
      expect(fallback.pickupSummary, '-6.10000, 106.80000');
      expect(fallback.formattedShippingFee, 'USD 12.50');
    });
  });

  group('B7 backend endpoints in repositories', () {
    test(
      'CredentialRepositoryImpl.current recovers latest credential when vault is empty',
      () async {
        FlutterSecureStorage.setMockInitialValues(<String, String>{});
        final _MockSealApi api = new _MockSealApi();
        final _MockTokens tokens = new _MockTokens();
        final _MockRenewer renewer = new _MockRenewer();
        final _MockRuntime runtime = new _MockRuntime();
        final HolderVault vault = new HolderVault(const FlutterSecureStorage());
        final CredentialRepositoryImpl sut = new CredentialRepositoryImpl(
          api,
          tokens,
          renewer,
          vault,
          runtime,
        );

        when(tokens.read).thenAnswer(
          (_) async => const DriverSession(
            courierPrincipalId: CourierPrincipalId('p-1'),
            token: 'access-1',
            refreshToken: 'refresh-1',
          ),
        );
        when(() => api.latestCredential('Bearer access-1')).thenAnswer(
          (_) async => <String, dynamic>{
            'id': '0b0e7f6e-1b7a-4c5e-9c1e-1f2a3b4c5d6e',
            'status': 'pending',
            'issueDay': 20760,
            'credential': <String, dynamic>{
              'classId': 'ab' * 32,
              'attributes': <String>['120', '470', '95', '20760'],
              'salt': 'cd' * 32,
            },
            'holderPublicKey': '987654321',
            'registry': null,
          },
        );

        final Result<CourierCredential?> res = await sut.current();

        expect((res as Ok<CourierCredential?>).value?.deliveries, 120);
        expect(await vault.credential(), isNotNull);
        verify(() => api.latestCredential('Bearer access-1')).called(1);
      },
    );

    test(
      'OrderRepositoryImpl parses activeOrders snapshot, dispatches page, and PNG signature bytes',
      () async {
        final _MockChannel channel = new _MockChannel();
        final _MockUploader uploader = new _MockUploader();
        final _MockDrafts drafts = new _MockDrafts();
        final _MockPicker picker = new _MockPicker();
        final _MockDriverApi api = new _MockDriverApi();
        final _MockTokens tokens = new _MockTokens();
        final _MockRenewer renewer = new _MockRenewer();
        final StreamController<ChannelEvent> events =
            new StreamController<ChannelEvent>.broadcast();
        addTearDown(events.close);

        const CourierPrincipalId courier = CourierPrincipalId('c-1');
        registerFallbackValue(courier);
        registerFallbackValue(const OrderId(0));

        when(() => channel.events).thenAnswer((_) => events.stream);
        when(() => channel.courierPrincipalId).thenReturn(courier);
        when(
          () => drafts.keepSignature(any(), any(), any()),
        ).thenAnswer((_) async {});
        when(tokens.read).thenAnswer(
          (_) async => const DriverSession(
            courierPrincipalId: courier,
            token: 'tok-1',
            refreshToken: 'ref-1',
          ),
        );

        final Map<String, dynamic> orderOne = <String, dynamic>{
          'id': 10,
          'orderNumber': 'ORD-10',
          'awbNumber': 'KX-10',
          'status': 'assigned',
          'weightKg': 2,
          'pickup': <String, dynamic>{'latitude': -6.1, 'longitude': 106.8},
          'dropoff': <String, dynamic>{'latitude': -6.2, 'longitude': 106.9},
          'pickupAddress': 'Jl. A',
          'dropoffAddress': 'Jl. B',
          'merchantStoreName': 'Store A',
          'recipientName': 'Recipient B',
          'shippingServiceTier': 'instant',
          'shippingFeeMinor': 1500000,
          'shippingFeeCurrency': 'IDR',
          'assignedAt': '2026-12-30T08:00:00Z',
        };

        when(
          () => api.dispatches(
            'Bearer tok-1',
            status: 'all',
            limit: 10,
            before: null,
          ),
        ).thenAnswer(
          (_) async => <String, dynamic>{
            'data': <dynamic>[orderOne],
            'nextCursor': 9,
          },
        );

        final OrderRepositoryImpl sut = new OrderRepositoryImpl(
          channel,
          uploader,
          drafts,
          picker,
          api,
          tokens,
          renewer,
        );

        final Result<CourierDispatchPage> page = await sut.listDispatches(
          status: 'all',
          limit: 10,
        );
        final CourierDispatchPage value =
            (page as Ok<CourierDispatchPage>).value;
        expect(value.orders, hasLength(1));
        expect(value.orders.single.pickupAddress, 'Jl. A');
        expect(value.orders.single.shippingFeeMinor, 1500000);
        expect(value.nextCursor, 9);

        final List<JobUpdate> seen = <JobUpdate>[];
        final StreamSubscription<JobUpdate> sub = sut.watchJobs().listen(
          seen.add,
        );
        await Future<void>.delayed(Duration.zero);
        events.add(
          new ChannelEvent('matching.job.snapshot', <String, dynamic>{
            'dutyStatus': 'busy',
            'activeOrder': orderOne,
            'activeOrders': <dynamic>[orderOne],
          }),
        );
        await Future<void>.delayed(Duration.zero);
        await sub.cancel();

        final JobActive active = seen.single as JobActive;
        expect(active.activeOrders, hasLength(1));
        expect(active.order.merchantStoreName, 'Store A');

        final Uint8List png = new Uint8List.fromList(<int>[
          0x89,
          0x50,
          0x4E,
          0x47,
          0x0D,
          0x0A,
          0x1A,
          0x0A,
          0x00,
          0x01,
        ]);
        final Result<String> sig = await sut.attachPodSignature(
          const OrderId(10),
          png,
        );
        expect(
          (sig as Ok<String>).value,
          'data:image/png;base64,${base64Encode(png)}',
        );

        final Result<String> badSig = await sut.attachPodSignature(
          const OrderId(10),
          new Uint8List.fromList(<int>[1, 2, 3]),
        );
        expect((badSig as Err<String>).failure, isA<PodPhotoFailure>());
      },
    );

    test(
      'OrderRepositoryImpl.listDispatches maps 403 pending_approval',
      () async {
        final _MockChannel channel = new _MockChannel();
        final _MockUploader uploader = new _MockUploader();
        final _MockDrafts drafts = new _MockDrafts();
        final _MockPicker picker = new _MockPicker();
        final _MockDriverApi api = new _MockDriverApi();
        final _MockTokens tokens = new _MockTokens();
        final _MockRenewer renewer = new _MockRenewer();

        when(tokens.read).thenAnswer(
          (_) async => const DriverSession(
            courierPrincipalId: CourierPrincipalId('c-1'),
            token: 'tok-1',
            refreshToken: 'ref-1',
          ),
        );
        when(
          () => api.dispatches(
            any(),
            status: any(named: 'status'),
            limit: any(named: 'limit'),
            before: any(named: 'before'),
          ),
        ).thenThrow(
          new DioException(
            requestOptions: new RequestOptions(
              path: '/api/v1/matching/driver/dispatches',
            ),
            response: new Response<Map<String, dynamic>>(
              requestOptions: new RequestOptions(
                path: '/api/v1/matching/driver/dispatches',
              ),
              statusCode: 403,
              data: <String, dynamic>{'error': 'pending_approval'},
            ),
          ),
        );

        final OrderRepositoryImpl sut = new OrderRepositoryImpl(
          channel,
          uploader,
          drafts,
          picker,
          api,
          tokens,
          renewer,
        );

        final Result<CourierDispatchPage> res = await sut.listDispatches();
        expect(
          (res as Err<CourierDispatchPage>).failure,
          isA<PendingApprovalFailure>(),
        );
      },
    );
  });
}
