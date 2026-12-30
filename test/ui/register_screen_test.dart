import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/state/auth/register_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/auth/register_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockVm extends Mock implements RegisterViewModel {
  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  bool get hasListeners => false;
}

Future<void> _pump(WidgetTester tester, RegisterViewModel vm) {
  return tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: KinetixTheme.light().copyWith(
        splashFactory: InkRipple.splashFactory,
      ),
      home: ChangeNotifierProvider<RegisterViewModel>.value(
        value: vm,
        child: const RegisterScreen(),
      ),
    ),
  );
}

void main() {
  late _MockVm vm;

  setUp(() {
    vm = new _MockVm();
    when(() => vm.submit()).thenAnswer((_) async {});
    when(() => vm.state).thenReturn(const RegisterEditing());
    when(() => vm.delayed).thenReturn(false);
    when(() => vm.delayFailure).thenReturn(null);
  });

  testWidgets('a delayed registration holds the submit', (
    WidgetTester tester,
  ) async {
    when(() => vm.delayed).thenReturn(true);
    when(
      () => vm.delayFailure,
    ).thenReturn(const SignInDelayedFailure(Duration(seconds: 8)));
    await _pump(tester, vm);

    final Finder submit = find.widgetWithText(
      FilledButton,
      'Submit Registration',
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);

    expect(
      find.text('Too many sign-in attempts. Try again in 8 seconds.'),
      findsOneWidget,
    );
    verifyNever(() => vm.submit());
  });

  testWidgets('renders every field and submits', (WidgetTester tester) async {
    await _pump(tester, vm);
    expect(find.byType(TextField), findsNWidgets(6));
    for (final String label in <String>[
      'Full Name',
      'Email',
      'Phone Number',
      'Password',
      '12 characters or more, at most 72 bytes',
      '8 to 15 digits, optionally after a +',
      'Vehicle Plate (e.g. B 1234 XYZ)',
      'Vehicle Capacity (kg)',
    ]) {
      expect(find.text(label), findsOneWidget, reason: 'missing field: $label');
    }
    final Finder submit = find.widgetWithText(
      FilledButton,
      'Submit Registration',
    );
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    verify(() => vm.submit()).called(1);
  });

  testWidgets('typing an email reaches the view model', (
    WidgetTester tester,
  ) async {
    when(() => vm.setEmail(any())).thenReturn(null);
    await _pump(tester, vm);

    final Finder email = find.widgetWithText(TextField, 'Email');
    await tester.ensureVisible(email);
    await tester.enterText(email, 'driver@kinetix.test');

    verify(() => vm.setEmail('driver@kinetix.test')).called(1);
  });

  testWidgets('shows localized error message', (WidgetTester tester) async {
    when(() => vm.state).thenReturn(
      const RegisterEditing(
        error: RefusedFailure(reason: RefusedReason.emailAlreadyExists),
      ),
    );
    await _pump(tester, vm);
    expect(
      find.text('An account with this email already exists.'),
      findsOneWidget,
    );
  });

  testWidgets('shows success message', (WidgetTester tester) async {
    when(() => vm.state).thenReturn(const RegisterSubmitted());
    await _pump(tester, vm);
    expect(
      find.text(
        'Registration received. An administrator will approve your account.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('back to login', (WidgetTester tester) async {
    await _pump(tester, vm);
    final Finder back = find.text('Back to Login');
    await tester.ensureVisible(back);
    await tester.tap(back);
    verify(() => vm.backToLogin()).called(1);
  });

  testWidgets('applies vehicle capacity presets and live password rules', (
    WidgetTester tester,
  ) async {
    when(() => vm.setPassword(any())).thenReturn(null);
    when(() => vm.setCapacityKg(any())).thenReturn(null);
    await _pump(tester, vm);

    final Finder passwordField = find.widgetWithText(TextField, 'Password');
    await tester.enterText(passwordField, 'short');
    await tester.pump();
    expect(find.text('At least 12 characters'), findsOneWidget);
    expect(find.text('At most 72 bytes'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_unchecked), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.enterText(passwordField, 'very-secure-password-123');
    await tester.pump();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(2));

    final Finder vanPreset = find.text('Van · 800 kg');
    await tester.ensureVisible(vanPreset);
    await tester.tap(vanPreset);
    await tester.pump();

    verify(() => vm.setCapacityKg('800')).called(1);
  });
}
