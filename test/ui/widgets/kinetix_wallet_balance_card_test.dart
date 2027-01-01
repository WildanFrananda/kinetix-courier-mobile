import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton_box.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_wallet_balance_card.dart';

void main() {
  Widget buildCard({
    required bool hidden,
    required bool loading,
    required VoidCallback onToggleVisibility,
    String? availableFormatted,
    String? pendingFormatted,
    String? errorMessage,
    VoidCallback? onRetry,
  }) {
    return MaterialApp(
      theme: KinetixTheme.dark(),
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: KinetixWalletBalanceCard(
            sectionLabel: 'Courier wallet',
            availableLabel: 'Available balance',
            pendingLabel: 'Pending settlement',
            hiddenMask: '••••••••',
            hideBalanceTooltip: 'Hide balance',
            showBalanceTooltip: 'Show balance',
            balanceHiddenSemantics: 'Wallet balance hidden',
            retryLabel: 'Retry',
            loadingSemantics: 'Loading wallet balance',
            hidden: hidden,
            loading: loading,
            availableFormatted: availableFormatted,
            pendingFormatted: pendingFormatted,
            errorMessage: errorMessage,
            onToggleVisibility: onToggleVisibility,
            onRetry: onRetry,
          ),
        ),
      ),
    );
  }

  testWidgets(
    'renders available and pending amounts and toggles privacy mask',
    (WidgetTester tester) async {
      int toggled = 0;

      await tester.pumpWidget(
        buildCard(
          hidden: false,
          loading: false,
          availableFormatted: 'Rp 245,000',
          pendingFormatted: 'Rp 30,000',
          onToggleVisibility: () => toggled++,
        ),
      );

      expect(find.text('Rp 245,000'), findsOneWidget);
      expect(find.text('Rp 30,000'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('wallet-visibility-toggle')),
      );
      expect(toggled, 1);

      await tester.pumpWidget(
        buildCard(
          hidden: true,
          loading: false,
          availableFormatted: 'Rp 245,000',
          pendingFormatted: 'Rp 30,000',
          onToggleVisibility: () => toggled++,
        ),
      );

      expect(find.text('Rp 245,000'), findsNothing);
      expect(find.text('••••••••'), findsNWidgets(2));
    },
  );

  testWidgets('renders skeleton while loading without cached balance', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      buildCard(hidden: false, loading: true, onToggleVisibility: () {}),
    );

    expect(find.byType(KinetixSkeletonBox), findsNWidgets(2));
  });

  testWidgets('renders error banner and retry button on load failure', (
    WidgetTester tester,
  ) async {
    int retried = 0;

    await tester.pumpWidget(
      buildCard(
        hidden: false,
        loading: false,
        errorMessage: 'Wallet unavailable',
        onToggleVisibility: () {},
        onRetry: () => retried++,
      ),
    );

    expect(find.text('Wallet unavailable'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retried, 1);
  });

  testWidgets(
    'meets WCAG tap target, label, and contrast guidelines across states',
    (WidgetTester tester) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          buildCard(
            hidden: false,
            loading: false,
            availableFormatted: 'Rp 245,000',
            pendingFormatted: 'Rp 30,000',
            errorMessage: 'Refresh failed',
            onToggleVisibility: () {},
            onRetry: () {},
          ),
        );

        expect(find.text('Retry'), findsOneWidget);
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
