import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_device_snapshot.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/state/notification/notification_settings_state.dart';

@injectable
class NotificationSettingsViewModel extends ChangeNotifier
    with SafeNotifyMixin {
  NotificationSettingsViewModel(this._push) {
    _state = new NotificationSettingsState(registration: _push.currentSnapshot);
    _snapshotSub = _push.snapshots.listen(_onSnapshot);
    unawaited(refresh());
  }

  final PushNotificationRepository _push;

  StreamSubscription<PushDeviceSnapshot>? _snapshotSub;
  NotificationSettingsState _state = const NotificationSettingsState();

  NotificationSettingsState get state => _state;

  String get platformWireName => _push.platformWireName;

  Future<void> refresh() async {
    final (
      NotificationPermissionStatus permission,
      PushDeviceSnapshot snapshot,
    ) = await (
      _push.checkPermission(),
      _push.refreshLocalSnapshot(),
    ).wait;

    if (isDisposed) {
      return;
    }

    _state = _state.copyWith(
      permissionStatus: permission,
      registration: snapshot,
    );
    safeNotifyListeners();
  }

  Future<void> requestPermission() async {
    if (_state.requestingPermission || isDisposed) {
      return;
    }

    _state = _state.copyWith(requestingPermission: true, syncError: null);
    safeNotifyListeners();

    final NotificationPermissionStatus permission = await _push
        .requestPermission();
    if (isDisposed) {
      return;
    }

    _state = _state.copyWith(
      requestingPermission: false,
      permissionStatus: permission,
    );
    safeNotifyListeners();
  }

  Future<void> syncDeviceRegistration() async {
    if (_state.syncing || isDisposed) {
      return;
    }

    _state = _state.copyWith(
      syncing: true,
      syncSucceeded: false,
      syncError: null,
    );
    safeNotifyListeners();

    final Result<PushDeviceSnapshot> result = await _push
        .registerDeviceIfNeeded(force: true);
    if (isDisposed) {
      return;
    }

    switch (result) {
      case Ok<PushDeviceSnapshot>(:final PushDeviceSnapshot value):
        _state = _state.copyWith(
          syncing: false,
          registration: value,
          syncSucceeded: true,
          syncError: null,
        );
      case Err<PushDeviceSnapshot>(:final Failure failure):
        _state = _state.copyWith(
          syncing: false,
          syncSucceeded: false,
          syncError: failure,
        );
    }

    safeNotifyListeners();
  }

  Future<void> openSystemSettings() async {
    await _push.openSystemNotificationSettings();
  }

  void _onSnapshot(PushDeviceSnapshot snapshot) {
    if (isDisposed) {
      return;
    }

    _state = _state.copyWith(registration: snapshot);
    safeNotifyListeners();
  }

  @override
  void dispose() {
    unawaited(_snapshotSub?.cancel());
    super.dispose();
  }
}
