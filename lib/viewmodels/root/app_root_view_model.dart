import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/seal/holder_runtime.dart';
import 'package:webview_flutter/webview_flutter.dart';

@lazySingleton
class AppRootViewModel {
  AppRootViewModel(
    this.routerState,
    this._connection,
    this._holderRuntime,
    this._push,
  ) {
    unawaited(_push.start());
  }

  final AppRouterState routerState;
  final ConnectionRepository _connection;
  final HolderRuntime _holderRuntime;
  final PushNotificationRepository _push;

  WebViewController get holderController => _holderRuntime.controller;

  void onAppResumed() {
    _connection.onResume();
    unawaited(_push.onAppResumed());
  }
}
