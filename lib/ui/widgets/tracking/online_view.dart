part of '../../screens/tracking/tracking_screen.dart';

class _OnlineView extends StatelessWidget {
  const _OnlineView();

  @override
  Widget build(BuildContext context) {
    return const AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _ConnectionStatusCard(),
          SizedBox(height: 16),
          _DutyControlCard(),
          SizedBox(height: 12),
          _LastPingTile(),
          _PermissionBlockedAction(),
          _TrackingMessageBanner(),
          SizedBox(height: 16),
          _ActiveOrdersSection(),
          _RecentDispatchesSection(),
        ],
      ),
    );
  }
}
