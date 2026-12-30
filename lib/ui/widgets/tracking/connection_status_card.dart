part of '../../screens/tracking_screen.dart';

class _ConnectionStatusCard extends StatelessWidget {
  const _ConnectionStatusCard();

  @override
  Widget build(BuildContext context) {
    final (ConnectionStatus connection, DriverAvailability availability) =
        context
            .select<TrackingViewModel, (ConnectionStatus, DriverAvailability)>(
              (TrackingViewModel vm) => switch (vm.state) {
                TrackingOnline(
                  :final ConnectionStatus connection,
                  :final DriverAvailability availability,
                ) =>
                  (connection, availability),
                _ => (
                  ConnectionStatus.disconnected,
                  DriverAvailability.offline,
                ),
              },
            );

    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final (IconData icon, Color tint) = switch (connection) {
      ConnectionStatus.connected => (
        Icons.cloud_done_outlined,
        semantic.success,
      ),
      ConnectionStatus.connecting || ConnectionStatus.reconnecting => (
        Icons.sync,
        semantic.warning,
      ),
      ConnectionStatus.disconnected => (
        Icons.cloud_off_outlined,
        scheme.error,
      ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ExcludeSemantics(child: Icon(icon, size: 18, color: tint)),
                const SizedBox(width: 8),
                Text(
                  connection.displayLabel,
                  style: context.textTheme.titleMedium?.copyWith(color: tint),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Availability: ${availability.displayLabel}',
              style: context.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
