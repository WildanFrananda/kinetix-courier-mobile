import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/auth/two_factor_settings_state.dart';
import 'package:kinetix_courier/viewmodels/auth/two_factor_settings_view_model.dart';
import 'package:mocktail/mocktail.dart';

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
  late _MockSession session;
  late AppRouterState router;
  late TwoFactorSettingsViewModel vm;

  setUp(() {
    session = new _MockSession();
    router = new AppRouterState();
    vm = new TwoFactorSettingsViewModel(session, router);
  });

  tearDown(() {
    vm.dispose();
  });

  test('validates empty password before requesting setup', () async {
    vm.bind(user: _disabledUser);

    await vm.requestSetup();

    expect(
      vm.state.error,
      const ValidationFailure(ValidationReason.passwordRequired),
    );
    verifyNever(
      () => session.setupTwoFactor(
        userId: any(named: 'userId'),
        password: any(named: 'password'),
      ),
    );
  });

  test('completes setup then enable flow and shows enabled feedback', () async {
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

    vm
      ..bind(user: _disabledUser)
      ..setPassword('Password1234!');

    await vm.requestSetup();
    expect(vm.state.pendingSetup?.secret, 'JBSWY3DPEHPK3PXP');
    expect(vm.state.isTwoFactorEnabled, isFalse);

    vm.setCode('12');
    await vm.confirmEnable();
    expect(
      vm.state.error,
      const ValidationFailure(ValidationReason.twoFactorCodeSixDigits),
    );

    vm.setCode('123456');
    await vm.confirmEnable();

    expect(vm.state.isTwoFactorEnabled, isTrue);
    expect(vm.state.pendingSetup, isNull);
    expect(vm.state.error, isNull);
    expect(vm.state.feedback, TwoFactorActionFeedback.enabled);
  });

  test('completes disable flow and flips state to disabled', () async {
    when(
      () => session.disableTwoFactor(
        userId: 7,
        password: 'Password1234!',
        code: '654321',
      ),
    ).thenAnswer((_) async => const Ok<Unit>(Unit.unit));

    vm
      ..bind(user: _enabledUser)
      ..setPassword('Password1234!')
      ..setCode('654321');

    await vm.confirmDisable();

    expect(vm.state.isTwoFactorEnabled, isFalse);
    expect(vm.state.error, isNull);
    expect(vm.state.feedback, TwoFactorActionFeedback.disabled);
  });

  test('honors 429 SignInDelayedFailure cooldown', () async {
    when(
      () => session.setupTwoFactor(userId: 7, password: 'Password1234!'),
    ).thenAnswer(
      (_) async => const Err<TwoFactorSetup>(
        SignInDelayedFailure(Duration(seconds: 15)),
      ),
    );

    vm
      ..bind(user: _disabledUser)
      ..setPassword('Password1234!');

    await vm.requestSetup();

    expect(vm.canSubmit, isFalse);
    expect(vm.state.error, isA<SignInDelayedFailure>());
  });
}
