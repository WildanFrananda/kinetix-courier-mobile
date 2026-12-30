import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/config/turnstile_config.dart';
import 'package:kinetix_courier/core/core.dart' hide TurnstileConfig;
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/mixins/sign_in_delay_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/state.dart';

@injectable
class LoginViewModel extends ChangeNotifier
    with SafeNotifyMixin, SignInDelayMixin {
  LoginViewModel(
    this._router,
    this._session, [
    TurnstileConfig? turnstileConfig,
  ]) : _turnstileConfig =
           turnstileConfig ?? const TurnstileConfig.fromEnvironment();

  static final RegExp _sixDigits = new RegExp(r'^\d{6}$');

  final AppRouterState _router;
  final SessionRepository _session;
  final TurnstileConfig _turnstileConfig;

  LoginUiState _state = const LoginCredentials();
  String _email = '';
  String _password = '';
  String _code = '';
  DateTime? _challengeExpiresAt;

  LoginUiState get state => _state;
  String get email => _email;
  String get password => _password;

  bool get submitting => switch (_state) {
    LoginCredentials(:final bool submitting) => submitting,
    LoginTwoFactor(:final bool submitting) => submitting,
  };

  bool get awaitingCode => _state is LoginTwoFactor;

  Uri? get botChallengeUri => switch (_state) {
    LoginCredentials(:final Uri? botChallengeUri) => botChallengeUri,
    LoginTwoFactor() => null,
  };

  bool get awaitingBotChallenge => botChallengeUri != null;

  Failure? get error =>
      delayFailure ??
      switch (_state) {
        LoginCredentials(:final Failure? error) => error,
        LoginTwoFactor(:final Failure? error) => error,
      };

  void setEmail(String v) => _email = v.trim();
  void setPassword(String v) => _password = v;
  void setCode(String v) => _code = v.trim();

  Future<void> submit({String? turnstileToken}) async {
    final bool hasToken = turnstileToken != null && turnstileToken.isNotEmpty;
    if (submitting || delayed || (awaitingBotChallenge && !hasToken)) {
      return;
    }

    if (_email.isEmpty || _password.isEmpty) {
      _setState(
        const LoginCredentials(
          error: ValidationFailure(ValidationReason.emailAndPasswordRequired),
        ),
      );

      return;
    }

    _setState(const LoginCredentials(submitting: true));

    final Result<LoginOutcome> res = await _session.login(
      email: _email,
      password: _password,
      turnstileToken: turnstileToken,
    );

    if (isDisposed) {
      return;
    }

    switch (res) {
      case Ok<LoginOutcome>(value: LoggedIn()):
        _password = '';
        _router.replaceAll(const TrackingRoute());
      case Ok<LoginOutcome>(
        value: SecondFactorRequired(:final TwoFactorChallenge challenge),
      ):
        _askForCode(challenge);
      case Err<LoginOutcome>(:final Failure failure):
        _refused(failure, submittedTurnstileToken: hasToken);
    }
  }

  Future<void> submitCode() async {
    final LoginUiState current = _state;
    final DateTime? expiresAt = _challengeExpiresAt;
    if (current is! LoginTwoFactor || current.submitting || delayed) {
      return;
    }

    if (expiresAt != null && !clock.now().isBefore(expiresAt)) {
      _resetToCredentials(
        error: const ValidationFailure(ValidationReason.twoFactorCodeExpired),
      );

      return;
    }

    if (!_sixDigits.hasMatch(_code)) {
      _setState(
        new LoginTwoFactor(
          challenge: current.challenge,
          error: const ValidationFailure(
            ValidationReason.twoFactorCodeSixDigits,
          ),
        ),
      );

      return;
    }

    _setState(
      new LoginTwoFactor(challenge: current.challenge, submitting: true),
    );

    final Result<DriverSession> res = await _session.verifySecondFactor(
      challenge: current.challenge,
      code: _code,
    );

    if (isDisposed) {
      return;
    }

    res.fold((_) {
      _password = '';
      _code = '';
      _router.replaceAll(const TrackingRoute());
    }, _refused);
  }

  void cancelCode() {
    _resetToCredentials();
  }

  void navigateToRegister() => _router.push(const RegisterRoute());

  void cancelBotChallenge() {
    if (!awaitingBotChallenge) {
      return;
    }

    _setState(const LoginCredentials());
  }

  void failBotChallenge() {
    if (!awaitingBotChallenge) {
      return;
    }

    _setState(
      const LoginCredentials(
        error: BotChallengeRequiredFailure(BotChallengeReason.failed),
      ),
    );
  }

  void _askForCode(TwoFactorChallenge challenge) {
    _challengeExpiresAt = clock.now().add(
      new Duration(seconds: challenge.expiresIn),
    );
    _code = '';
    _setState(new LoginTwoFactor(challenge: challenge));
  }

  void _resetToCredentials({Failure? error}) {
    _challengeExpiresAt = null;
    _password = '';
    _code = '';
    _setState(new LoginCredentials(error: error));
  }

  void _refused(Failure f, {bool submittedTurnstileToken = false}) {
    if (f is BotChallengeRequiredFailure && !submittedTurnstileToken) {
      final Uri? challengeUri = _turnstileConfig.resolveChallengeUri(
        f.challengePath,
      );
      if (challengeUri != null) {
        _setState(new LoginCredentials(botChallengeUri: challengeUri));
      } else {
        _setState(
          const LoginCredentials(error: BotChallengeUnavailableFailure()),
        );
      }

      return;
    }

    if (f is SignInDelayedFailure) {
      delayFor(f.wait);
      _setState(switch (_state) {
        LoginTwoFactor(:final TwoFactorChallenge challenge) =>
          new LoginTwoFactor(challenge: challenge),
        LoginCredentials() => const LoginCredentials(),
      });

      return;
    }

    if (f is AppUpdateRequiredFailure) {
      _resetToCredentials();
      _router.replaceAll(
        new UpdateRequiredRoute(
          minimumVersion: f.minimumVersion,
          storeUrl: f.storeUrl,
        ),
      );

      return;
    }

    if (f is PendingApprovalFailure) {
      _resetToCredentials();
      _router.replaceAll(const PendingApprovalRoute());

      return;
    }

    if (f is RegistrationIncompleteFailure) {
      _resetToCredentials(error: const RegistrationIncompleteFailure());
      _router.push(const RegisterRoute());

      return;
    }

    if (f is UnreadableAnswerFailure || f is ChallengeSpentFailure) {
      _resetToCredentials(error: f);

      return;
    }

    _setState(switch (_state) {
      LoginTwoFactor(:final TwoFactorChallenge challenge) => new LoginTwoFactor(
        challenge: challenge,
        error: f,
      ),
      LoginCredentials() => new LoginCredentials(error: f),
    });
  }

  void _setState(LoginUiState next) {
    _state = next;
    safeNotifyListeners();
  }
}
