import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_slide_to_confirm.dart';

void main() {
  testWidgets(
    'partial drag snaps back without firing, full drag confirms once',
    (WidgetTester tester) async {
      int confirmed = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: KinetixTheme.dark(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: KinetixSlideToConfirm(
                label: 'Mark as Picked Up',
                hint: 'Slide right to confirm pickup',
                onConfirmed: () => confirmed++,
              ),
            ),
          ),
        ),
      );

      final Finder slider = find.byType(KinetixSlideToConfirm);
      final double width = tester.getSize(slider).width;
      await tester.drag(slider, const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 0);

      await tester.drag(slider, Offset(width, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);

      await tester.drag(slider, Offset(width, 0));
      await tester.pumpAndSettle();
      expect(confirmed, 1);
    },
  );

  testWidgets(
    'disabled slider ignores drag and busy slider shows dots loader',
    (WidgetTester tester) async {
      int confirmed = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: KinetixTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: KinetixSlideToConfirm(
                label: 'Mark as Delivered',
                enabled: false,
                onConfirmed: () => confirmed++,
              ),
            ),
          ),
        ),
      );

      await tester.drag(
        find.byType(KinetixSlideToConfirm),
        const Offset(500, 0),
      );
      await tester.pump();
      expect(confirmed, 0);

      await tester.pumpWidget(
        MaterialApp(
          theme: KinetixTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: KinetixSlideToConfirm(
                label: 'Mark as Delivered',
                busy: true,
                busySemanticsLabel: 'Submitting delivery',
                onConfirmed: () => confirmed++,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(KinetixDotsLoader), findsOneWidget);
    },
  );

  testWidgets('exposes accessible tap action for switch/screen-reader users', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();

    try {
      int confirmed = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: KinetixTheme.light(),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: KinetixSlideToConfirm(
                label: 'Mark as Picked Up',
                onConfirmed: () => confirmed++,
              ),
            ),
          ),
        ),
      );

      tester.semantics.tap(find.semantics.byLabel('Mark as Picked Up'));
      await tester.pump();

      expect(confirmed, 1);
    } finally {
      handle.dispose();
    }
  });
}
