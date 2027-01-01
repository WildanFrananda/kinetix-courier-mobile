part of '../../screens/tracking/tracking_screen.dart';

class _ActiveOrdersSection extends StatelessWidget {
  const _ActiveOrdersSection();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final List<Order> activeOrders = context
        .select<TrackingViewModel, List<Order>>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(:final List<Order> activeOrders) => activeOrders,
            _ => const <Order>[],
          },
        );

    if (activeOrders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KinetixSectionHeader(
          title: l10n.trackingActiveDeliveriesHeading,
          countBadge: '${activeOrders.length}',
        ),
        const SizedBox(height: 10),
        for (final Order order in activeOrders)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ActiveOrderCard(
              order: order,
              onTap: () => vm.openOrder(order),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
