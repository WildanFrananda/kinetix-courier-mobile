part of '../../screens/tracking/tracking_screen.dart';

class _ConnectionStatusCard extends StatelessWidget {
  const _ConnectionStatusCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final (
      ConnectionStatus connection,
      DriverAvailability availability,
    ) = context
        .select<TrackingViewModel, (ConnectionStatus, DriverAvailability)>(
          (TrackingViewModel vm) => switch (vm.state) {
            TrackingOnline(
              :final ConnectionStatus connection,
              :final DriverAvailability availability,
            ) =>
              (connection, availability),
            _ => (ConnectionStatus.disconnected, DriverAvailability.offline),
          },
        );

    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final (IconData icon, Color tint) = switch (connection) {
      ConnectionStatus.connected => (
        Icons.cloud_done_outlined,
        semantic.success,
      ),
      ConnectionStatus.connecting ||
      ConnectionStatus.reconnecting => (Icons.sync, semantic.warning),
      ConnectionStatus.disconnected => (Icons.cloud_off_outlined, scheme.error),
    };
    final KinetixTone availabilityTone = switch (availability) {
      DriverAvailability.online => KinetixTone.success,
      DriverAvailability.busy => KinetixTone.warning,
      DriverAvailability.offline => KinetixTone.neutral,
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tint,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 8),
                ),
              ),
              const SizedBox(width: 8),
              ExcludeSemantics(child: Icon(icon, size: 18, color: tint)),
              const SizedBox(width: 6),
              Flexible(
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  child: Text(
                    connection.localizedLabel(l10n),
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium?.copyWith(color: tint),
                  ),
                ),
              ),
            ],
          ),
          KinetixStatusPill(
            label: l10n.trackingAvailabilityLabel(
              availability.localizedLabel(l10n),
            ),
            tone: availabilityTone,
            compact: true,
          ),
        ],
      ),
    );
  }
}
