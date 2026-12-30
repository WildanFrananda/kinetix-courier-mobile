import 'package:flutter/foundation.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/models/auth/driver_availability.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/order/order.dart';
import 'package:kinetix_courier/models/tracking/telemetry_ping.dart';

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
    this.activeOrders = const <Order>[],
    this.recentDispatches = const <Order>[],
    this.loadingDispatches = false,
    this.dispatchError,
  });

  final ConnectionStatus connection;
  final bool onDuty;
  final DriverAvailability availability;
  final bool permissionBlocked;
  final TelemetryPing? lastPing;
  final Failure? lastProblem;
  final List<Order> activeOrders;
  final List<Order> recentDispatches;
  final bool loadingDispatches;
  final Failure? dispatchError;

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
            listEquals(other.activeOrders, activeOrders) &&
            listEquals(other.recentDispatches, recentDispatches) &&
            other.loadingDispatches == loadingDispatches &&
            other.dispatchError == dispatchError);
  }

  @override
  int get hashCode => Object.hash(
    connection,
    onDuty,
    availability,
    permissionBlocked,
    lastPing,
    lastProblem,
    Object.hashAll(activeOrders),
    Object.hashAll(recentDispatches),
    loadingDispatches,
    dispatchError,
  );
}
