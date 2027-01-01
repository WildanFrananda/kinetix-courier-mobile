import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/generated/l10n/app_localizations.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/ui/screens/auth/two_factor_settings_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/auth/two_factor_settings_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockSession extends Mock implements SessionRepository {}

const CurrentUser _disabledUser = CurrentUser(
  principalId: CourierPrincipalId('11111111-1111-4111-8111-111111111111'),
  userId: 7,
  email: 'courier@kinetix.test',
  role: 'driver',
  isTwoFactorEnabled: false,
);

const CurrentUser _enabledUser = CurrentUser(
  principalId: CourierPrincipalId('11111111-1111-4111-8111-111111111111'),
  userId: 7,
  email: 'courier@kinetix.test',
  role: 'driver',
  isTwoFactorEnabled: true,
);

void main() {
  Widget wrap(TwoFactorSettingsViewModel vm) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: KinetixTheme.dark(),
      home: ChangeNotifierProvider<TwoFactorSettingsViewModel>.value(
        value: vm,
        child: const TwoFactorSettingsScreen(),
      ),
    );
  }

  testWidgets('generates QR + manual key and enables 2FA in-app', (
    WidgetTester tester,
  ) async {
    final _MockSession session = new _MockSession();
    final AppRouterState router = new AppRouterState();
    when(
      () => session.setupTwoFactor(userId: 7, password: 'Password1234!'),
    ).thenAnswer(
      (_) async => const Ok<TwoFactorSetup>(
        TwoFactorSetup(
          secret: 'JBSWY3DPEHPK3PXP',
          qrCodeUrl:
              'otpauth://totp/Kinetix:courier@kinetix.test?secret=JBSWY3DPEHPK3PXP',
        ),
      ),
    );
    when(
      () => session.enableTwoFactor(
        userId: 7,
        password: 'Password1234!',
        code: '123456',
      ),
    ).thenAnswer((_) async => const Ok<Unit>(Unit.unit));

    final TwoFactorSettingsViewModel vm = new TwoFactorSettingsViewModel(
      session,
      router,
    )..bind(user: _disabledUser);
    addTearDown(vm.dispose);

    await tester.pumpWidget(wrap(vm));
    expect(find.text('Not enabled'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('two-factor-password-input')),
      'Password1234!',
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('two-factor-generate-button')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey<String>('two-factor-qr-image')),
      findsOneWidget,
    );
    expect(find.text('JBSW Y3DP EHPK 3PXP'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('two-factor-code-input')),
      '123456',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('two-factor-enable-button')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('two-factor-enable-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Enabled'), findsOneWidget);
    expect(
      find.textContaining('Other signed-in devices have been signed out.'),
      findsOneWidget,
    );
  });

  testWidgets('disables active 2FA after confirming password and code', (
    WidgetTester tester,
  ) async {
    final _MockSession session = new _MockSession();
    final AppRouterState router = new AppRouterState();
    when(
      () => session.disableTwoFactor(
        userId: 7,
        password: 'Password1234!',
        code: '654321',
      ),
    ).thenAnswer((_) async => const Ok<Unit>(Unit.unit));

    final TwoFactorSettingsViewModel vm = new TwoFactorSettingsViewModel(
      session,
      router,
    )..bind(user: _enabledUser);
    addTearDown(vm.dispose);

    await tester.pumpWidget(wrap(vm));
    expect(find.text('Enabled'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('two-factor-password-input')),
      'Password1234!',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('two-factor-code-input')),
      '654321',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('two-factor-disable-button')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('two-factor-disable-button')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Not enabled'), findsOneWidget);
    expect(
      find.textContaining('Two-factor authentication has been disabled.'),
      findsOneWidget,
    );
  });

  testWidgets('meets WCAG guidelines in dark, light, and 200% text scale', (
    WidgetTester tester,
  ) async {
    final SemanticsHandle handle = tester.ensureSemantics();
    final _MockSession session = new _MockSession();
    final AppRouterState router = new AppRouterState();
    final TwoFactorSettingsViewModel vm = new TwoFactorSettingsViewModel(
      session,
      router,
    )..bind(user: _disabledUser);
    addTearDown(vm.dispose);

    try {
      for (final ThemeData theme in <ThemeData>[
        KinetixTheme.dark(),
        KinetixTheme.light(),
        KinetixTheme.highContrastDark(),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: theme,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(412, 915),
                textScaler: TextScaler.linear(2.0),
              ),
              child: ChangeNotifierProvider<TwoFactorSettingsViewModel>.value(
                value: vm,
                child: const TwoFactorSettingsScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    } finally {
      handle.dispose();
    }
  });
}
