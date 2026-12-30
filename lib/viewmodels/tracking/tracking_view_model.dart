import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/repositories/tracking/duty_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/state/state.dart';

@injectable
class TrackingViewModel extends ChangeNotifier with SafeNotifyMixin {
  TrackingViewModel(
    this._router,
    this._connection,
    this._orders,
    this._duty,
    this._session,
  ) {
    _connSub = _connection.statusStream.listen(_onStatus);
    _pingSub = _duty.sent.listen(_onPing);
    _availabilitySub = _duty.availability.listen(_onAvailability);
    _problemSub = _duty.problems.listen(_onProblem);
    _jobSub = _orders.watchJobs().listen(_onJob);
    _endSub = _connection.sessionEnded.listen(
      (SessionEnd end) => unawaited(_onSessionEnded(end)),
    );
    unawaited(_init());
  }

  final AppRouterState _router;
  final ConnectionRepository _connection;
  final OrderRepository _orders;
  final DutyRepository _duty;
  final SessionRepository _session;

  StreamSubscription<ConnectionStatus>? _connSub;
  StreamSubscription<TelemetryPing>? _pingSub;
  StreamSubscription<DriverAvailability>? _availabilitySub;
  StreamSubscription<Failure>? _problemSub;
  StreamSubscription<JobUpdate>? _jobSub;
  StreamSubscription<SessionEnd>? _endSub;

  TrackingState _state = const TrackingConnecting();
  ConnectionStatus _conn = ConnectionStatus.connecting;
  DriverAvailability _availability = DriverAvailability.offline;
  List<Order> _activeOrders = <Order>[];
  List<Order> _recentDispatches = <Order>[];
  bool _loadingDispatches = false;
  bool _dispatchesLoadedOnce = false;
  Failure? _dispatchError;
  TelemetryPing? _lastPing;
  Failure? _problem;
  bool _permissionBlocked = false;
  int? _showOrderId;

  TrackingState get state => _state;

  Future<void> openSettings() => _duty.openAppSettings();

  void openOrder(Order order) {
    _showOrderId = order.id.value;
    _router.push(new OrderRoute(order: order));
  }

  void openCredential() {
    _router.push(const CredentialRoute());
  }

  Future<void> refreshDispatches() async {
    if (_loadingDispatches || isDisposed) {
      return;
    }

    _loadingDispatches = true;
    _dispatchError = null;
    _recompute();

    final Result<CourierDispatchPage> res = await _orders.listDispatches(
      limit: 20,
    );

    if (isDisposed) {
      return;
    }

    _loadingDispatches = false;
    _dispatchesLoadedOnce = true;

    switch (res) {
      case Ok<CourierDispatchPage>(:final CourierDispatchPage value):
        _recentDispatches = value.orders;
        _dispatchError = null;
      case Err<CourierDispatchPage>(:final Failure failure):
        _dispatchError = failure;
    }

    _recompute();
  }

  Future<void> _init() async {
    final DriverSession? s = await _session.currentSession();

    if (isDisposed) {
      return;
    }

    if (s == null) {
      _router.replaceAll(const LoginRoute());

      return;
    }

    await _connection.connect(s);
  }

  Future<void> toggleDuty() async {
    final Result<DriverAvailability> res = _duty.onDuty
        ? await _duty.goOffDuty()
        : await _duty.goOnDuty();

    if (isDisposed) {
      return;
    }

    switch (res) {
      case Ok<DriverAvailability>(:final DriverAvailability value):
        _availability = value;
        _problem = null;
        _permissionBlocked = false;
      case Err<DriverAvailability>(:final Failure failure):
        _problem = failure;
        _permissionBlocked = failure is PermissionFailure;
    }

    _recompute();
  }

  Future<void> logout() async {
    await _duty.goOffDuty();
    await _connection.disconnect();
    await _session.logout();
    if (!isDisposed) {
      _router.replaceAll(const LoginRoute());
    }
  }

  Future<void> _onSessionEnded(SessionEnd end) async {
    await _duty.goOffDuty();
    await _connection.disconnect();

    if (isDisposed) {
      return;
    }

    switch (end) {
      case SessionSignedOut():
        await _session.logout();
        if (!isDisposed) {
          _router.replaceAll(const LoginRoute());
        }
      case SessionNotApproved():
        _router.replaceAll(const PendingApprovalRoute());
      case SessionUpdateRequired(
        :final String? minimumVersion,
        :final String? storeUrl,
      ):
        _router.replaceAll(
          new UpdateRequiredRoute(
            minimumVersion: minimumVersion,
            storeUrl: storeUrl,
          ),
        );
    }
  }

  void _onStatus(ConnectionStatus s) {
    _conn = s;
    _recompute();

    if (s == ConnectionStatus.connected && !_dispatchesLoadedOnce) {
      unawaited(refreshDispatches());
    }
  }

  void _onPing(TelemetryPing p) {
    _lastPing = p;
    _recompute();
  }

  void _onAvailability(DriverAvailability availability) {
    _availability = availability;
    _recompute();
  }

  void _onProblem(Failure failure) {
    _problem = failure;
    _recompute();
  }

  void _onJob(JobUpdate update) {
    switch (update) {
      case JobActive(:final Order order, :final List<Order> activeOrders):
        if (activeOrders.isNotEmpty) {
          _activeOrders = activeOrders
              .where(_isActiveOrder)
              .toList(growable: false);
        } else if (_isActiveOrder(order)) {
          _activeOrders = <Order>[
            for (final Order existing in _activeOrders)
              if (existing.id != order.id) existing,
            order,
          ];
        } else {
          _activeOrders = _activeOrders
              .where((Order existing) => existing.id != order.id)
              .toList(growable: false);
          if (order.id.value == _showOrderId) {
            _showOrderId = null;
          }
        }

        if (_isActiveOrder(order) && order.id.value != _showOrderId) {
          _showOrderId = order.id.value;
          _router.push(new OrderRoute(order: order));
        }
      case JobNone():
        _activeOrders = const <Order>[];
        _showOrderId = null;
      case JobCancelled(:final OrderId id) || JobUnassigned(:final OrderId id):
        _activeOrders = _activeOrders
            .where((Order existing) => existing.id != id)
            .toList(growable: false);
        if (id.value == _showOrderId) {
          _showOrderId = null;
        }
    }

    _recompute();
  }

  bool _isActiveOrder(Order order) {
    return order.status == OrderStatus.assigned ||
        order.status == OrderStatus.pickedUp;
  }

  DriverAvailability get _shownAvailability {
    if (!_duty.onDuty) {
      return DriverAvailability.offline;
    }

    return _activeOrders.isNotEmpty ? DriverAvailability.busy : _availability;
  }

  void _recompute() {
    _state = switch (_conn) {
      ConnectionStatus.disconnected => const TrackingOffline(),
      ConnectionStatus.connecting => const TrackingConnecting(),
      ConnectionStatus.reconnecting => const TrackingConnecting(),
      ConnectionStatus.connected => new TrackingOnline(
        connection: _conn,
        onDuty: _duty.onDuty,
        availability: _shownAvailability,
        permissionBlocked: _permissionBlocked,
        lastPing: _lastPing,
        lastProblem: _problem,
        activeOrders: List<Order>.unmodifiable(_activeOrders),
        recentDispatches: List<Order>.unmodifiable(_recentDispatches),
        loadingDispatches: _loadingDispatches,
        dispatchError: _dispatchError,
      ),
    };
    safeNotifyListeners();
  }

  @override
  void dispose() {
    unawaited(_connSub?.cancel());
    unawaited(_pingSub?.cancel());
    unawaited(_availabilitySub?.cancel());
    unawaited(_problemSub?.cancel());
    unawaited(_jobSub?.cancel());
    unawaited(_endSub?.cancel());
    super.dispose();
  }
}
