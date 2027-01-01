import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/root/update_required_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockVm extends Mock implements UpdateRequiredViewModel {
  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  bool get hasListeners => false;
}

void main() {
  testWidgets(
    'says the app must be updated, asks for no credentials, and can try again',
    (WidgetTester tester) async {
      final _MockVm vm = new _MockVm();
      when(() => vm.minimumVersion).thenReturn(null);
      when(() => vm.canOpenStore).thenReturn(false);

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: KinetixTheme.light(),
          home: ChangeNotifierProvider<UpdateRequiredViewModel>.value(
            value: vm,
            child: const UpdateRequiredScreen(),
          ),
        ),
      );

      expect(find.text('Update the app'), findsOneWidget);
      expect(find.textContaining('Google Play'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.textContaining('password'), findsNothing);

      await tester.tap(find.widgetWithText(FilledButton, 'Try again'));

      verify(vm.tryAgain).called(1);
    },
  );

  testWidgets(
    'shows Open store primary CTA and required version when storeUrl is provided',
    (WidgetTester tester) async {
      final _MockVm vm = new _MockVm();
      when(() => vm.minimumVersion).thenReturn('2.0.0');
      when(() => vm.canOpenStore).thenReturn(true);
      when(vm.openStore).thenAnswer((_) async {});

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: KinetixTheme.light(),
          home: ChangeNotifierProvider<UpdateRequiredViewModel>.value(
            value: vm,
            child: const UpdateRequiredScreen(),
          ),
        ),
      );

      expect(find.textContaining('2.0.0'), findsOneWidget);
      await tester.tap(find.text('Open store'));

      verify(vm.openStore).called(1);
    },
  );
}
