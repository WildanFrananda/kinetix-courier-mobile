import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/device/store_launcher.dart';

@injectable
class UpdateRequiredViewModel extends ChangeNotifier with SafeNotifyMixin {
  UpdateRequiredViewModel(this._router, this._storeLauncher);

  final AppRouterState _router;
  final StoreLauncher _storeLauncher;

  String? _minimumVersion;
  String? _storeUrl;

  String? get minimumVersion => _minimumVersion;
  String? get storeUrl => _storeUrl;
  bool get canOpenStore => _storeUrl != null && _storeUrl!.isNotEmpty;

  void bind({String? minimumVersion, String? storeUrl}) {
    _minimumVersion = minimumVersion;
    _storeUrl = storeUrl;
  }

  Future<void> openStore() async {
    final String? url = _storeUrl;
    if (url == null || url.isEmpty) {
      return;
    }

    await _storeLauncher.openStoreUrl(url);
  }

  void tryAgain() => _router.replaceAll(const SplashRoute());
}
