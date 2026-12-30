import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/seal/holder_runtime.dart';
import 'package:webview_flutter/webview_flutter.dart';

@lazySingleton
class AppRootViewModel {
  AppRootViewModel(this.routerState, this._connection, this._holderRuntime);

  final AppRouterState routerState;
  final ConnectionRepository _connection;
  final HolderRuntime _holderRuntime;

  WebViewController get holderController => _holderRuntime.controller;

  void onAppResumed() {
    _connection.onResume();
  }
}
