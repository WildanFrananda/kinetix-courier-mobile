import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/config/turnstile_config.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/sign_in_delay_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/session_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';

@injectable
class RegisterViewModel extends ChangeNotifier with SignInDelayMixin {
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

  String _email = '';
  String _name = '';
  String _phone = '';
  String _password = '';
  String _vehiclePlate = '';
  String _capacity = '';
  bool _submitting = false;
  Uri? _botChallengeUri;
  String? _error;
  String? _successMessage;

  bool get submitting => _submitting;
  bool get awaitingBotChallenge => _botChallengeUri != null;
  Uri? get botChallengeUri => _botChallengeUri;
  String? get error => delayMessage ?? _error;
  String? get successMessage => _successMessage;

  void setEmail(String v) => _email = v.trim();
  void setName(String v) => _name = v.trim();
  void setPhone(String v) => _phone = v.replaceAll(_phoneSeparators, '');
  void setPassword(String v) => _password = v;
  void setVehiclePlate(String v) => _vehiclePlate = v.trim();
  void setCapacityKg(String v) => _capacity = v.trim();

  Future<void> submit({String? turnstileToken}) async {
    final bool hasToken = turnstileToken != null && turnstileToken.isNotEmpty;
    if (_submitting || delayed || (_botChallengeUri != null && !hasToken)) {
      return;
    }

    final String? problem = _problem();

    if (problem != null) {
      _error = problem;
      notifyListeners();

      return;
    }

    _submitting = true;
    _botChallengeUri = null;
    _error = null;
    _successMessage = null;
    notifyListeners();

    final Result<DriverSession> res = await _session.register(
      email: _email,
      name: _name,
      phone: _phone,
      password: _password,
      vehiclePlate: _vehiclePlate,
      capacityKg: int.parse(_capacity),
      turnstileToken: turnstileToken,
    );

    res.fold(
      (DriverSession _) {
        _submitting = false;
        _successMessage =
            'Registration received. An administrator will approve your account.';
        notifyListeners();
        _router.replaceAll(const PendingApprovalRoute());
      },
      (Failure failure) =>
          _refused(failure, submittedTurnstileToken: hasToken),
    );
  }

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

  void backToLogin() {
    _router.pop();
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

    if (f is AppUpdateRequiredFailure) {
      notifyListeners();
      _router.replaceAll(const UpdateRequiredRoute());

      return;
    }

    if (f is SignInDelayedFailure) {
      _error = null;
      delayFor(f.wait);
    } else {
      _error = f.message;
    }

    notifyListeners();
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
