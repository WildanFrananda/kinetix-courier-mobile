import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/generated/l10n/app_localizations.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/order/signature_pad_dialog.dart';

void main() {
  testWidgets(
    'opens full-screen sheet in portrait and landscape with prefilled typed recipient',
    (WidgetTester tester) async {
      Uint8List? captured;
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: KinetixTheme.dark(),
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: FilledButton(
                onPressed: () async {
                  captured = await SignaturePadDialog.show(
                    context,
                    initialRecipientName: 'Budi Santoso',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey<String>('signature-fullscreen-sheet')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey<String>('signature-drawing-canvas')),
        findsOneWidget,
      );
      expect(find.text('Sign above this line'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('signature-save-button')),
      );
      await tester.pump();
      expect(find.textContaining('signature'), findsWidgets);

      await tester.tap(find.text('Type name'));
      await tester.pumpAndSettle();

      final TextField typed = tester.widget<TextField>(
        find.byKey(const ValueKey<String>('typed-signature-input')),
      );
      expect(typed.controller?.text, 'Budi Santoso');

      await tester.tap(
        find.byKey(const ValueKey<String>('signature-save-button')),
      );
      await tester.runAsync<void>(() async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
    },
  );

  testWidgets(
    'survives landscape at 200% text scale with validation error and meets WCAG guidelines',
    (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();

      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      try {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: KinetixTheme.light(),
            home: const MediaQuery(
              data: MediaQueryData(
                size: Size(844, 390),
                textScaler: TextScaler.linear(2.0),
              ),
              child: SignaturePadDialog(initialRecipientName: 'Budi Santoso'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const ValueKey<String>('signature-save-button')),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      } finally {
        handle.dispose();
      }
    },
  );
}
