import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/credential/credential_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/device/screen_wake.dart';
import 'package:kinetix_courier/services/device/share_sheet.dart';
import 'package:kinetix_courier/state/credential/present_ui_state.dart';

@injectable
class PresentViewModel extends ChangeNotifier with SafeNotifyMixin {
  PresentViewModel(this._router, this._credentials, this._wake, this._share);

  static const Duration frameInterval = Duration(milliseconds: 450);

  final AppRouterState _router;
  final CredentialRepository _credentials;
  final ScreenWake _wake;
  final ShareSheet _share;

  PresentUiState _state = const PresentScanning();
  Timer? _frames;
  bool _reading = false;
  bool _wakelockHeld = false;
  bool _reduceMotion = false;

  PresentUiState get state => _state;

  void setReduceMotion({required bool enabled}) {
    if (_reduceMotion == enabled) {
      return;
    }

    _reduceMotion = enabled;
    if (enabled && _state is PresentAnswering) {
      final PresentAnswering current = _state as PresentAnswering;
      if (!current.paused) {
        _stopFrames();
        _state = new PresentAnswering(
          current.offer,
          current.answer,
          current.frame,
          paused: true,
        );
        safeNotifyListeners();
      }
    }
  }

  Future<void> scanned(String text) async {
    if (_reading || _state is! PresentScanning || isDisposed) {
      return;
    }

    _reading = true;

    final Result<PresentationOffer> offer = await _credentials.offerFor(text);

    _reading = false;
    if (isDisposed) {
      return;
    }

    _state = offer.fold(
      PresentAsking.new,
      (Failure failure) => new PresentScanning(error: failure),
    );
    safeNotifyListeners();
  }

  Future<void> confirm() async {
    final PresentUiState asked = _state;

    if (asked is! PresentAsking || isDisposed) {
      return;
    }

    _state = new PresentProving(asked.offer);
    safeNotifyListeners();

    _wakelockHeld = true;
    await _wake.keepOn();

    if (isDisposed) {
      await _releaseWake();

      return;
    }

    final Result<PresentedAnswer> answer = await _credentials.present(
      asked.offer,
    );

    await _releaseWake();

    if (isDisposed) {
      return;
    }

    final bool startPaused = _reduceMotion;
    _state = answer.fold(
      (PresentedAnswer value) => new PresentAnswering(
        asked.offer,
        value,
        0,
        paused: startPaused || value.frames.length <= 1,
      ),
      (Failure failure) => new PresentAsking(asked.offer, error: failure),
    );

    if (_state case PresentAnswering(
      :final PresentedAnswer answer,
      paused: false,
    ) when answer.frames.length > 1) {
      _startFrames();
    }

    safeNotifyListeners();
  }

  void togglePause() {
    if (_state case PresentAnswering(
      :final PresentationOffer offer,
      :final PresentedAnswer answer,
      :final int frame,
      :final bool paused,
    ) when answer.frames.length > 1) {
      final bool nextPaused = !paused;
      if (nextPaused) {
        _stopFrames();
      } else {
        _startFrames();
      }

      _state = new PresentAnswering(offer, answer, frame, paused: nextPaused);
      safeNotifyListeners();
    }
  }

  void nextFrame() {
    if (_state case PresentAnswering(
      :final PresentationOffer offer,
      :final PresentedAnswer answer,
      :final int frame,
      :final bool paused,
    )) {
      _state = new PresentAnswering(
        offer,
        answer,
        (frame + 1) % answer.frames.length,
        paused: paused,
      );
      safeNotifyListeners();
    }
  }

  void previousFrame() {
    if (_state case PresentAnswering(
      :final PresentationOffer offer,
      :final PresentedAnswer answer,
      :final int frame,
      :final bool paused,
    )) {
      _state = new PresentAnswering(
        offer,
        answer,
        (frame - 1 + answer.frames.length) % answer.frames.length,
        paused: paused,
      );
      safeNotifyListeners();
    }
  }

  Future<void> shareLink() async {
    if (_state case PresentAnswering(:final PresentedAnswer answer)) {
      await _share.share(answer.link.toString());
    }
  }

  void decline() {
    _stopFrames();
    _state = const PresentScanning();
    safeNotifyListeners();
  }

  void done() {
    _stopFrames();
    _router.pop();
  }

  void _startFrames() {
    _stopFrames();
    _frames = new Timer.periodic(frameInterval, (_) => _nextFrame());
  }

  void _nextFrame() {
    if (isDisposed) {
      _stopFrames();

      return;
    }

    if (_state case PresentAnswering(
      :final PresentationOffer offer,
      :final PresentedAnswer answer,
      :final int frame,
      paused: false,
    )) {
      _state = new PresentAnswering(
        offer,
        answer,
        (frame + 1) % answer.frames.length,
      );
      safeNotifyListeners();
    }
  }

  Future<void> _releaseWake() async {
    if (!_wakelockHeld) {
      return;
    }

    _wakelockHeld = false;
    await _wake.release();
  }

  void _stopFrames() {
    _frames?.cancel();
    _frames = null;
  }

  @override
  void dispose() {
    _stopFrames();
    if (_wakelockHeld) {
      unawaited(_releaseWake());
    }
    super.dispose();
  }
}
