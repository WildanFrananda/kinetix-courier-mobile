part of '../../screens/tracking/tracking_screen.dart';

class _LastPingTile extends StatelessWidget {
  const _LastPingTile();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TelemetryPing? lastPing = context
        .select<TrackingViewModel, TelemetryPing?>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(:final TelemetryPing? lastPing) => lastPing,
            _ => null,
          },
        );
    final ColorScheme scheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Icon(
              Icons.my_location_outlined,
              size: 16,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              lastPing == null
                  ? l10n.trackingLastPingEmpty
                  : l10n.trackingLastPingValue(
                      lastPing.latitude.toStringAsFixed(5),
                      lastPing.longitude.toStringAsFixed(5),
                    ),
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
