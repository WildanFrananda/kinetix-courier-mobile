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
        Semantics(
          header: true,
          child: Text(
            l10n.trackingActiveDeliveriesHeading,
            style: context.textTheme.titleMedium,
          ),
        ),
        const SizedBox(height: 8),
        for (final Order order in activeOrders)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                title: Text(order.localizedTitle(l10n)),
                subtitle: Text(
                  '${order.status.localizedLabel(l10n)} · '
                  '${order.dropoffSummary}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => vm.openOrder(order),
              ),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
