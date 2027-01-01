import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_pull_to_refresh.dart';

void main() {
  testWidgets(
    'triggers onRefresh when pulled past threshold from empty viewport area',
    (WidgetTester tester) async {
      int refreshes = 0;
      final Completer<void> done = new Completer<void>();

      await tester.pumpWidget(
        MaterialApp(
          theme: KinetixTheme.dark(),
          home: Scaffold(
            body: KinetixPullToRefresh(
              onRefresh: () {
                refreshes++;

                return done.future;
              },
              pullLabel: 'Pull to refresh',
              releaseLabel: 'Release to refresh',
              refreshingLabel: 'Refreshing…',
              child: const AdaptivePageBody(
                fillViewport: true,
                physics: AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Text('Short body'),
              ),
            ),
          ),
        ),
      );

      await tester.dragFrom(const Offset(200, 450), const Offset(0, 35));
      await tester.pumpAndSettle();
      expect(refreshes, 0);

      final TestGesture gesture = await tester.startGesture(
        const Offset(200, 500),
      );
      await gesture.moveBy(const Offset(0, 140));
      await tester.pump();
      expect(find.text('Release to refresh'), findsOneWidget);

      await gesture.up();
      await tester.pump();
      expect(refreshes, 1);
      expect(find.text('Refreshing…'), findsOneWidget);
      expect(find.byType(KinetixLinearLoader), findsOneWidget);

      done.complete();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Refreshing…'), findsNothing);
    },
  );
}
