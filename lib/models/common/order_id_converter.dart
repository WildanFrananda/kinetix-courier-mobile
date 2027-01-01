import 'package:json_annotation/json_annotation.dart';
import 'package:kinetix_courier/models/common/ids.dart';

class OrderIdConverter implements JsonConverter<OrderId, int> {
  const OrderIdConverter();

  @override
  OrderId fromJson(int json) => new OrderId(json);

  @override
  int toJson(OrderId object) => object.value;
}
