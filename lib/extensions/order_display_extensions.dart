import 'package:kinetix_courier/core/formatting/money_formatter.dart';
import 'package:kinetix_courier/models/common/lat_lng.dart';
import 'package:kinetix_courier/models/order/order.dart';

extension OrderDisplayX on Order {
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

  String? get formattedShippingFee => MoneyFormatter.formatMinor(
    shippingFeeMinor,
    currency: shippingFeeCurrency,
  );

  static String _formatPoint(LatLng point) {
    return '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';
  }
}
