part of '../../screens/tracking/tracking_screen.dart';

class _HistoryTab extends StatelessWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final (
      List<Order> dispatches,
      String? activeFilter,
      bool loading,
      bool loadingMore,
      bool hasMore,
      Failure? error,
    ) = context
        .select<
          TrackingViewModel,
          (List<Order>, String?, bool, bool, bool, Failure?)
        >(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final List<Order> recentDispatches,
              :final String? dispatchStatusFilter,
              :final bool loadingDispatches,
              :final bool loadingMoreDispatches,
              :final bool hasMoreDispatches,
              :final Failure? dispatchError,
            ) =>
              (
                recentDispatches,
                dispatchStatusFilter,
                loadingDispatches,
                loadingMoreDispatches,
                hasMoreDispatches,
                dispatchError,
              ),
            _ => (const <Order>[], null, false, false, false, null),
          },
        );
    final ColorScheme scheme = context.colorScheme;

    return KinetixPullToRefresh(
      onRefresh: vm.refreshDispatches,
      pullLabel: l10n.commonPullToRefresh,
      releaseLabel: l10n.commonReleaseToRefresh,
      refreshingLabel: l10n.commonRefreshing,
      child: AdaptivePageBody(
        scrollKey: const PageStorageKey<String>('tracking-history-scroll'),
        maxWidth: LayoutBreakpoints.contentMaxWidth,
        fillViewport: true,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      ChoiceChip(
                        label: Text(l10n.historyFilterAll),
                        selected: activeFilter == null,
                        onSelected: (_) =>
                            unawaited(vm.setDispatchFilter(null)),
                      ),
                      ChoiceChip(
                        label: Text(l10n.historyFilterDelivered),
                        selected: activeFilter == 'delivered',
                        onSelected: (_) =>
                            unawaited(vm.setDispatchFilter('delivered')),
                      ),
                      ChoiceChip(
                        label: Text(l10n.historyFilterCancelled),
                        selected: activeFilter == 'cancelled',
                        onSelected: (_) =>
                            unawaited(vm.setDispatchFilter('cancelled')),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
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
            const SizedBox(height: 14),
            if (error != null) ...<Widget>[
              StatusBanner(
                message: FailureMessageMapper.resolve(l10n, error),
                liveRegion: true,
              ),
              const SizedBox(height: 12),
            ],
            if (loading && dispatches.isEmpty) ...<Widget>[
              const KinetixCardSkeleton(lines: 2),
              const SizedBox(height: 10),
              const KinetixCardSkeleton(lines: 2),
            ] else if (dispatches.isEmpty && !loading && error == null)
              Semantics(
                container: true,
                liveRegion: true,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 24,
                    ),
                    child: Column(
                      children: <Widget>[
                        ExcludeSemantics(
                          child: Icon(
                            Icons.receipt_long_outlined,
                            size: 28,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          activeFilter == null
                              ? l10n.trackingNoDeliveries
                              : l10n.historyEmptyFiltered,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (dispatches.isNotEmpty) ...<Widget>[
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (int i = 0; i < dispatches.length; i++) ...<Widget>[
                      _DispatchHistoryRow(
                        order: dispatches[i],
                        onTap: () => vm.openOrder(dispatches[i]),
                      ),
                      if (i < dispatches.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
              if (hasMore) ...<Widget>[
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: loadingMore
                      ? null
                      : () => unawaited(vm.loadMoreDispatches()),
                  child: loadingMore
                      ? KinetixDotsLoader(
                          color: scheme.primary,
                          semanticsLabel:
                              l10n.trackingLoadingDeliveriesSemantics,
                        )
                      : Text(l10n.historyLoadMore),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
