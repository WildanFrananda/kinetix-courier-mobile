import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/config/turnstile_config.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/mixins/sign_in_delay_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/session_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/register_ui_state.dart';

@injectable
class RegisterViewModel extends ChangeNotifier
    with SafeNotifyMixin, SignInDelayMixin {
  RegisterViewModel(
    this._router,
    this._session, [
    TurnstileConfig? turnstileConfig,
  ]) : _turnstileConfig =
           turnstileConfig ?? const TurnstileConfig.fromEnvironment();

  static const int minPasswordLength = 12;
  static const int maxPasswordBytes = 72;
  static const int minNameLength = 2;
  static const int maxNameLength = 120;
  static const int maxPlateLength = 20;
  static const int minCapacityKg = 1;
  static const int maxCapacityKg = 5000;

  static final RegExp _phonePattern = new RegExp(r'^\+?[0-9]{8,15}$');
  static final RegExp _phoneSeparators = new RegExp(r'[\s\-.()]');

  final AppRouterState _router;
  final SessionRepository _session;
  final TurnstileConfig _turnstileConfig;

  RegisterUiState _state = const RegisterEditing();
  String _email = '';
  String _name = '';
  String _phone = '';
  String _password = '';
  String _vehiclePlate = '';
  String _capacity = '';

  RegisterUiState get state => _state;

  bool get submitting => switch (_state) {
    RegisterEditing(:final bool submitting) => submitting,
    RegisterSubmitted() => false,
  };

  Uri? get botChallengeUri => switch (_state) {
    RegisterEditing(:final Uri? botChallengeUri) => botChallengeUri,
    RegisterSubmitted() => null,
  };

  bool get awaitingBotChallenge => botChallengeUri != null;

  String? get error =>
      delayMessage ??
      switch (_state) {
        RegisterEditing(:final String? error) => error,
        RegisterSubmitted() => null,
      };

  String? get successMessage => switch (_state) {
    RegisterSubmitted(:final String message) => message,
    RegisterEditing() => null,
  };

  void setEmail(String v) => _email = v.trim();
  void setName(String v) => _name = v.trim();
  void setPhone(String v) => _phone = v.replaceAll(_phoneSeparators, '');
  void setPassword(String v) => _password = v;
  void setVehiclePlate(String v) => _vehiclePlate = v.trim();
  void setCapacityKg(String v) => _capacity = v.trim();

  Future<void> submit({String? turnstileToken}) async {
    final bool hasToken = turnstileToken != null && turnstileToken.isNotEmpty;
    if (submitting || delayed || (awaitingBotChallenge && !hasToken)) {
      return;
    }

    final String? problem = _problem();

    if (problem != null) {
      _setState(new RegisterEditing(error: problem));

      return;
    }

    _setState(const RegisterEditing(submitting: true));

    final Result<DriverSession> res = await _session.register(
      email: _email,
      name: _name,
      phone: _phone,
      password: _password,
      vehiclePlate: _vehiclePlate,
      capacityKg: int.parse(_capacity),
      turnstileToken: turnstileToken,
    );

    if (isDisposed) {
      return;
    }

    res.fold(
      (DriverSession _) {
        _password = '';
        _setState(
          const RegisterSubmitted(
            'Registration received. An administrator will approve your '
            'account.',
          ),
        );
        _router.replaceAll(const PendingApprovalRoute());
      },
      (Failure failure) =>
          _refused(failure, submittedTurnstileToken: hasToken),
    );
  }

  void cancelBotChallenge() {
    if (!awaitingBotChallenge) {
      return;
    }

    _setState(const RegisterEditing());
  }

  void failBotChallenge() {
    if (!awaitingBotChallenge) {
      return;
    }

    _setState(
      new RegisterEditing(
        error: const BotChallengeRequiredFailure(
          BotChallengeReason.failed,
        ).message,
      ),
    );
  }

  void backToLogin() {
    _router.pop();
  }

  void _refused(Failure f, {bool submittedTurnstileToken = false}) {
    if (f is BotChallengeRequiredFailure && !submittedTurnstileToken) {
      final Uri? challengeUri = _turnstileConfig.resolveChallengeUri(
        f.challengePath,
      );
      if (challengeUri != null) {
        _setState(new RegisterEditing(botChallengeUri: challengeUri));
      } else {
        _setState(
          new RegisterEditing(
            error: const BotChallengeUnavailableFailure().message,
          ),
        );
      }

      return;
    }

    if (f is AppUpdateRequiredFailure) {
      _setState(const RegisterEditing());
      _router.replaceAll(
        new UpdateRequiredRoute(
          minimumVersion: f.minimumVersion,
          storeUrl: f.storeUrl,
        ),
      );

      return;
    }

    if (f is SignInDelayedFailure) {
      delayFor(f.wait);
      _setState(const RegisterEditing());

      return;
    }

    _setState(new RegisterEditing(error: f.message));
  }

  void _setState(RegisterUiState next) {
    _state = next;
    safeNotifyListeners();
  }

  String? _problem() {
    if (_email.isEmpty ||
        _name.isEmpty ||
        _phone.isEmpty ||
        _password.isEmpty ||
        _vehiclePlate.isEmpty ||
        _capacity.isEmpty) {
      return 'All fields are required';
    }

    if (!_email.contains('@')) {
      return 'Enter a valid email address';
    }

    if (_name.length < minNameLength || _name.length > maxNameLength) {
      return 'Enter your full name, $minNameLength to $maxNameLength '
          'characters';
    }

    if (!_phonePattern.hasMatch(_phone)) {
      return 'The phone number must be 8 to 15 digits, optionally after a +';
    }

    if (_vehiclePlate.length > maxPlateLength) {
      return 'The vehicle plate can be at most $maxPlateLength characters';
    }

    final int? capacityKg = int.tryParse(_capacity);

    if (capacityKg == null ||
        capacityKg < minCapacityKg ||
        capacityKg > maxCapacityKg) {
      return 'Capacity must be a whole number of kilograms from '
          '$minCapacityKg to $maxCapacityKg';
    }

    if (_password.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }

    if (utf8.encode(_password).length > maxPasswordBytes) {
      return 'Password must be at most $maxPasswordBytes bytes; accented '
          'letters and emoji take more than one';
    }

    return null;
  }
}
