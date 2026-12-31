import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart' hide Order;
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/repositories/tracking/duty_repository.dart';
import 'package:kinetix_courier/repositories/wallet/wallet_repository.dart';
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
    this._wallet,
    this._push,
  ) {
    _offlineQueuedCount = _duty.queuedOfflineCount;
    _pushRegistrationStatus = _push.currentSnapshot.status;
    _connSub = _connection.statusStream.listen(_onStatus);
    _pingSub = _duty.sent.listen(_onPing);
    _availabilitySub = _duty.availability.listen(_onAvailability);
    _problemSub = _duty.problems.listen(_onProblem);
    _offlineQueueSub = _duty.offlineQueueCount.listen(_onOfflineQueueCount);
    _jobSub = _orders.watchJobs().listen(_onJob);
    _twoFactorSub = _session.twoFactorEnabledChanges.listen(
      _onTwoFactorEnabledChanged,
    );
    _pushSnapshotSub = _push.snapshots.listen(_onPushSnapshot);
    _pushTapSub = _push.taps.listen(_onPushTap);
    _endSub = _connection.sessionEnded.listen(
      (SessionEnd end) => unawaited(_onSessionEnded(end)),
    );
    unawaited(_init());
  }

  static const int _pageSize = 20;

  final AppRouterState _router;
  final ConnectionRepository _connection;
  final OrderRepository _orders;
  final DutyRepository _duty;
  final SessionRepository _session;
  final WalletRepository _wallet;
  final PushNotificationRepository _push;

  StreamSubscription<ConnectionStatus>? _connSub;
  StreamSubscription<TelemetryPing>? _pingSub;
  StreamSubscription<DriverAvailability>? _availabilitySub;
  StreamSubscription<Failure>? _problemSub;
  StreamSubscription<int>? _offlineQueueSub;
  StreamSubscription<JobUpdate>? _jobSub;
  StreamSubscription<bool>? _twoFactorSub;
  StreamSubscription<PushDeviceSnapshot>? _pushSnapshotSub;
  StreamSubscription<PushNotificationTap>? _pushTapSub;
  StreamSubscription<SessionEnd>? _endSub;

  TrackingState _state = const TrackingConnecting();
  ConnectionStatus _conn = ConnectionStatus.connecting;
  DriverAvailability _availability = DriverAvailability.offline;
  List<Order> _activeOrders = <Order>[];
  List<Order> _recentDispatches = <Order>[];
  String? _dispatchStatusFilter;
  int? _nextDispatchCursor;
  bool _loadingDispatches = false;
  bool _loadingMoreDispatches = false;
  bool _dispatchesLoadedOnce = false;
  bool _hasConnectedOnce = false;
  Failure? _dispatchError;
  TelemetryPing? _lastPing;
  Failure? _problem;
  bool _permissionBlocked = false;
  bool _togglingDuty = false;
  int _offlineQueuedCount = 0;
  int? _showOrderId;

  CurrentUser? _accountUser;
  DriverProfile? _driverProfile;
  bool _loadingAccount = false;
  bool _accountLoadedOnce = false;
  Failure? _accountError;
  DriverWallet? _driverWallet;
  bool _loadingWallet = false;
  bool _walletLoadedOnce = false;
  Failure? _walletError;
  Order? _recentlyDeliveredOrder;
  NotificationPermissionStatus _notificationPermissionStatus =
      NotificationPermissionStatus.granted;
  PushRegistrationStatus _pushRegistrationStatus =
      PushRegistrationStatus.unregistered;
  bool _notificationPromptDismissed = false;

  TrackingState get state => _state;

  Future<void> openSettings() => _duty.openAppSettings();

  void openNotificationSettings() {
    _router.push(const NotificationSettingsRoute());
  }

  Future<void> refreshNotificationStatus() async {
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

    _notificationPermissionStatus = permission;
    _pushRegistrationStatus = snapshot.status;
    _recompute();
  }

  Future<void> requestNotificationPermission() async {
    final NotificationPermissionStatus permission = await _push
        .requestPermission();
    if (isDisposed) {
      return;
    }

    _notificationPermissionStatus = permission;
    _recompute();
  }

  Future<void> openSystemNotificationSettings() async {
    await _push.openSystemNotificationSettings();
  }

  void dismissNotificationPrompt() {
    if (_notificationPromptDismissed) {
      return;
    }

    _notificationPromptDismissed = true;
    _recompute();
  }

  void openOrder(Order order) {
    if (_isActiveOrder(order)) {
      _showOrderId = order.id.value;
    }

    _router.push(new OrderRoute(order: order));
  }

  void openCredential() {
    _router.push(const CredentialRoute());
  }

  void openTwoFactorSettings() {
    final CurrentUser? user = _accountUser;
    if (user == null) {
      return;
    }

    _router.push(new TwoFactorSettingsRoute(user: user));
  }

  Future<void> refreshDutyWorkspace() async {
    await (refreshDispatches(), refreshWallet()).wait;
  }

  Future<void> refreshWallet() async {
    if (_loadingWallet || isDisposed) {
      return;
    }

    _loadingWallet = true;
    _walletError = null;
    _recompute();

    final Result<DriverWallet> res = await _wallet.balance();

    if (isDisposed) {
      return;
    }

    _loadingWallet = false;
    _walletLoadedOnce = true;

    switch (res) {
      case Ok<DriverWallet>(:final DriverWallet value):
        _driverWallet = value;
        _walletError = null;
      case Err<DriverWallet>(:final Failure failure):
        _walletError = failure;
    }

    _recompute();
  }

  void dismissDeliveredBanner() {
    if (_recentlyDeliveredOrder == null) {
      return;
    }

    _recentlyDeliveredOrder = null;
    _recompute();
  }

  Future<void> setDispatchFilter(String? status) async {
    if (_dispatchStatusFilter == status && _dispatchesLoadedOnce) {
      return;
    }

    _dispatchStatusFilter = status;
    _nextDispatchCursor = null;
    await refreshDispatches();
  }

  Future<void> refreshDispatches() async {
    if (_loadingDispatches || isDisposed) {
      return;
    }

    _loadingDispatches = true;
    _loadingMoreDispatches = false;
    _dispatchError = null;
    _recompute();

    final Result<CourierDispatchPage> res = await _orders.listDispatches(
      status: _dispatchStatusFilter,
      limit: _pageSize,
    );

    if (isDisposed) {
      return;
    }

    _loadingDispatches = false;
    _dispatchesLoadedOnce = true;

    switch (res) {
      case Ok<CourierDispatchPage>(:final CourierDispatchPage value):
        _recentDispatches = value.orders;
        _nextDispatchCursor = value.nextCursor;
        _dispatchError = null;
      case Err<CourierDispatchPage>(:final Failure failure):
        _dispatchError = failure;
    }

    _recompute();
  }

  Future<void> loadMoreDispatches() async {
    final int? cursor = _nextDispatchCursor;
    if (cursor == null ||
        _loadingDispatches ||
        _loadingMoreDispatches ||
        isDisposed) {
      return;
    }

    _loadingMoreDispatches = true;
    _dispatchError = null;
    _recompute();

    final Result<CourierDispatchPage> res = await _orders.listDispatches(
      status: _dispatchStatusFilter,
      limit: _pageSize,
      before: cursor,
    );

    if (isDisposed) {
      return;
    }

    _loadingMoreDispatches = false;

    switch (res) {
      case Ok<CourierDispatchPage>(:final CourierDispatchPage value):
        final Set<OrderId> seen = <OrderId>{
          for (final Order existing in _recentDispatches) existing.id,
        };
        _recentDispatches = <Order>[
          ..._recentDispatches,
          for (final Order next in value.orders)
            if (seen.add(next.id)) next,
        ];
        _nextDispatchCursor = value.nextCursor;
        _dispatchError = null;
      case Err<CourierDispatchPage>(:final Failure failure):
        _dispatchError = failure;
    }

    _recompute();
  }

  Future<void> loadAccountProfile({bool force = false}) async {
    if (force || !_walletLoadedOnce) {
      unawaited(refreshWallet());
    }
    unawaited(refreshNotificationStatus());

    if (_loadingAccount || (_accountLoadedOnce && !force) || isDisposed) {
      return;
    }

    _loadingAccount = true;
    _accountError = null;
    _recompute();

    final (Result<CurrentUser> userRes, Result<DriverProfile> standingRes) =
        await (_session.currentUser(), _session.standing()).wait;

    if (isDisposed) {
      return;
    }

    _loadingAccount = false;
    _accountLoadedOnce = true;

    Failure? firstError;

    switch (userRes) {
      case Ok<CurrentUser>(:final CurrentUser value):
        _accountUser = value;
      case Err<CurrentUser>(:final Failure failure):
        firstError = failure;
    }

    switch (standingRes) {
      case Ok<DriverProfile>(:final DriverProfile value):
        _driverProfile = value;
      case Err<DriverProfile>(:final Failure failure):
        firstError ??= failure;
    }

    _accountError = (_accountUser == null && _driverProfile == null)
        ? firstError
        : null;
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
    unawaited(refreshNotificationStatus());
    unawaited(_push.registerDeviceIfNeeded());
  }

  Future<void> toggleDuty() async {
    if (_togglingDuty || isDisposed) {
      return;
    }

    _togglingDuty = true;

    final Result<DriverAvailability> res;
    try {
      res = _duty.onDuty ? await _duty.goOffDuty() : await _duty.goOnDuty();
    } finally {
      _togglingDuty = false;
    }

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
    if (s == ConnectionStatus.connected) {
      _hasConnectedOnce = true;
    }
    _recompute();

    if (s == ConnectionStatus.connected && !_dispatchesLoadedOnce) {
      unawaited(refreshDispatches());
    }

    if (s == ConnectionStatus.connected && !_walletLoadedOnce) {
      unawaited(refreshWallet());
    }
  }

  void _onTwoFactorEnabledChanged(bool enabled) {
    final CurrentUser? current = _accountUser;
    if (current == null || current.isTwoFactorEnabled == enabled) {
      return;
    }

    _accountUser = current.copyWith(isTwoFactorEnabled: enabled);
    _recompute();
  }

  void _onPushSnapshot(PushDeviceSnapshot snapshot) {
    if (_pushRegistrationStatus == snapshot.status || isDisposed) {
      return;
    }

    _pushRegistrationStatus = snapshot.status;
    _recompute();
  }

  void _onPushTap(PushNotificationTap tap) {
    if (isDisposed) {
      return;
    }

    if (tap case ChatNotificationTap()) {
      _router.push(const ChatInboxRoute());

      return;
    }

    if (tap case DispatchNotificationTap(
      :final int? orderId,
      :final String? orderNumber,
    )) {
      for (final Order active in _activeOrders) {
        final bool idMatches = orderId != null && active.id.value == orderId;
        final bool numberMatches =
            orderNumber != null && active.orderNumber == orderNumber;
        if (idMatches || numberMatches) {
          openOrder(active);

          return;
        }
      }

      unawaited(refreshDispatches());
    }
  }

  void _onPing(TelemetryPing p) {
    _lastPing = p;
    if (_problem is PermissionFailure) {
      _problem = null;
      _permissionBlocked = false;
    }
    _recompute();
  }

  void _onAvailability(DriverAvailability availability) {
    _availability = availability;
    _recompute();
  }

  void _onProblem(Failure failure) {
    if (_togglingDuty && failure is PermissionFailure) {
      return;
    }

    _problem = failure;
    _recompute();
  }

  void _onOfflineQueueCount(int count) {
    _offlineQueuedCount = count;
    _recompute();
  }

  void _onJob(JobUpdate update) {
    switch (update) {
      case JobActive(:final Order order, :final List<Order> activeOrders):
        final bool wasDelivered = order.status == OrderStatus.delivered;
        if (wasDelivered) {
          _recentlyDeliveredOrder = order;
          unawaited(refreshDispatches());
          unawaited(refreshWallet());
        }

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
    if (_conn == ConnectionStatus.disconnected) {
      _state = const TrackingOffline();
      safeNotifyListeners();

      return;
    }

    if (!_hasConnectedOnce && _conn != ConnectionStatus.connected) {
      _state = const TrackingConnecting();
      safeNotifyListeners();

      return;
    }

    _state = new TrackingOnline(
      connection: _conn,
      onDuty: _duty.onDuty,
      availability: _shownAvailability,
      permissionBlocked: _permissionBlocked,
      lastPing: _lastPing,
      lastProblem: _problem,
      offlineQueuedCount: _offlineQueuedCount,
      activeOrders: List<Order>.unmodifiable(_activeOrders),
      recentDispatches: List<Order>.unmodifiable(_recentDispatches),
      dispatchStatusFilter: _dispatchStatusFilter,
      nextDispatchCursor: _nextDispatchCursor,
      loadingDispatches: _loadingDispatches,
      loadingMoreDispatches: _loadingMoreDispatches,
      dispatchError: _dispatchError,
      accountUser: _accountUser,
      driverProfile: _driverProfile,
      loadingAccount: _loadingAccount,
      accountError: _accountError,
      driverWallet: _driverWallet,
      loadingWallet: _loadingWallet,
      walletError: _walletError,
      recentlyDeliveredOrder: _recentlyDeliveredOrder,
      notificationPermissionStatus: _notificationPermissionStatus,
      pushRegistrationStatus: _pushRegistrationStatus,
      notificationPromptDismissed: _notificationPromptDismissed,
    );
    safeNotifyListeners();
  }

  @override
  void dispose() {
    unawaited(_connSub?.cancel());
    unawaited(_pingSub?.cancel());
    unawaited(_availabilitySub?.cancel());
    unawaited(_problemSub?.cancel());
    unawaited(_offlineQueueSub?.cancel());
    unawaited(_jobSub?.cancel());
    unawaited(_twoFactorSub?.cancel());
    unawaited(_pushSnapshotSub?.cancel());
    unawaited(_pushTapSub?.cancel());
    unawaited(_endSub?.cancel());
    super.dispose();
  }
}
