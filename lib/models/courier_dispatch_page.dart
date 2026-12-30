import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/order.dart';

part '../generated/models/courier_dispatch_page.freezed.dart';

@freezed
abstract class CourierDispatchPage with _$CourierDispatchPage {
  const factory CourierDispatchPage({
    required List<Order> orders,
    int? nextCursor,
  }) = _CourierDispatchPage;
}
