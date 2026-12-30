part of '../../screens/tracking_screen.dart';

class _RecentDispatchesSection extends StatelessWidget {
  const _RecentDispatchesSection();

  @override
  Widget build(BuildContext context) {
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final (List<Order> dispatches, bool loading, String? error) = context
        .select<TrackingViewModel, (List<Order>, bool, String?)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final List<Order> recentDispatches,
              :final bool loadingDispatches,
              :final String? dispatchError,
            ) =>
              (recentDispatches, loadingDispatches, dispatchError),
            _ => (const <Order>[], false, null),
          },
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Recent deliveries',
                  style: context.textTheme.titleMedium,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Refresh deliveries',
              onPressed: loading
                  ? null
                  : () => unawaited(vm.refreshDispatches()),
              icon: loading
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: 'Loading deliveries',
                      ),
                    )
                  : const Icon(Icons.refresh),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StatusBanner(message: error, liveRegion: true),
          ),
        if (dispatches.isEmpty && !loading && error == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'No deliveries recorded yet.',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final Order order in dispatches)
            Card(
              child: ListTile(
                title: Text(order.displayTitle),
                subtitle: Text(
                  <String>[
                    order.status.displayLabel,
                    if (order.recipientName != null &&
                        order.recipientName!.trim().isNotEmpty)
                      order.recipientName!.trim(),
                    order.dropoffSummary,
                    if (order.formattedShippingFee != null)
                      order.formattedShippingFee!,
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap:
                    order.status == OrderStatus.assigned ||
                        order.status == OrderStatus.pickedUp
                    ? () => vm.openOrder(order)
                    : null,
              ),
            ),
      ],
    );
  }
}
