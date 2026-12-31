import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/mixins/sign_in_delay_mixin.dart';
import 'package:kinetix_courier/models/auth/current_user.dart';
import 'package:kinetix_courier/models/auth/two_factor_setup.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/auth/two_factor_settings_state.dart';

@injectable
class TwoFactorSettingsViewModel extends ChangeNotifier
    with SafeNotifyMixin, SignInDelayMixin {
  TwoFactorSettingsViewModel(this._session, this._router);

  static final RegExp _sixDigits = new RegExp(r'^\d{6}$');

  final SessionRepository _session;
  final AppRouterState _router;

  int _userId = 0;
  String _email = '';
  bool _isTwoFactorEnabled = false;
  TwoFactorSetup? _pendingSetup;
  bool _submitting = false;
  Failure? _error;
  TwoFactorActionFeedback? _feedback;
  String _password = '';
  String _code = '';

  TwoFactorSettingsState get state => new TwoFactorSettingsState(
    email: _email,
    isTwoFactorEnabled: _isTwoFactorEnabled,
    pendingSetup: _pendingSetup,
    submitting: _submitting,
    error: delayFailure ?? _error,
    feedback: _feedback,
  );

  bool get canSubmit => !_submitting && !delayed;

  void bind({required CurrentUser user}) {
    _userId = user.userId;
    _email = user.email;
    _isTwoFactorEnabled = user.isTwoFactorEnabled;
    _pendingSetup = null;
    _submitting = false;
    _error = null;
    _feedback = null;
    _password = '';
    _code = '';
    safeNotifyListeners();
  }

  void setPassword(String value) {
    _password = value;
  }

  void setCode(String value) {
    _code = value;
  }

  void dismissFeedback() {
    if (_feedback == null) {
      return;
    }

    _feedback = null;
    safeNotifyListeners();
  }

  void cancelPendingSetup() {
    if (_submitting || _pendingSetup == null) {
      return;
    }

    _pendingSetup = null;
    _code = '';
    _error = null;
    safeNotifyListeners();
  }

  void close() {
    _router.pop();
  }

  Future<void> requestSetup() async {
    if (_submitting || delayed || _userId <= 0) {
      return;
    }

    final String password = _password;
    if (password.trim().isEmpty) {
      _error = const ValidationFailure(ValidationReason.passwordRequired);
      _feedback = null;
      safeNotifyListeners();

      return;
    }

    _submitting = true;
    _error = null;
    _feedback = null;
    safeNotifyListeners();

    final Result<TwoFactorSetup> result = await _session.setupTwoFactor(
      userId: _userId,
      password: password,
    );

    if (isDisposed) {
      return;
    }

    _submitting = false;

    switch (result) {
      case Ok<TwoFactorSetup>(:final TwoFactorSetup value):
        _pendingSetup = value;
        _code = '';
        _error = null;
      case Err<TwoFactorSetup>(:final Failure failure):
        _handleFailure(failure);
    }

    safeNotifyListeners();
  }

  Future<void> confirmEnable() async {
    if (_submitting || delayed || _userId <= 0) {
      return;
    }

    final String password = _password;
    final String code = _code.trim();
    if (password.trim().isEmpty) {
      _error = const ValidationFailure(ValidationReason.passwordRequired);
      _feedback = null;
      safeNotifyListeners();

      return;
    }

    if (!_sixDigits.hasMatch(code)) {
      _error = const ValidationFailure(ValidationReason.twoFactorCodeSixDigits);
      _feedback = null;
      safeNotifyListeners();

      return;
    }

    _submitting = true;
    _error = null;
    _feedback = null;
    safeNotifyListeners();

    final Result<Unit> result = await _session.enableTwoFactor(
      userId: _userId,
      password: password,
      code: code,
    );

    if (isDisposed) {
      return;
    }

    _submitting = false;

    switch (result) {
      case Ok<Unit>():
        _isTwoFactorEnabled = true;
        _pendingSetup = null;
        _password = '';
        _code = '';
        _error = null;
        _feedback = TwoFactorActionFeedback.enabled;
      case Err<Unit>(:final Failure failure):
        _handleFailure(failure);
    }

    safeNotifyListeners();
  }

  Future<void> confirmDisable() async {
    if (_submitting || delayed || _userId <= 0) {
      return;
    }

    final String password = _password;
    final String code = _code.trim();
    if (password.trim().isEmpty) {
      _error = const ValidationFailure(ValidationReason.passwordRequired);
      _feedback = null;
      safeNotifyListeners();

      return;
    }

    if (!_sixDigits.hasMatch(code)) {
      _error = const ValidationFailure(ValidationReason.twoFactorCodeSixDigits);
      _feedback = null;
      safeNotifyListeners();

      return;
    }

    _submitting = true;
    _error = null;
    _feedback = null;
    safeNotifyListeners();

    final Result<Unit> result = await _session.disableTwoFactor(
      userId: _userId,
      password: password,
      code: code,
    );

    if (isDisposed) {
      return;
    }

    _submitting = false;

    switch (result) {
      case Ok<Unit>():
        _isTwoFactorEnabled = false;
        _pendingSetup = null;
        _password = '';
        _code = '';
        _error = null;
        _feedback = TwoFactorActionFeedback.disabled;
      case Err<Unit>(:final Failure failure):
        _handleFailure(failure);
    }

    safeNotifyListeners();
  }

  void _handleFailure(Failure failure) {
    switch (failure) {
      case SignInDelayedFailure(:final Duration wait):
        _error = null;
        delayFor(wait);
      case RefusedFailure(reason: RefusedReason.twoFactorAlreadyEnabled):
        _isTwoFactorEnabled = true;
        _pendingSetup = null;
        _error = failure;
      case RefusedFailure(reason: RefusedReason.twoFactorNotEnabled):
        _isTwoFactorEnabled = false;
        _pendingSetup = null;
        _error = failure;
      default:
        _error = failure;
    }
  }
}
