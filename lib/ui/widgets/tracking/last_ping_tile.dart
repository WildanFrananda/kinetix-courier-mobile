part of '../../screens/tracking/tracking_screen.dart';

class _LastPingTile extends StatelessWidget {
  const _LastPingTile();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final (TelemetryPing? lastPing, int offlineQueuedCount) = context
        .select<TrackingViewModel, (TelemetryPing?, int)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final TelemetryPing? lastPing,
              :final int offlineQueuedCount,
            ) =>
              (lastPing, offlineQueuedCount),
            _ => (null, 0),
          },
        );
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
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
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (offlineQueuedCount > 0) ...<Widget>[
            const SizedBox(height: 8),
            Semantics(
              container: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: semantic.warningContainer,
                  borderRadius: KinetixShapes.smallRadius,
                  border: Border.all(
                    color: semantic.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Row(
                    children: <Widget>[
                      ExcludeSemantics(
                        child: Icon(
                          Icons.cloud_upload_outlined,
                          size: 15,
                          color: semantic.onWarningContainer,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.trackingOfflineQueueBanner(offlineQueuedCount),
                          style: context.textTheme.labelMedium?.copyWith(
                            color: semantic.onWarningContainer,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
