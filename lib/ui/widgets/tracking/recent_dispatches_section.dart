part of '../../screens/tracking/tracking_screen.dart';

class _RecentDispatchesSection extends StatelessWidget {
  const _RecentDispatchesSection({this.maxPreviewItems, this.onViewAll});

  final int? maxPreviewItems;
  final VoidCallback? onViewAll;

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
    final ColorScheme scheme = context.colorScheme;
    final List<Order> visible =
        maxPreviewItems != null && dispatches.length > maxPreviewItems!
        ? dispatches.sublist(0, maxPreviewItems!)
        : dispatches;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KinetixSectionHeader(
          title: l10n.trackingRecentDeliveriesHeading,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (onViewAll != null && dispatches.isNotEmpty)
                TextButton(
                  onPressed: onViewAll,
                  child: Text(l10n.trackingViewAllHistory),
                ),
              IconButton(
                tooltip: loading
                    ? l10n.trackingLoadingDeliveriesSemantics
                    : l10n.trackingRefreshDeliveriesTooltip,
                onPressed: loading
                    ? null
                    : () => unawaited(vm.refreshDispatches()),
                icon: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: KinetixShapes.smallRadius,
                    border: Border.all(color: scheme.outline),
                  ),
                  child: SizedBox.square(
                    dimension: 36,
                    child: Center(
                      child: loading
                          ? KinetixDotsLoader(
                              dotSize: 4,
                              spacing: 3,
                              color: scheme.primary,
                            )
                          : const Icon(Icons.refresh, size: 18),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: StatusBanner(
              message: FailureMessageMapper.resolve(l10n, error),
              liveRegion: true,
            ),
          ),
        if (loading && visible.isEmpty) ...<Widget>[
          const KinetixCardSkeleton(lines: 2),
          const SizedBox(height: 10),
          const KinetixCardSkeleton(lines: 2),
        ] else if (visible.isEmpty && !loading && error == null)
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: <Widget>[
                  ExcludeSemantics(
                    child: Icon(
                      Icons.local_shipping_outlined,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.trackingNoDeliveries,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (visible.isNotEmpty)
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < visible.length; i++) ...<Widget>[
                  _DispatchHistoryRow(
                    order: visible[i],
                    onTap: () => vm.openOrder(visible[i]),
                  ),
                  if (i < visible.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
