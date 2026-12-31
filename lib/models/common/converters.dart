import 'package:json_annotation/json_annotation.dart';
import 'package:kinetix_courier/models/common/ids.dart';

class CourierPrincipalIdConverter
    implements JsonConverter<CourierPrincipalId, String> {
  const CourierPrincipalIdConverter();

  @override
  CourierPrincipalId fromJson(String json) => new CourierPrincipalId(json);

  @override
  String toJson(CourierPrincipalId object) => object.value;
}

class OrderIdConverter implements JsonConverter<OrderId, int> {
  const OrderIdConverter();

  @override
  OrderId fromJson(int json) => new OrderId(json);

  @override
  int toJson(OrderId object) => object.value;
}

class LedgerMinorConverter implements JsonConverter<int, Object?> {
  const LedgerMinorConverter();

  @override
  int fromJson(Object? json) {
    if (json is int) {
      return json * 100;
    }

    if (json is double) {
      if (!json.isFinite) {
        throw const FormatException('non-finite ledger amount');
      }

      return _parseDecimalString(json.toStringAsFixed(2));
    }

    if (json is String) {
      return _parseDecimalString(json.trim());
    }

    throw const FormatException('unsupported ledger amount type');
  }

  @override
  double toJson(int minor) => minor / 100.0;

  static int _parseDecimalString(String raw) {
    if (raw.isEmpty) {
      throw const FormatException('empty ledger amount');
    }

    final bool negative = raw.startsWith('-');
    final String unsigned = negative || raw.startsWith('+')
        ? raw.substring(1)
        : raw;
    final List<String> parts = unsigned.split('.');
    if (parts.length > 2) {
      throw new FormatException('invalid ledger amount: $raw');
    }

    final String majorPart = parts[0].isEmpty ? '0' : parts[0];
    final String rawFraction = parts.length == 2 ? parts[1] : '';
    final int? major = int.tryParse(majorPart);
    if (major == null || major < 0) {
      throw new FormatException('invalid ledger major amount: $raw');
    }

    if (rawFraction.isNotEmpty && int.tryParse(rawFraction) == null) {
      throw new FormatException('invalid ledger fraction: $raw');
    }

    final String paddedFraction = rawFraction.padRight(2, '0');
    final int minorPart = int.parse(paddedFraction.substring(0, 2));
    final int total = (major * 100) + minorPart;

    return negative ? -total : total;
  }
}
