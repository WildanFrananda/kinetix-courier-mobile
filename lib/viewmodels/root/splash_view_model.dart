import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';

@injectable
class SplashViewModel extends ChangeNotifier with SafeNotifyMixin {
  SplashViewModel(this._router, this._session) {
    unawaited(_bootstrap());
  }

  final AppRouterState _router;
  final SessionRepository _session;

  Future<void> _bootstrap() async {
    final DriverSession? session = await _session.currentSession();

    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (isDisposed) {
      return;
    }

    if (session == null) {
      _router.replaceAll(const LoginRoute());

      return;
    }

    final Result<DriverProfile> standing = await _session.standing();

    if (isDisposed) {
      return;
    }

    switch (standing) {
      case Ok<DriverProfile>():
        _router.replaceAll(const TrackingRoute());
      case Err<DriverProfile>(:final Failure failure)
          when failure is PendingApprovalFailure:
        _router.replaceAll(const PendingApprovalRoute());
      case Err<DriverProfile>(:final AppUpdateRequiredFailure failure):
        _router.replaceAll(
          new UpdateRequiredRoute(
            minimumVersion: failure.minimumVersion,
            storeUrl: failure.storeUrl,
          ),
        );
      case Err<DriverProfile>(:final Failure failure)
          when failure is AuthFailure ||
              failure is RegistrationIncompleteFailure:
        await _session.logout();
        if (!isDisposed) {
          _router.replaceAll(const LoginRoute());
        }
      case Err<DriverProfile>():
        _router.replaceAll(const TrackingRoute());
    }
  }
}
