import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/models/auth/current_user.dart';
import 'package:kinetix_courier/models/auth/driver_availability.dart';
import 'package:kinetix_courier/models/auth/driver_profile.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_registration_status.dart';
import 'package:kinetix_courier/models/order/order.dart';
import 'package:kinetix_courier/models/tracking/telemetry_ping.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';

@immutable
sealed class TrackingState {
  const TrackingState();
}

@immutable
class TrackingOffline extends TrackingState {
  const TrackingOffline();

  @override
  bool operator ==(Object other) => other is TrackingOffline;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class TrackingConnecting extends TrackingState {
  const TrackingConnecting();

  @override
  bool operator ==(Object other) => other is TrackingConnecting;

  @override
  int get hashCode => runtimeType.hashCode;
}

@immutable
class TrackingOnline extends TrackingState {
  const TrackingOnline({
    required this.connection,
    required this.onDuty,
    this.availability = DriverAvailability.offline,
    this.permissionBlocked = false,
    this.lastPing,
    this.lastProblem,
    this.offlineQueuedCount = 0,
    this.activeOrders = const <Order>[],
    this.recentDispatches = const <Order>[],
    this.dispatchStatusFilter,
    this.nextDispatchCursor,
    this.loadingDispatches = false,
    this.loadingMoreDispatches = false,
    this.dispatchError,
    this.accountUser,
    this.driverProfile,
    this.loadingAccount = false,
    this.accountError,
    this.driverWallet,
    this.loadingWallet = false,
    this.walletError,
    this.recentlyDeliveredOrder,
    this.notificationPermissionStatus = NotificationPermissionStatus.granted,
    this.pushRegistrationStatus = PushRegistrationStatus.unregistered,
    this.notificationPromptDismissed = false,
  });

  final ConnectionStatus connection;
  final bool onDuty;
  final DriverAvailability availability;
  final bool permissionBlocked;
  final TelemetryPing? lastPing;
  final Failure? lastProblem;
  final int offlineQueuedCount;
  final List<Order> activeOrders;
  final List<Order> recentDispatches;
  final String? dispatchStatusFilter;
  final int? nextDispatchCursor;
  final bool loadingDispatches;
  final bool loadingMoreDispatches;
  final Failure? dispatchError;
  final CurrentUser? accountUser;
  final DriverProfile? driverProfile;
  final bool loadingAccount;
  final Failure? accountError;
  final DriverWallet? driverWallet;
  final bool loadingWallet;
  final Failure? walletError;
  final Order? recentlyDeliveredOrder;
  final NotificationPermissionStatus notificationPermissionStatus;
  final PushRegistrationStatus pushRegistrationStatus;
  final bool notificationPromptDismissed;

  bool get hasMoreDispatches => nextDispatchCursor != null;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is TrackingOnline &&
            other.connection == connection &&
            other.onDuty == onDuty &&
            other.availability == availability &&
            other.permissionBlocked == permissionBlocked &&
            other.lastPing == lastPing &&
            other.lastProblem == lastProblem &&
            other.offlineQueuedCount == offlineQueuedCount &&
            listEquals(other.activeOrders, activeOrders) &&
            listEquals(other.recentDispatches, recentDispatches) &&
            other.dispatchStatusFilter == dispatchStatusFilter &&
            other.nextDispatchCursor == nextDispatchCursor &&
            other.loadingDispatches == loadingDispatches &&
            other.loadingMoreDispatches == loadingMoreDispatches &&
            other.dispatchError == dispatchError &&
            other.accountUser == accountUser &&
            other.driverProfile == driverProfile &&
            other.loadingAccount == loadingAccount &&
            other.accountError == accountError &&
            other.driverWallet == driverWallet &&
            other.loadingWallet == loadingWallet &&
            other.walletError == walletError &&
            other.recentlyDeliveredOrder == recentlyDeliveredOrder &&
            other.notificationPermissionStatus ==
                notificationPermissionStatus &&
            other.pushRegistrationStatus == pushRegistrationStatus &&
            other.notificationPromptDismissed == notificationPromptDismissed);
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    connection,
    onDuty,
    availability,
    permissionBlocked,
    lastPing,
    lastProblem,
    offlineQueuedCount,
    Object.hashAll(activeOrders),
    Object.hashAll(recentDispatches),
    dispatchStatusFilter,
    nextDispatchCursor,
    loadingDispatches,
    loadingMoreDispatches,
    dispatchError,
    accountUser,
    driverProfile,
    loadingAccount,
    accountError,
    driverWallet,
    loadingWallet,
    walletError,
    recentlyDeliveredOrder,
    notificationPermissionStatus,
    pushRegistrationStatus,
    notificationPromptDismissed,
  ]);
}
