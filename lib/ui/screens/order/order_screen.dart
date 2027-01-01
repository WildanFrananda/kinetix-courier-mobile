import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/extensions/order_display_extensions.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/order/order_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_bottom_action_bar.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_confirm_dialog.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_copyable_detail_row.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_photo_preview_dialog.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_route_stops_card.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_section_header.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_signature_thumbnail.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_slide_to_confirm.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_stage_step.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_stage_stepper.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/responsive_key_value_row.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/ui/widgets/order/signature_pad_dialog.dart';
import 'package:kinetix_courier/viewmodels/order/order_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/order/cancelled_view.dart';
part '../../widgets/order/order_contact_section.dart';
part '../../widgets/order/order_primary_action_button.dart';
part '../../widgets/order/order_view.dart';
part '../../widgets/order/pod_checklist_row.dart';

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
    final bool useStickyBar = MediaQuery.sizeOf(context).height >= 480;
    final OrderShowing? showing = state is OrderShowing ? state : null;
    final bool hasPrimaryAction =
        showing != null &&
        (showing.order.status == OrderStatus.assigned ||
            showing.order.status == OrderStatus.pickedUp);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleLarge?.copyWith(
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        actions: <Widget>[
          if (showing != null)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: KinetixStatusPill(
                  label: showing.order.status.localizedLabel(l10n),
                  tone: switch (showing.order.status) {
                    OrderStatus.assigned => KinetixTone.info,
                    OrderStatus.pickedUp => KinetixTone.accent,
                    OrderStatus.delivered => KinetixTone.success,
                    OrderStatus.cancelled => KinetixTone.error,
                    OrderStatus.pending => KinetixTone.neutral,
                  },
                  compact: true,
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: useStickyBar && hasPrimaryAction
          ? KinetixBottomActionBar(
              child: _OrderPrimaryActionButton(vm: vm, showing: showing),
            )
          : null,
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
        final OrderShowing active => _OrderView(
          vm: vm,
          showing: active,
          inlineAction: !useStickyBar,
        ),
      },
    );
  }
}
