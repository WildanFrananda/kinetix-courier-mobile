import 'package:kinetix_courier/models/driver_availability.dart';
import 'package:kinetix_courier/models/enums.dart';
import 'package:kinetix_courier/models/lat_lng.dart';
import 'package:kinetix_courier/models/order.dart';

extension OrderStatusDisplayX on OrderStatus {
  String get displayLabel => switch (this) {
    OrderStatus.pending => 'Pending',
    OrderStatus.assigned => 'Assigned',
    OrderStatus.pickedUp => 'Picked up',
    OrderStatus.delivered => 'Delivered',
    OrderStatus.cancelled => 'Cancelled',
  };
}

extension ConnectionStatusDisplayX on ConnectionStatus {
  String get displayLabel => switch (this) {
    ConnectionStatus.connected => 'Connected',
    ConnectionStatus.connecting => 'Connecting…',
    ConnectionStatus.reconnecting => 'Reconnecting…',
    ConnectionStatus.disconnected => 'Disconnected',
  };
}

extension DriverAvailabilityDisplayX on DriverAvailability {
  String get displayLabel => switch (this) {
    DriverAvailability.online => 'Online',
    DriverAvailability.busy => 'Busy',
    DriverAvailability.offline => 'Offline',
  };
}

extension OrderDisplayX on Order {
  String get displayTitle {
    final String? orderNo = orderNumber?.trim();
    if (orderNo != null && orderNo.isNotEmpty) {
      return orderNo;
    }

    final String? awb = awbNumber?.trim();
    if (awb != null && awb.isNotEmpty) {
      return awb;
    }

    return 'Job #${id.value}';
  }

  String get pickupSummary {
    final String? address = pickupAddress?.trim();
    if (address != null && address.isNotEmpty) {
      return address;
    }

    return _formatPoint(pickup);
  }

  String get dropoffSummary {
    final String? address = dropoffAddress?.trim();
    if (address != null && address.isNotEmpty) {
      return address;
    }

    return _formatPoint(dropoff);
  }

  String? get serviceTierLabel {
    final String? raw = shippingServiceTier?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return switch (raw.toLowerCase()) {
      'instant' => 'Instant',
      'same_day' => 'Same Day',
      'regular' => 'Regular',
      'cargo' => 'Cargo',
      _ => raw,
    };
  }

  String? get formattedShippingFee {
    final int? minor = shippingFeeMinor;
    if (minor == null || minor <= 0) {
      return null;
    }

    final String currency = (shippingFeeCurrency ?? 'IDR').trim().toUpperCase();
    final int major = minor ~/ 100;
    final int fraction = minor.abs() % 100;
    final String grouped = _groupThousands(major);

    if (currency == 'IDR') {
      return fraction == 0
          ? 'Rp $grouped'
          : 'Rp $grouped.${fraction.toString().padLeft(2, '0')}';
    }

    return '$currency $grouped.${fraction.toString().padLeft(2, '0')}';
  }

  static String _formatPoint(LatLng point) {
    return '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';
  }

  static String _groupThousands(int value) {
    final bool negative = value < 0;
    final String digits = value.abs().toString();
    final StringBuffer buffer = new StringBuffer();

    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }

    return negative ? '-$buffer' : buffer.toString();
  }
}
