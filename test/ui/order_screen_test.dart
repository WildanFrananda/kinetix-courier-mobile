import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/order/order_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_copy_button.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_signature_thumbnail.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_slide_to_confirm.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockVm extends Mock implements OrderViewModel {
  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  bool get hasListeners => false;
}

const String _validPngDataUri =
    'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

Order _order(OrderStatus status) => new Order(
  id: const OrderId(5),
  orderNumber: 'ORD-2026-0005',
  awbNumber: 'KX-0005',
  status: status,
  weightKg: 1,
  pickup: const LatLng(latitude: 1, longitude: 2),
  dropoff: const LatLng(latitude: 3, longitude: 4),
  assignedAt: DateTime.utc(2026, 12, 30, 8),
  deliveredAt: status == OrderStatus.delivered
      ? DateTime.utc(2026, 12, 30, 9, 15)
      : null,
  podPhotoUrl: status == OrderStatus.delivered
      ? 'https://storage.kinetix.test/pod/5.jpg'
      : null,
  podSignature: status == OrderStatus.delivered ? _validPngDataUri : null,
);

Future<void> _pump(WidgetTester tester, OrderViewModel vm, Order order) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: KinetixTheme.light().copyWith(
        splashFactory: InkRipple.splashFactory,
      ),
      home: ChangeNotifierProvider<OrderViewModel>.value(
        value: vm,
        child: OrderScreen(order: order),
      ),
    ),
  );
}

void main() {
  late _MockVm vm;

  setUpAll(() {
    registerFallbackValue(_order(OrderStatus.assigned));
  });

  setUp(() {
    vm = new _MockVm();
    when(() => vm.bind(any())).thenAnswer((_) async {});
    when(() => vm.pickup()).thenAnswer((_) async {});
    when(() => vm.delivered()).thenAnswer((_) async {});
    when(() => vm.back()).thenAnswer((_) async {});
    when(() => vm.podPhotoUrl).thenReturn(null);
    when(() => vm.podSignature).thenReturn(null);
    when(() => vm.photoUploading).thenReturn(false);
    when(() => vm.canDeliver).thenReturn(false);
  });

  testWidgets(
    'assigned enables pickup slider, resists accidental tap, commits on slide',
    (WidgetTester tester) async {
      final Order order = _order(OrderStatus.assigned);
      when(() => vm.state).thenReturn(new OrderShowing(order));
      await _pump(tester, vm, order);

      final Finder sliderFinder = find.byKey(
        const ValueKey<String>('order-pickup-slider'),
      );
      expect(sliderFinder, findsOneWidget);
      expect(
        tester.widget<KinetixSlideToConfirm>(sliderFinder).enabled,
        isTrue,
      );
      expect(find.text('Mark as Delivered'), findsNothing);

      await tester.tap(sliderFinder);
      await tester.pumpAndSettle();
      verifyNever(() => vm.pickup());
      expect(find.text('Cancel'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => vm.pickup());

      await tester.drag(
        sliderFinder,
        Offset(tester.getSize(sliderFinder).width, 0),
      );
      await tester.pumpAndSettle();
      verify(() => vm.pickup()).called(1);
    },
  );

  testWidgets('cancelled shows message and back button', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const OrderCancelled());
    await _pump(tester, vm, _order(OrderStatus.assigned));
    expect(find.text('Order cancelled'), findsOneWidget);
    await tester.tap(find.text('Back'));
    verify(() => vm.back()).called(1);
  });

  testWidgets('a job taken off the courier says so', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const OrderUnassigned());
    await _pump(tester, vm, _order(OrderStatus.assigned));

    expect(find.text('Dispatch has taken this job off you'), findsOneWidget);
  });

  testWidgets('a job that ended while away is not called cancelled', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const OrderNoLongerActive());
    await _pump(tester, vm, _order(OrderStatus.assigned));

    expect(find.text('This job is no longer active for you'), findsOneWidget);
    expect(find.text('Order cancelled'), findsNothing);
  });

  testWidgets(
    'a picked-up job cannot be delivered until photo and signature exist',
    (WidgetTester tester) async {
      final Order order = _order(OrderStatus.pickedUp);
      when(() => vm.state).thenReturn(new OrderShowing(order));
      await _pump(tester, vm, order);

      final Finder sliderFinder = find.byKey(
        const ValueKey<String>('order-deliver-slider'),
      );
      expect(
        tester.widget<KinetixSlideToConfirm>(sliderFinder).enabled,
        isFalse,
      );
      expect(
        find.textContaining('signature are both required'),
        findsOneWidget,
      );

      await tester.drag(
        sliderFinder,
        Offset(tester.getSize(sliderFinder).width, 0),
      );
      await tester.pump();
      verifyNever(() => vm.delivered());
    },
  );

  testWidgets(
    'a picked-up job with photo and signature shows previews and commits delivery on slide',
    (WidgetTester tester) async {
      final Order order = _order(OrderStatus.pickedUp);
      when(() => vm.state).thenReturn(
        new OrderShowing(
          order,
          podPhotoUrl: 'https://storage.kinetix.test/pod/5.jpg',
          podSignature: _validPngDataUri,
        ),
      );
      await _pump(tester, vm, order);

      expect(find.text('Preview photo'), findsOneWidget);
      expect(find.byType(KinetixSignatureThumbnail), findsOneWidget);

      final Finder sliderFinder = find.byKey(
        const ValueKey<String>('order-deliver-slider'),
      );
      expect(
        tester.widget<KinetixSlideToConfirm>(sliderFinder).enabled,
        isTrue,
      );
      await tester.drag(
        sliderFinder,
        Offset(tester.getSize(sliderFinder).width, 0),
      );
      await tester.pumpAndSettle();
      verify(() => vm.delivered()).called(1);
    },
  );

  testWidgets(
    'delivered order shows read-only banner, copy waybill button, and archived POD',
    (WidgetTester tester) async {
      final Order order = _order(OrderStatus.delivered);
      when(() => vm.state).thenReturn(
        new OrderShowing(
          order,
          podPhotoUrl: order.podPhotoUrl,
          podSignature: order.podSignature,
        ),
      );
      await _pump(tester, vm, order);

      expect(
        find.text('Delivery completed. Proof of delivery is archived below.'),
        findsOneWidget,
      );
      expect(find.byType(KinetixSlideToConfirm), findsNothing);
      expect(find.byType(KinetixCopyButton), findsOneWidget);
      expect(find.byType(KinetixSignatureThumbnail), findsOneWidget);
      expect(find.text('Assigned'), findsOneWidget);
    },
  );

  testWidgets(
    'active picked-up photo preview renders local captured bytes without hitting private S3 URL',
    (WidgetTester tester) async {
      final Uint8List onePxPng = Uint8List.fromList(<int>[
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0x00,
        0x00,
        0x00,
        0x0D,
        0x49,
        0x48,
        0x44,
        0x52,
        0x00,
        0x00,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x01,
        0x08,
        0x06,
        0x00,
        0x00,
        0x00,
        0x1F,
        0x15,
        0xC4,
        0x89,
        0x00,
        0x00,
        0x00,
        0x0A,
        0x49,
        0x44,
        0x41,
        0x54,
        0x78,
        0x9C,
        0x63,
        0x00,
        0x01,
        0x00,
        0x00,
        0x05,
        0x00,
        0x01,
        0x0D,
        0x0A,
        0x2D,
        0xB4,
        0x00,
        0x00,
        0x00,
        0x00,
        0x49,
        0x45,
        0x4E,
        0x44,
        0xAE,
        0x42,
        0x60,
        0x82,
      ]);
      final Order order = _order(OrderStatus.pickedUp);
      when(() => vm.state).thenReturn(
        new OrderShowing(
          order,
          podPhotoUrl: 'https://private.bucket.test/orders/5/photo.jpg',
          localPodPhotoBytes: onePxPng,
        ),
      );
      await _pump(tester, vm, order);

      await tester.ensureVisible(find.text('Preview photo'));
      await tester.tap(find.text('Preview photo'));
      await tester.pumpAndSettle();

      final Image previewImage = tester.widget<Image>(find.byType(Image));
      expect(previewImage.image, isA<MemoryImage>());
    },
  );
}
