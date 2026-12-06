import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/config/turnstile_config.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/sign_in_delay_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/session_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/login_outcome.dart';

@injectable
class LoginViewModel extends ChangeNotifier with SignInDelayMixin {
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

  String _email = '';
  String _password = '';
  String _code = '';
  bool _submitting = false;
  Uri? _botChallengeUri;
  String? _error;
  TwoFactorChallenge? _challenge;
  DateTime? _challengeExpiresAt;

  bool get submitting => _submitting;
  bool get awaitingBotChallenge => _botChallengeUri != null;
  Uri? get botChallengeUri => _botChallengeUri;
  String? get error => delayMessage ?? _error;
  bool get awaitingCode => _challenge != null;

  void setEmail(String v) => _email = v.trim();
  void setPassword(String v) => _password = v;
  void setCode(String v) => _code = v.trim();

  Future<void> submit({String? turnstileToken}) async {
    final bool hasToken = turnstileToken != null && turnstileToken.isNotEmpty;
    if (_submitting || delayed || (_botChallengeUri != null && !hasToken)) {
      return;
    }

    if (_email.isEmpty || _password.isEmpty) {
      _error = 'email and password required';
      notifyListeners();

      return;
    }

    _submitting = true;
    _botChallengeUri = null;
    _error = null;
    notifyListeners();

    final Result<LoginOutcome> res = await _session.login(
      email: _email,
      password: _password,
      turnstileToken: turnstileToken,
    );

    switch (res) {
      case Ok<LoginOutcome>(value: LoggedIn()):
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
    final TwoFactorChallenge? challenge = _challenge;
    final DateTime? expiresAt = _challengeExpiresAt;
    if (challenge == null || _submitting || delayed) {
      return;
    }

    if (expiresAt != null && !clock.now().isBefore(expiresAt)) {
      _challenge = null;
      _error = 'The sign-in request expired. Sign in again.';
      notifyListeners();

      return;
    }

    if (!_sixDigits.hasMatch(_code)) {
      _error = 'Enter the six-digit code from your authenticator app.';
      notifyListeners();

      return;
    }

    _submitting = true;
    _error = null;
    notifyListeners();

    final Result<DriverSession> res = await _session.verifySecondFactor(
      challenge: challenge,
      code: _code,
    );

    res.fold((_) => _router.replaceAll(const TrackingRoute()), _refused);
  }

  void cancelCode() {
    _challenge = null;
    _challengeExpiresAt = null;
    _code = '';
    _error = null;
    notifyListeners();
  }

  void navigateToRegister() => _router.push(const RegisterRoute());

  void cancelBotChallenge() {
    if (_botChallengeUri == null) {
      return;
    }

    _botChallengeUri = null;
    notifyListeners();
  }

  void failBotChallenge() {
    if (_botChallengeUri == null) {
      return;
    }

    _botChallengeUri = null;
    _error = const BotChallengeRequiredFailure(
      BotChallengeReason.failed,
    ).message;
    notifyListeners();
  }

  void _askForCode(TwoFactorChallenge challenge) {
    _submitting = false;
    _challenge = challenge;
    _challengeExpiresAt = clock.now().add(
      new Duration(seconds: challenge.expiresIn),
    );
    _code = '';
    notifyListeners();
  }

  void _refused(Failure f, {bool submittedTurnstileToken = false}) {
    _submitting = false;

    if (f is BotChallengeRequiredFailure && !submittedTurnstileToken) {
      final Uri? challengeUri = _turnstileConfig.resolveChallengeUri(
        f.challengePath,
      );
      if (challengeUri != null) {
        _botChallengeUri = challengeUri;
        _error = null;
      } else {
        _error = const BotChallengeUnavailableFailure().message;
      }
      notifyListeners();

      return;
    }

    if (f is SignInDelayedFailure) {
      _error = null;
      delayFor(f.wait);
      notifyListeners();

      return;
    }

    if (f is AppUpdateRequiredFailure) {
      _challenge = null;
      _challengeExpiresAt = null;
      notifyListeners();
      _router.replaceAll(const UpdateRequiredRoute());

      return;
    }

    if (f is PendingApprovalFailure) {
      _challenge = null;
      notifyListeners();
      _router.replaceAll(const PendingApprovalRoute());

      return;
    }

    if (f is RegistrationIncompleteFailure) {
      _challenge = null;
      _error =
          'Your account has no vehicle yet. Finish registering to continue.';
      notifyListeners();
      _router.push(const RegisterRoute());

      return;
    }

    if (f is UnreadableAnswerFailure || f is ChallengeSpentFailure) {
      _challenge = null;
      _challengeExpiresAt = null;
      _code = '';
    }

    _error = f.message;
    notifyListeners();
  }
}
