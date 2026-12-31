import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_notification_banner.dart';

void main() {
  testWidgets(
    'renders copy, invokes callbacks, and passes WCAG guidelines across all themes and 200% scale',
    (WidgetTester tester) async {
      int actions = 0;
      int dismissals = 0;

      final List<(ThemeData, double, Size)> cases = <(ThemeData, double, Size)>[
        (KinetixTheme.dark(), 1.0, const Size(412, 915)),
        (KinetixTheme.light(), 1.0, const Size(412, 915)),
        (KinetixTheme.highContrastLight(), 2.0, const Size(360, 800)),
        (KinetixTheme.highContrastDark(), 2.0, const Size(360, 800)),
      ];

      for (final (ThemeData theme, double scale, Size size) in cases) {
        final SemanticsHandle handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              home: MediaQuery(
                data: MediaQueryData(
                  size: size,
                  textScaler: TextScaler.linear(scale),
                ),
                child: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: KinetixNotificationBanner(
                      title: 'Enable dispatch & call alerts',
                      body: 'Allow notifications to wake this phone.',
                      actionLabel: 'Enable alerts',
                      dismissTooltip: 'Dismiss notification reminder',
                      onAction: () => actions++,
                      onDismiss: () => dismissals++,
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pump();

          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        } finally {
          handle.dispose();
        }
      }

      await tester.tap(
        find.byKey(const ValueKey<String>('notification-prompt-action-button')),
      );
      await tester.tap(
        find.byKey(
          const ValueKey<String>('notification-prompt-dismiss-button'),
        ),
      );

      expect(actions, 1);
      expect(dismissals, 1);
    },
  );
}
