import 'package:kinetix_courier/generated/l10n/app_localizations.dart';
import 'package:kinetix_courier/models/auth/driver_availability.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/order/order.dart';

extension OrderStatusLocalizedX on OrderStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    OrderStatus.pending => l10n.orderStatusPending,
    OrderStatus.assigned => l10n.orderStatusAssigned,
    OrderStatus.pickedUp => l10n.orderStatusPickedUp,
    OrderStatus.delivered => l10n.orderStatusDelivered,
    OrderStatus.cancelled => l10n.orderStatusCancelled,
  };
}

extension ConnectionStatusLocalizedX on ConnectionStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    ConnectionStatus.connected => l10n.connectionStatusConnected,
    ConnectionStatus.connecting => l10n.connectionStatusConnecting,
    ConnectionStatus.reconnecting => l10n.connectionStatusReconnecting,
    ConnectionStatus.disconnected => l10n.connectionStatusDisconnected,
  };
}

extension DriverAvailabilityLocalizedX on DriverAvailability {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    DriverAvailability.online => l10n.availabilityOnline,
    DriverAvailability.busy => l10n.availabilityBusy,
    DriverAvailability.offline => l10n.availabilityOffline,
  };
}

extension OrderLocalizedDisplayX on Order {
  String localizedTitle(AppLocalizations l10n) {
    final String? orderNo = orderNumber?.trim();
    if (orderNo != null && orderNo.isNotEmpty) {
      return orderNo;
    }

    final String? awb = awbNumber?.trim();
    if (awb != null && awb.isNotEmpty) {
      return awb;
    }

    return l10n.orderJobTitleFallback(id.value);
  }

  String? localizedServiceTier(AppLocalizations l10n) {
    final String? raw = shippingServiceTier?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return switch (raw.toLowerCase()) {
      'instant' => l10n.serviceTierInstant,
      'same_day' => l10n.serviceTierSameDay,
      'regular' => l10n.serviceTierRegular,
      'cargo' => l10n.serviceTierCargo,
      _ => raw,
    };
  }
}
