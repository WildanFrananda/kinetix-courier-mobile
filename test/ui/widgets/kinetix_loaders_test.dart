import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';

void main() {
  testWidgets(
    'KinetixLinearLoader and KinetixDotsLoader respect Reduce Motion',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: KinetixTheme.dark(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: Column(
                children: <Widget>[
                  KinetixLinearLoader(
                    width: 140,
                    semanticsLabel: 'Loading linear',
                  ),
                  KinetixDotsLoader(semanticsLabel: 'Loading dots'),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      expect(find.byType(KinetixLinearLoader), findsOneWidget);
      expect(find.byType(KinetixDotsLoader), findsOneWidget);
    },
  );
}
