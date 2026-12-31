part of '../../screens/tracking/tracking_screen.dart';

class _OnlineView extends StatelessWidget {
  const _OnlineView({required this.onViewAllHistory});

  final VoidCallback onViewAllHistory;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final Order? deliveredOrder = context.select<TrackingViewModel, Order?>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final Order? recentlyDeliveredOrder) =>
          recentlyDeliveredOrder,
        _ => null,
      },
    );

    return KinetixPullToRefresh(
      onRefresh: vm.refreshDutyWorkspace,
      pullLabel: l10n.commonPullToRefresh,
      releaseLabel: l10n.commonReleaseToRefresh,
      refreshingLabel: l10n.commonRefreshing,
      child: AdaptivePageBody(
        scrollKey: const PageStorageKey<String>('tracking-duty-scroll'),
        maxWidth: LayoutBreakpoints.contentMaxWidth,
        fillViewport: true,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (deliveredOrder != null) ...<Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: StatusBanner(
                      message: l10n.trackingDeliveredToast(
                        deliveredOrder.localizedTitle(l10n),
                      ),
                      tone: StatusBannerTone.success,
                      liveRegion: true,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.commonDone,
                    onPressed: vm.dismissDeliveredBanner,
                    icon: const Icon(Icons.close, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            const Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _ConnectionStatusCard(),
                  _DutyControlCard(),
                  Divider(height: 1),
                  _LastPingTile(),
                  _PermissionBlockedAction(),
                ],
              ),
            ),
            const _TrackingMessageBanner(),
            const SizedBox(height: 14),
            const _NotificationPromptSection(),
            const _WalletBalanceSection(),
            const _ShiftSummaryStrip(),
            const _ActiveOrdersSection(),
            _RecentDispatchesSection(
              maxPreviewItems: 5,
              onViewAll: onViewAllHistory,
            ),
          ],
        ),
      ),
    );
  }
}
