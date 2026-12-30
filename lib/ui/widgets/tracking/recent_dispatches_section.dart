part of '../../screens/tracking/tracking_screen.dart';

class _RecentDispatchesSection extends StatelessWidget {
  const _RecentDispatchesSection();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final (List<Order> dispatches, bool loading, Failure? error) = context
        .select<TrackingViewModel, (List<Order>, bool, Failure?)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final List<Order> recentDispatches,
              :final bool loadingDispatches,
              :final Failure? dispatchError,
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
                  l10n.trackingRecentDeliveriesHeading,
                  style: context.textTheme.titleMedium,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.trackingRefreshDeliveriesTooltip,
              onPressed: loading
                  ? null
                  : () => unawaited(vm.refreshDispatches()),
              icon: loading
                  ? SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        semanticsLabel: l10n.trackingLoadingDeliveriesSemantics,
                      ),
                    )
                  : const Icon(Icons.refresh),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: StatusBanner(
              message: FailureMessageMapper.resolve(l10n, error),
              liveRegion: true,
            ),
          ),
        if (loading && dispatches.isEmpty) ...<Widget>[
          const KinetixCardSkeleton(lines: 2),
          const SizedBox(height: 8),
          const KinetixCardSkeleton(lines: 2),
        ] else if (dispatches.isEmpty && !loading && error == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l10n.trackingNoDeliveries,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final Order order in dispatches)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  title: Text(order.localizedTitle(l10n)),
                  subtitle: Text(
                    <String>[
                      order.status.localizedLabel(l10n),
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
            ),
      ],
    );
  }
}
