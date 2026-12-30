import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/auth/two_factor_challenge.dart';
import 'package:kinetix_courier/models/settings/app_preferences.dart';
import 'package:kinetix_courier/services/storage/app_preferences_store.dart';
import 'package:kinetix_courier/state/auth/login_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/auth/login_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _FakePreferencesStore extends Mock implements AppPreferencesStore {
  AppPreferences stored = const AppPreferences();

  @override
  Future<AppPreferences> read() async => stored;

  @override
  Future<void> save(AppPreferences preferences) async {
    stored = preferences;
  }
}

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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: KinetixTheme.light().copyWith(
        splashFactory: InkRipple.splashFactory,
      ),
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
    when(() => vm.delayFailure).thenReturn(null);
  });

  testWidgets('a delayed sign-in shows the wait and holds the button', (
    WidgetTester tester,
  ) async {
    when(() => vm.delayed).thenReturn(true);
    when(
      () => vm.delayFailure,
    ).thenReturn(const SignInDelayedFailure(Duration(seconds: 8)));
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
    when(
      () => vm.delayFailure,
    ).thenReturn(const SignInDelayedFailure(Duration(seconds: 4)));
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

  testWidgets('submitting shows dots loader and disables button', (
    WidgetTester tester,
  ) async {
    when(() => vm.state).thenReturn(const LoginCredentials(submitting: true));
    await _pump(tester, vm);
    expect(find.byType(KinetixDotsLoader), findsOneWidget);
    await tester.tap(find.byType(FilledButton));
    verifyNever(() => vm.submit());
  });

  testWidgets('shows localized error text', (WidgetTester tester) async {
    when(() => vm.state).thenReturn(
      const LoginCredentials(
        error: AuthFailure(reason: AuthFailureReason.invalidCredentials),
      ),
    );
    await _pump(tester, vm);
    expect(find.text('The email or password is not correct.'), findsOneWidget);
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

  testWidgets('shows EN/ID toggle and ticks 2FA expiry countdown', (
    WidgetTester tester,
  ) async {
    final _FakePreferencesStore store = new _FakePreferencesStore();
    final AppPreferencesViewModel prefsVm = new AppPreferencesViewModel(store);
    when(() => vm.email).thenReturn('driver@kinetix.id');
    when(() => vm.state).thenReturn(const LoginTwoFactor(challenge: challenge));

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: KinetixTheme.light(),
        home: MultiProvider(
          providers: <ChangeNotifierProvider<ChangeNotifier>>[
            ChangeNotifierProvider<AppPreferencesViewModel>.value(
              value: prefsVm,
            ),
            ChangeNotifierProvider<LoginViewModel>.value(value: vm),
          ],
          child: const LoginScreen(),
        ),
      ),
    );

    expect(find.text('EN'), findsOneWidget);
    expect(find.text('Code expires in 05:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Code expires in 04:59'), findsOneWidget);

    await tester.tap(find.text('EN'));
    await tester.pump();
    expect(prefsVm.locale, AppLocalePreference.id);
  });

  testWidgets('syncs email and password fields to ViewModel before submit', (
    WidgetTester tester,
  ) async {
    when(() => vm.email).thenReturn('driver@kinetix.id');
    when(() => vm.password).thenReturn('secret-password-123');
    await _pump(tester, vm);

    await tester.tap(find.byType(FilledButton));

    verifyInOrder(<void Function()>[
      () => vm.setEmail('driver@kinetix.id'),
      () => vm.setPassword('secret-password-123'),
      () => vm.submit(),
    ]);
  });
}
