import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/auth/approval_check_state.dart';

@injectable
class PendingApprovalViewModel extends ChangeNotifier with SafeNotifyMixin {
  PendingApprovalViewModel(this._router, this._session);

  final AppRouterState _router;
  final SessionRepository _session;

  ApprovalCheckState _state = const ApprovalWaiting();

  ApprovalCheckState get state => _state;

  Future<void> checkAgain() async {
    if (_state is ApprovalChecking) {
      return;
    }

    _show(const ApprovalChecking());

    final Result<DriverProfile> standing = await _session.standing();

    if (isDisposed) {
      return;
    }

    switch (standing) {
      case Ok<DriverProfile>():
        _router.replaceAll(const TrackingRoute());
      case Err<DriverProfile>(:final Failure failure)
          when failure is PendingApprovalFailure:
        _show(const ApprovalStillPending());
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
        await backToLogin();
      case Err<DriverProfile>(:final Failure failure):
        _show(new ApprovalCheckFailed(failure));
    }
  }

  Future<void> backToLogin() async {
    await _session.logout();
    if (!isDisposed) {
      _router.replaceAll(const LoginRoute());
    }
  }

  void _show(ApprovalCheckState state) {
    _state = state;
    safeNotifyListeners();
  }
}
