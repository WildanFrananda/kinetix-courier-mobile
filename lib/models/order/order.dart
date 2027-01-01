import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/models/common/lat_lng.dart';
import 'package:kinetix_courier/models/common/order_id_converter.dart';

part '../../generated/models/order/order.freezed.dart';
part '../../generated/models/order/order.g.dart';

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
    String? merchantPrincipalId,
    String? customerPrincipalId,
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
