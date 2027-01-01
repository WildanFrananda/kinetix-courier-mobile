import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/services/device/maps_launcher.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrders extends Mock implements OrderRepository {}

class _MockMaps extends Mock implements MapsLauncher {}

class _MockChat extends Mock implements ChatRepository {}

Order _order(OrderStatus status) => new Order(
  id: const OrderId(5),
  status: status,
  weightKg: 1,
  pickup: const LatLng(latitude: 1, longitude: 2),
  dropoff: const LatLng(latitude: 3, longitude: 4),
  assignedAt: DateTime.utc(2026),
);

Future<void> pump() => Future<void>.delayed(Duration.zero);

void main() {
  late _MockOrders orders;
  late _MockMaps maps;
  late _MockChat chat;
  late AppRouterState router;
  late OrderViewModel sut;
  late StreamController<JobUpdate> jobCtrl;

  setUpAll(() => registerFallbackValue(const OrderId(0)));

  setUp(() {
    orders = new _MockOrders();
    maps = new _MockMaps();
    chat = new _MockChat();
    router = new AppRouterState();
    jobCtrl = StreamController<JobUpdate>.broadcast();
    when(() => orders.watchJobs()).thenAnswer((_) => jobCtrl.stream);
    when(
      () => orders.proofDraft(any()),
    ).thenAnswer((_) async => const DeliveryProofDraft());
    when(() => orders.keepSignature(any(), any())).thenAnswer((_) async {});
    when(() => orders.discardProofDraft(any())).thenAnswer((_) async {});
    when(
      () => orders.pickup(any()),
    ).thenAnswer((_) async => const Ok<Unit>(Unit.unit));
    when(
      () => orders.delivered(
        any(),
        podPhotoUrl: any(named: 'podPhotoUrl'),
        podSignature: any(named: 'podSignature'),
      ),
    ).thenAnswer((_) async => const Ok<Unit>(Unit.unit));

    when(() => orders.attachPodPhoto(any(), any())).thenAnswer(
      (_) async =>
          const Ok<String>('https://storage.test/kinetix-pod/pod/5/a.jpg'),
    );

    sut = new OrderViewModel(router, orders, maps, chat);
  });

  tearDown(() async {
    await jobCtrl.close();
  });

  const String signature = 'data:image/png;base64,AAAA';

  test(
    'openMerchantChat opens conversation and navigates to ChatThreadRoute',
    () async {
      when(
        () => chat.openConversation(
          counterpartPrincipalId: 'merchant-1',
          orderNumber: 'ORD-5',
        ),
      ).thenAnswer(
        (_) async => const Ok<ChatConversation>(
          ChatConversation(
            id: 'conv-m1',
            counterpart: 'merchant-1',
            orderNumber: 'ORD-5',
            startedAtEpochMillis: 1000,
            unreadCount: 0,
            counterpartOnline: true,
          ),
        ),
      );

      sut.bind(
        _order(OrderStatus.assigned).copyWith(
          orderNumber: 'ORD-5',
          merchantPrincipalId: 'merchant-1',
          merchantStoreName: 'Kinetix Store',
        ),
      );
      await sut.openMerchantChat(fallbackLabel: 'Merchant');

      expect(router.stack.last, isA<ChatThreadRoute>());
      final ChatThreadRoute route = router.stack.last as ChatThreadRoute;
      expect(route.conversationId, 'conv-m1');
      expect(route.counterpartLabel, 'Kinetix Store');
      expect(route.orderNumber, 'ORD-5');
    },
  );

  test(
    'openBuyerChat opens conversation and navigates to ChatThreadRoute',
    () async {
      when(
        () => chat.openConversation(
          counterpartPrincipalId: 'buyer-1',
          orderNumber: 'ORD-5',
        ),
      ).thenAnswer(
        (_) async => const Ok<ChatConversation>(
          ChatConversation(
            id: 'conv-b1',
            counterpart: 'buyer-1',
            orderNumber: 'ORD-5',
            startedAtEpochMillis: 1000,
            unreadCount: 0,
            counterpartOnline: false,
          ),
        ),
      );

      sut.bind(
        _order(OrderStatus.pickedUp).copyWith(
          orderNumber: 'ORD-5',
          customerPrincipalId: 'buyer-1',
          recipientName: 'Siti Rahma',
        ),
      );
      await sut.openBuyerChat(fallbackLabel: 'Buyer');

      expect(router.stack.last, isA<ChatThreadRoute>());
      final ChatThreadRoute route = router.stack.last as ChatThreadRoute;
      expect(route.conversationId, 'conv-b1');
      expect(route.counterpartLabel, 'Siti Rahma');
    },
  );

  test('bind seeds OrderShowing', () {
    sut.bind(_order(OrderStatus.assigned));
    expect(sut.state, isA<OrderShowing>());
    expect((sut.state as OrderShowing).order.id.value, 5);
  });

  test('pickup ok clears error', () async {
    sut.bind(_order(OrderStatus.assigned));
    await sut.pickup();
    final OrderShowing state = sut.state as OrderShowing;
    expect(state.submitting, isFalse);
    expect(state.error, isNull);
    verify(() => orders.pickup(const OrderId(5))).called(1);
  });

  test('pickup failure surfaces error', () async {
    when(() => orders.pickup(any())).thenAnswer(
      (_) async => const Err<Unit>(ChannelFailure('invalid_transition')),
    );
    sut.bind(_order(OrderStatus.assigned));
    await sut.pickup();
    expect((sut.state as OrderShowing).error, isA<ChannelFailure>());
  });

  test('delivered ok pops the route', () async {
    router.push(new OrderRoute(order: _order(OrderStatus.pickedUp)));
    sut.bind(_order(OrderStatus.pickedUp));
    await sut.attachPhoto('/tmp/photo.jpg');
    await sut.setPodSignature(signature);
    await sut.delivered();
    expect(router.stack.last, isA<SplashRoute>());
  });

  test('a delivery cannot be marked before its photo is uploaded', () async {
    sut.bind(_order(OrderStatus.pickedUp));

    expect(sut.canDeliver, isFalse);
    await sut.delivered();

    verifyNever(
      () => orders.delivered(
        any(),
        podPhotoUrl: any(named: 'podPhotoUrl'),
        podSignature: any(named: 'podSignature'),
      ),
    );
  });

  test('the uploaded photo is what the delivery names', () async {
    final Uint8List localJpeg = Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF, 1]);
    when(
      () => orders.cachedPodPhotoBytes(const OrderId(5)),
    ).thenReturn(localJpeg);
    sut.bind(_order(OrderStatus.pickedUp));

    await sut.attachPhoto('/tmp/photo.jpg');
    expect((sut.state as OrderShowing).localPodPhotoBytes, localJpeg);
    await sut.setPodSignature(signature);
    expect((sut.state as OrderShowing).localPodPhotoBytes, localJpeg);

    expect(sut.canDeliver, isTrue);
    await sut.delivered();
    verify(
      () => orders.delivered(
        const OrderId(5),
        podPhotoUrl: 'https://storage.test/kinetix-pod/pod/5/a.jpg',
        podSignature: signature,
      ),
    ).called(1);
  });

  test(
    'a photo that could not be uploaded leaves the delivery locked',
    () async {
      when(
        () => orders.attachPodPhoto(any(), any()),
      ).thenAnswer((_) async => const Err<String>(PodPhotoFailure()));
      sut.bind(_order(OrderStatus.pickedUp));

      await sut.attachPhoto('/tmp/photo.jpg');

      expect(sut.canDeliver, isFalse);
      expect((sut.state as OrderShowing).error, isA<PodPhotoFailure>());
    },
  );

  test('server cancel switches to OrderCancelled', () async {
    sut.bind(_order(OrderStatus.assigned));
    await pump();
    jobCtrl.add(const JobCancelled(OrderId(5)));
    await pump();
    expect(sut.state, isA<OrderCancelled>());
    verify(() => orders.discardProofDraft(const OrderId(5))).called(1);
  });

  test('the cancellation of another job changes nothing here', () async {
    sut.bind(_order(OrderStatus.assigned));
    await pump();
    jobCtrl.add(const JobCancelled(OrderId(9)));
    await pump();
    expect(sut.state, isA<OrderShowing>());
  });

  test(
    'an active_order for another job never reads as a cancellation',
    () async {
      sut.bind(_order(OrderStatus.assigned));
      await pump();

      jobCtrl.add(
        new JobActive(
          new Order(
            id: const OrderId(9),
            status: OrderStatus.assigned,
            weightKg: 2,
            pickup: const LatLng(latitude: 1, longitude: 2),
            dropoff: const LatLng(latitude: 3, longitude: 4),
            assignedAt: DateTime.utc(2026),
          ),
        ),
      );
      await pump();

      expect((sut.state as OrderShowing).order.id, const OrderId(5));
    },
  );

  test(
    'no active job at all says the job is no longer active, not cancelled',
    () async {
      sut.bind(_order(OrderStatus.assigned));
      await pump();

      jobCtrl.add(const JobNone());
      await pump();

      expect(sut.state, isA<OrderNoLongerActive>());
    },
  );

  test(
    'a proof taken before the app restarted is restored for the job',
    () async {
      when(() => orders.proofDraft(const OrderId(5))).thenAnswer(
        (_) async => const DeliveryProofDraft(
          photoUrl: 'https://storage.test/kinetix-pod/pod/5/a.jpg',
          signature: signature,
        ),
      );

      sut.bind(_order(OrderStatus.pickedUp));
      await pump();

      expect(sut.podPhotoUrl, 'https://storage.test/kinetix-pod/pod/5/a.jpg');
      expect(sut.podSignature, signature);
      expect(sut.canDeliver, isTrue);
    },
  );

  test('a signature is kept for the job as soon as it is drawn', () async {
    sut.bind(_order(OrderStatus.pickedUp));

    await sut.setPodSignature(signature);

    verify(() => orders.keepSignature(const OrderId(5), signature)).called(1);
  });

  test('a delivery answered after the screen closed touches nothing', () async {
    final Completer<Result<Unit>> answer = new Completer<Result<Unit>>();
    when(
      () => orders.delivered(
        any(),
        podPhotoUrl: any(named: 'podPhotoUrl'),
        podSignature: any(named: 'podSignature'),
      ),
    ).thenAnswer((_) => answer.future);
    router.push(new OrderRoute(order: _order(OrderStatus.pickedUp)));
    sut.bind(_order(OrderStatus.pickedUp));
    await sut.attachPhoto('/tmp/photo.jpg');
    await sut.setPodSignature(signature);

    final Future<void> delivering = sut.delivered();
    sut.dispose();
    answer.complete(const Err<Unit>(NetworkFailure()));
    await delivering;

    expect(router.stack.last, isA<OrderRoute>());
  });

  test('a delivery cannot be marked without the signature', () async {
    sut.bind(_order(OrderStatus.pickedUp));

    await sut.attachPhoto('/tmp/photo.jpg');

    expect(sut.canDeliver, isFalse);
    await sut.delivered();
    verifyNever(
      () => orders.delivered(
        any(),
        podPhotoUrl: any(named: 'podPhotoUrl'),
        podSignature: any(named: 'podSignature'),
      ),
    );
  });

  test('a job dispatch takes off the courier says so', () async {
    sut.bind(_order(OrderStatus.assigned));
    await pump();

    jobCtrl
      ..add(const JobUnassigned(OrderId(5)))
      ..add(const JobNone());
    await pump();

    expect(sut.state, isA<OrderUnassigned>());
  });

  test('another job taken off the courier changes nothing here', () async {
    sut.bind(_order(OrderStatus.assigned));
    await pump();

    jobCtrl.add(const JobUnassigned(OrderId(9)));
    await pump();

    expect(sut.state, isA<OrderShowing>());
  });

  test('an update to this job is shown', () async {
    sut.bind(_order(OrderStatus.assigned));
    await pump();

    jobCtrl.add(new JobActive(_order(OrderStatus.pickedUp)));
    await pump();

    expect((sut.state as OrderShowing).order.status, OrderStatus.pickedUp);
  });

  test(
    'delivered order retains archived POD and ignores live JobNone',
    () async {
      final Order archived = new Order(
        id: const OrderId(99),
        orderNumber: 'ORD-2026-0099',
        status: OrderStatus.delivered,
        weightKg: 2,
        pickup: const LatLng(latitude: -6.17, longitude: 106.82),
        dropoff: const LatLng(latitude: -6.22, longitude: 106.83),
        assignedAt: DateTime.utc(2026, 12, 30, 8),
        deliveredAt: DateTime.utc(2026, 12, 30, 9),
        podPhotoUrl: 'https://storage.kinetix.test/pod/99.jpg',
        podSignature: 'data:image/png;base64,AA==',
      );

      sut.bind(archived);
      await pump();

      jobCtrl.add(const JobNone());
      await pump();

      expect(sut.state, isA<OrderShowing>());
      final OrderShowing showing = sut.state as OrderShowing;
      expect(showing.order.status, OrderStatus.delivered);
      expect(showing.podPhotoUrl, 'https://storage.kinetix.test/pod/99.jpg');
      expect(showing.podSignature, 'data:image/png;base64,AA==');
    },
  );
}
