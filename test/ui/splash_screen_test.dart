import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/root/splash_screen.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/viewmodels/root/splash_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockVm extends Mock implements SplashViewModel {}

void main() {
  testWidgets('shows a Kinetix linear loader', (WidgetTester tester) async {
    final _MockVm vm = _MockVm();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ChangeNotifierProvider<SplashViewModel>.value(
          value: vm,
          child: const SplashScreen(),
        ),
      ),
    );
    expect(find.byType(KinetixLinearLoader), findsOneWidget);
  });
}
