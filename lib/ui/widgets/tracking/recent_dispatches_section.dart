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
    final ColorScheme scheme = context.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KinetixSectionHeader(
          title: l10n.trackingRecentDeliveriesHeading,
          trailing: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: KinetixShapes.mediumRadius,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: IconButton(
              tooltip: loading
                  ? l10n.trackingLoadingDeliveriesSemantics
                  : l10n.trackingRefreshDeliveriesTooltip,
              onPressed: loading
                  ? null
                  : () => unawaited(vm.refreshDispatches()),
              icon: loading
                  ? const ExcludeSemantics(
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : const Icon(Icons.refresh, size: 20),
            ),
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
        if (loading && dispatches.isEmpty) ...<Widget>[
          const KinetixCardSkeleton(lines: 2),
          const SizedBox(height: 10),
          const KinetixCardSkeleton(lines: 2),
        ] else if (dispatches.isEmpty && !loading && error == null)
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
        else if (dispatches.isNotEmpty)
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < dispatches.length; i++) ...<Widget>[
                  _DispatchHistoryRow(
                    order: dispatches[i],
                    onTap:
                        dispatches[i].status == OrderStatus.assigned ||
                            dispatches[i].status == OrderStatus.pickedUp
                        ? () => vm.openOrder(dispatches[i])
                        : null,
                  ),
                  if (i < dispatches.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _DispatchHistoryRow extends StatelessWidget {
  const _DispatchHistoryRow({required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final String? fee = order.formattedShippingFee;
    final String? recipient = order.recipientName?.trim();
    final KinetixTone statusTone = switch (order.status) {
      OrderStatus.delivered => KinetixTone.success,
      OrderStatus.assigned => KinetixTone.info,
      OrderStatus.pickedUp => KinetixTone.accent,
      OrderStatus.cancelled => KinetixTone.error,
      OrderStatus.pending => KinetixTone.neutral,
    };

    final String subtitle = <String>[
      if (recipient != null && recipient.isNotEmpty) recipient,
      order.dropoffSummary,
    ].join(' · ');

    final Widget feeText = fee != null
        ? Text(
            fee,
            style: context.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          )
        : const SizedBox.shrink();

    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      order.localizedTitle(l10n),
                      style: context.textTheme.titleMedium?.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    KinetixStatusPill(
                      label: order.status.localizedLabel(l10n),
                      tone: statusTone,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (scale >= 1.4 && fee != null) ...<Widget>[
                  const SizedBox(height: 6),
                  feeText,
                ],
              ],
            ),
          ),
          if (scale < 1.4 && fee != null) ...<Widget>[
            const SizedBox(width: 12),
            feeText,
          ],
          if (onTap != null) ...<Widget>[
            const SizedBox(width: 4),
            ExcludeSemantics(
              child: Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return MergeSemantics(child: content);
    }

    return Semantics(
      container: true,
      button: true,
      enabled: true,
      child: MergeSemantics(
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
