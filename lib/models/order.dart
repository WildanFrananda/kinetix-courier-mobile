import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/converters.dart';
import 'package:kinetix_courier/models/enums.dart';
import 'package:kinetix_courier/models/ids.dart';
import 'package:kinetix_courier/models/lat_lng.dart';

part '../generated/models/order.freezed.dart';
part '../generated/models/order.g.dart';

@freezed
abstract class Order with _$Order {
  const factory Order({
    @OrderIdConverter() required OrderId id,
    required OrderStatus status,
    required int weightKg,
    required LatLng pickup,
    required LatLng dropoff,
    required DateTime assignedAt,
    String? orderNumber,
    String? awbNumber,
    String? pickupAddress,
    String? dropoffAddress,
    String? merchantStoreName,
    String? recipientName,
    String? shippingServiceTier,
    int? shippingFeeMinor,
    String? shippingFeeCurrency,
    DateTime? deliveredAt,
    String? podPhotoUrl,
    String? podSignature,
    int? eventSequence,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}
