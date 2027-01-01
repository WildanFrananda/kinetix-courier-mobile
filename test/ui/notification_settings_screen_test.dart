import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/notification/notification_settings_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/screens/notification/notification_settings_screen.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/viewmodels/notification/notification_settings_view_model.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class _MockNotificationSettingsVm extends Mock
    implements NotificationSettingsViewModel {}

Widget _wrap({
  required NotificationSettingsViewModel vm,
  ThemeData? theme,
  double textScale = 1.0,
  Size size = const Size(412, 915),
}) {
  return MaterialApp(
    theme: theme ?? KinetixTheme.dark(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: MediaQuery(
      data: MediaQueryData(
        size: size,
        textScaler: TextScaler.linear(textScale),
      ),
      child: ChangeNotifierProvider<NotificationSettingsViewModel>.value(
        value: vm,
        child: const NotificationSettingsScreen(),
      ),
    ),
  );
}

void main() {
  late _MockNotificationSettingsVm vm;

  setUp(() {
    vm = new _MockNotificationSettingsVm();
    when(() => vm.platformWireName).thenReturn('ANDROID');
    when(() => vm.refresh()).thenAnswer((_) async {});
    when(() => vm.requestPermission()).thenAnswer((_) async {});
    when(() => vm.syncDeviceRegistration()).thenAnswer((_) async {});
    when(() => vm.openSystemSettings()).thenAnswer((_) async {});
  });

  testWidgets(
    'renders masked device token, verified badge, and triggers sync',
    (WidgetTester tester) async {
      when(() => vm.state).thenReturn(
        const NotificationSettingsState(
          permissionStatus: NotificationPermissionStatus.granted,
          registration: PushDeviceSnapshot(
            status: PushRegistrationStatus.registered,
            currentToken: 'abcdefgh1234567890uvwxyz',
            registeredPrincipalId: 'courier-1',
          ),
          syncSucceeded: true,
        ),
      );

      await tester.pumpWidget(_wrap(vm: vm));
      await tester.pump();

      expect(find.text('Push notifications'), findsOneWidget);
      expect(find.text('Allowed'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(find.text('abcdefgh…uvwxyz'), findsOneWidget);
      expect(find.text('Push device registration synced.'), findsOneWidget);

      await tester.tap(
        find.byKey(const ValueKey<String>('notification-sync-device-button')),
      );
      await tester.pump();

      verify(() => vm.syncDeviceRegistration()).called(1);
    },
  );

  testWidgets(
    'prompts for permission when not requested and shows error banner',
    (WidgetTester tester) async {
      when(() => vm.state).thenReturn(
        const NotificationSettingsState(
          permissionStatus: NotificationPermissionStatus.notRequested,
          registration: PushDeviceSnapshot(
            status: PushRegistrationStatus.unavailable,
          ),
          syncError: ServiceUnavailableFailure(
            reason: ServiceUnavailableReason.notifications,
          ),
        ),
      );

      await tester.pumpWidget(_wrap(vm: vm));
      await tester.pump();

      expect(find.text('Enable notifications'), findsOneWidget);
      expect(
        find.text(
          'Notification service is temporarily unreachable. Try again shortly.',
        ),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(
          const ValueKey<String>('notification-allow-permission-button'),
        ),
      );
      await tester.pump();

      verify(() => vm.requestPermission()).called(1);
    },
  );

  testWidgets(
    'meets WCAG AA guidelines across all 4 themes, narrow 200% scale, and loading/error states',
    (WidgetTester tester) async {
      final List<(ThemeData, double, Size, NotificationSettingsState)> cases =
          <(ThemeData, double, Size, NotificationSettingsState)>[
            (
              KinetixTheme.dark(),
              1.0,
              const Size(412, 915),
              const NotificationSettingsState(
                permissionStatus:
                    NotificationPermissionStatus.permanentlyDenied,
                registration: PushDeviceSnapshot(
                  status: PushRegistrationStatus.verificationPending,
                  currentToken: 'abcdefgh1234567890uvwxyz',
                ),
              ),
            ),
            (
              KinetixTheme.light(),
              1.0,
              const Size(412, 915),
              const NotificationSettingsState(
                permissionStatus: NotificationPermissionStatus.notRequested,
                registration: PushDeviceSnapshot(
                  status: PushRegistrationStatus.unavailable,
                ),
                syncError: ServiceUnavailableFailure(
                  reason: ServiceUnavailableReason.notifications,
                ),
              ),
            ),
            (
              KinetixTheme.highContrastLight(),
              2.0,
              const Size(360, 800),
              const NotificationSettingsState(
                permissionStatus: NotificationPermissionStatus.granted,
                registration: PushDeviceSnapshot(
                  status: PushRegistrationStatus.registered,
                  currentToken: 'abcdefgh1234567890uvwxyz',
                ),
                syncSucceeded: true,
              ),
            ),
            (
              KinetixTheme.highContrastDark(),
              1.0,
              const Size(412, 915),
              const NotificationSettingsState(
                permissionStatus: NotificationPermissionStatus.notRequested,
                requestingPermission: true,
                syncing: true,
                registration: PushDeviceSnapshot(
                  status: PushRegistrationStatus.unregistered,
                ),
              ),
            ),
          ];

      for (final (
            ThemeData theme,
            double scale,
            Size size,
            NotificationSettingsState state,
          )
          in cases) {
        when(() => vm.state).thenReturn(state);
        final SemanticsHandle handle = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            _wrap(vm: vm, theme: theme, textScale: scale, size: size),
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
    },
  );
}
