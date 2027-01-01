// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/order/order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Order _$OrderFromJson(Map<String, dynamic> json) => _Order(
  id: const OrderIdConverter().fromJson((json['id'] as num).toInt()),
  status: $enumDecode(_$OrderStatusEnumMap, json['status']),
  weightKg: (json['weightKg'] as num).toInt(),
  pickup: LatLng.fromJson(json['pickup'] as Map<String, dynamic>),
  dropoff: LatLng.fromJson(json['dropoff'] as Map<String, dynamic>),
  assignedAt: DateTime.parse(json['assignedAt'] as String),
  orderNumber: json['orderNumber'] as String?,
  awbNumber: json['awbNumber'] as String?,
  pickupAddress: json['pickupAddress'] as String?,
  dropoffAddress: json['dropoffAddress'] as String?,
  merchantStoreName: json['merchantStoreName'] as String?,
  merchantPrincipalId: json['merchantPrincipalId'] as String?,
  customerPrincipalId: json['customerPrincipalId'] as String?,
  recipientName: json['recipientName'] as String?,
  shippingServiceTier: json['shippingServiceTier'] as String?,
  shippingFeeMinor: (json['shippingFeeMinor'] as num?)?.toInt(),
  shippingFeeCurrency: json['shippingFeeCurrency'] as String?,
  deliveredAt: json['deliveredAt'] == null
      ? null
      : DateTime.parse(json['deliveredAt'] as String),
  podPhotoUrl: json['podPhotoUrl'] as String?,
  podSignature: json['podSignature'] as String?,
  eventSequence: (json['eventSequence'] as num?)?.toInt(),
);

Map<String, dynamic> _$OrderToJson(_Order instance) => <String, dynamic>{
  'id': const OrderIdConverter().toJson(instance.id),
  'status': _$OrderStatusEnumMap[instance.status]!,
  'weightKg': instance.weightKg,
  'pickup': instance.pickup,
  'dropoff': instance.dropoff,
  'assignedAt': instance.assignedAt.toIso8601String(),
  'orderNumber': instance.orderNumber,
  'awbNumber': instance.awbNumber,
  'pickupAddress': instance.pickupAddress,
  'dropoffAddress': instance.dropoffAddress,
  'merchantStoreName': instance.merchantStoreName,
  'merchantPrincipalId': instance.merchantPrincipalId,
  'customerPrincipalId': instance.customerPrincipalId,
  'recipientName': instance.recipientName,
  'shippingServiceTier': instance.shippingServiceTier,
  'shippingFeeMinor': instance.shippingFeeMinor,
  'shippingFeeCurrency': instance.shippingFeeCurrency,
  'deliveredAt': instance.deliveredAt?.toIso8601String(),
  'podPhotoUrl': instance.podPhotoUrl,
  'podSignature': instance.podSignature,
  'eventSequence': instance.eventSequence,
};

const _$OrderStatusEnumMap = {
  OrderStatus.pending: 'pending',
  OrderStatus.assigned: 'assigned',
  OrderStatus.pickedUp: 'picked_up',
  OrderStatus.delivered: 'delivered',
  OrderStatus.cancelled: 'cancelled',
};
