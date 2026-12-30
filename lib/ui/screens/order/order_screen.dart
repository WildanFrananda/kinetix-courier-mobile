import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/extensions/order_display_extensions.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/order/order_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/order/signature_pad_dialog.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/order/cancelled_view.dart';
part '../../widgets/order/order_view.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({required this.order, super.key});

  final Order order;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  @override
  void initState() {
    super.initState();
    context.read<OrderViewModel>().bind(widget.order);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final OrderViewModel vm = context.read<OrderViewModel>();
    final OrderUiState state = context.select<OrderViewModel, OrderUiState>(
      (OrderViewModel model) => model.state,
    );
    final String title = switch (state) {
      OrderShowing(:final Order order) => order.localizedTitle(l10n),
      _ => widget.order.localizedTitle(l10n),
    };

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: switch (state) {
        OrderCancelled() => _CancelledView(
          title: l10n.orderCancelledTitle,
          onBack: vm.back,
        ),
        OrderUnassigned() => _CancelledView(
          title: l10n.orderUnassignedTitle,
          onBack: vm.back,
        ),
        OrderNoLongerActive() => _CancelledView(
          title: l10n.orderNoLongerActiveTitle,
          onBack: vm.back,
        ),
        final OrderShowing showing => _OrderView(vm: vm, showing: showing),
      },
    );
  }
}
