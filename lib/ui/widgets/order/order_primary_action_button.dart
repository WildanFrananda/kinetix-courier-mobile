part of '../../screens/order/order_screen.dart';

class _OrderPrimaryActionButton extends StatelessWidget {
  const _OrderPrimaryActionButton({required this.vm, required this.showing});

  final OrderViewModel vm;
  final OrderShowing showing;

  Future<void> _confirmAction(
    BuildContext context, {
    required String title,
    required String body,
    required String confirmLabel,
    required IconData icon,
    required Future<void> Function() action,
  }) async {
    final bool ok = await KinetixConfirmDialog.show(
      context,
      title: title,
      body: body,
      confirmLabel: confirmLabel,
      cancelLabel: context.l10n.commonCancel,
      icon: icon,
      tone: KinetixTone.accent,
    );
    if (ok) {
      await action();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final OrderStatus status = showing.order.status;

    if (status == OrderStatus.assigned) {
      return KinetixSlideToConfirm(
        key: const ValueKey<String>('order-pickup-slider'),
        label: l10n.orderMarkPickedUpButton,
        hint: l10n.orderSlideToPickup,
        enabled: !showing.submitting,
        busy: showing.submitting,
        busySemanticsLabel: l10n.orderMarkingPickedUpSemantics,
        icon: Icons.inventory_2_outlined,
        onConfirmed: () => unawaited(vm.pickup()),
        onSinglePointerTap: () => unawaited(
          _confirmAction(
            context,
            title: l10n.orderMarkPickedUpButton,
            body: showing.order.localizedTitle(l10n),
            confirmLabel: l10n.commonContinue,
            icon: Icons.inventory_2_outlined,
            action: vm.pickup,
          ),
        ),
      );
    }

    if (status == OrderStatus.pickedUp) {
      return KinetixSlideToConfirm(
        key: const ValueKey<String>('order-deliver-slider'),
        label: l10n.orderMarkDeliveredButton,
        hint: showing.canDeliver
            ? l10n.orderSlideToDeliver
            : l10n.orderPodRequirementHint,
        enabled: showing.canDeliver,
        busy: showing.submitting,
        busySemanticsLabel: l10n.orderSubmittingDeliverySemantics,
        icon: Icons.check_circle_outline,
        onConfirmed: () => unawaited(vm.delivered()),
        onSinglePointerTap: () => unawaited(
          _confirmAction(
            context,
            title: l10n.orderMarkDeliveredButton,
            body: showing.order.localizedTitle(l10n),
            confirmLabel: l10n.commonContinue,
            icon: Icons.check_circle_outline,
            action: vm.delivered,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
