part of '../../screens/tracking_screen.dart';

class _LastPingTile extends StatelessWidget {
  const _LastPingTile();

  @override
  Widget build(BuildContext context) {
    final TelemetryPing? lastPing = context
        .select<TrackingViewModel, TelemetryPing?>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(:final TelemetryPing? lastPing) => lastPing,
            _ => null,
          },
        );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        lastPing == null
            ? 'Last ping: —'
            : 'Last ping: ${lastPing.latitude.toStringAsFixed(5)}, '
                  '${lastPing.longitude.toStringAsFixed(5)}',
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
