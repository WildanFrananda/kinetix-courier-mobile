import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/core.dart';

mixin SignInDelayMixin on ChangeNotifier {
  static const Duration _tick = Duration(seconds: 1);

  DateTime? _retryAt;
  Timer? _ticker;
  bool _delayDisposed = false;

  bool get delayed => _left() != null;

  SignInDelayedFailure? get delayFailure {
    final Duration? left = _left();

    return left == null ? null : new SignInDelayedFailure(left);
  }

  void delayFor(Duration wait) {
    if (_delayDisposed) {
      return;
    }

    _retryAt = clock.now().add(wait);
    _ticker?.cancel();
    _ticker = new Timer.periodic(_tick, (_) => _onTick());
  }

  @override
  void dispose() {
    _delayDisposed = true;
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }

  void _onTick() {
    if (_delayDisposed) {
      _ticker?.cancel();
      _ticker = null;

      return;
    }

    if (_left() == null) {
      _ticker?.cancel();
      _ticker = null;
      _retryAt = null;
    }

    notifyListeners();
  }

  Duration? _left() {
    final DateTime? retryAt = _retryAt;
    if (retryAt == null) {
      return null;
    }

    final Duration left = retryAt.difference(clock.now());

    return left > Duration.zero ? left : null;
  }
}
