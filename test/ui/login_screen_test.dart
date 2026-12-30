import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/two_factor_challenge.dart';
import 'package:kinetix_courier/state/login_ui_state.dart';
import 'package:kinetix_courier/ui/screens/login_screen.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/viewmodels/login_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockVm extends Mock implements LoginViewModel {
  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}

  @override
  bool get hasListeners => false;
}

Future<void> _pump(WidgetTester tester, LoginViewModel vm) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light().copyWith(splashFactory: InkRipple.splashFactory),
      home: ChangeNotifierProvider<LoginViewModel>.value(
        value: vm,
        child: const LoginScreen(),
      ),
    ),
  );
}

void main() {
  late _MockVm vm;
  const TwoFactorChallenge challenge = TwoFactorChallenge(
    challengeToken: 'c',
    expiresIn: 300,
  );

  setUp(() {
    vm = new _MockVm();
    when(() => vm.submit()).thenAnswer((_) async {});
    when(() => vm.submitCode()).thenAnswer((_) async {});
    when(() => vm.email).thenReturn('');
    when(() => vm.password).thenReturn('');
    when(() => vm.state).thenReturn(const LoginCredentials());
    when(() => vm.delayed).thenReturn(false);
    when(() => vm.delayMessage).thenReturn(null);
  });

  testWidgets('a delayed sign-in shows the wait and holds the button', (
    WidgetTester tester,
  ) async {
    when(() => vm.delayed).thenReturn(true);
    when(
      () => vm.delayMessage,
    ).thenReturn('Too many sign-in attempts. Try again in 8 seconds.');
    await _pump(tester, vm);

    expect(
      find.text('Too many sign-in attempts. Try again in 8 seconds.'),
      findsOneWidget,
    );
    await tester.tap(find.byType(FilledButton));
    verifyNever(() => vm.submit());
  });

  testWidgets('a delayed code holds Verify but not signing in again', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const LoginTwoFactor(challenge: challenge));
    when(() => vm.delayed).thenReturn(true);
    when(() => vm.delayMessage).thenReturn('wait');
    await _pump(tester, vm);

    await tester.tap(find.widgetWithText(FilledButton, 'Verify'));
    await tester.tap(find.text('Sign in again'));

    verifyNever(() => vm.submitCode());
    verify(() => vm.cancelCode()).called(1);
  });

  testWidgets('renders fields and submits', (WidgetTester tester) async {
    await _pump(tester, vm);
    expect(find.byType(TextField), findsNWidgets(2));
    await tester.tap(find.byType(FilledButton));
    verify(() => vm.submit()).called(1);
  });

  testWidgets('submitting shows spinner and disables button', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const LoginCredentials(submitting: true));
    await _pump(tester, vm);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    verifyNever(() => vm.submit());
  });

  testWidgets('shows error text', (WidgetTester tester) async {
    when(
      () => vm.state,
    ).thenReturn(const LoginCredentials(error: 'invalid_credentials'));
    await _pump(tester, vm);
    expect(find.text('invalid_credentials'), findsOneWidget);
  });

  testWidgets('a second factor asks for the code and verifies it', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const LoginTwoFactor(challenge: challenge));
    await _pump(tester, vm);

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Authentication code'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Verify'));

    verify(() => vm.submitCode()).called(1);
    verifyNever(() => vm.submit());
  });
}
