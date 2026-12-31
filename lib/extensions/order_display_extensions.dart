import 'package:kinetix_courier/models/common/lat_lng.dart';
import 'package:kinetix_courier/models/order/order.dart';

String? formatMoneyMinor(int? minor, {String? currency}) {
  if (minor == null || minor <= 0) {
    return null;
  }

  return formatMoneyMinorOrZero(minor, currency: currency);
}

String formatMoneyMinorOrZero(int minor, {String? currency}) {
  final String normalized = (currency ?? 'IDR').trim().toUpperCase();
  final bool negative = minor < 0;
  final int absMinor = minor.abs();
  final int major = absMinor ~/ 100;
  final int fraction = absMinor % 100;
  final String grouped = _groupThousands(major);
  final String sign = negative ? '-' : '';

  if (normalized == 'IDR') {
    return fraction == 0
        ? '${sign}Rp $grouped'
        : '${sign}Rp $grouped.${fraction.toString().padLeft(2, '0')}';
  }

  return '$sign$normalized $grouped.${fraction.toString().padLeft(2, '0')}';
}

String _groupThousands(int value) {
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

  String? get formattedShippingFee =>
      formatMoneyMinor(shippingFeeMinor, currency: shippingFeeCurrency);

  static String _formatPoint(LatLng point) {
    return '${point.latitude.toStringAsFixed(5)}, '
        '${point.longitude.toStringAsFixed(5)}';
  }
}
