part of '../../screens/tracking/tracking_screen.dart';

class _DutyControlCard extends StatelessWidget {
  const _DutyControlCard();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final bool onDuty = context.select<TrackingViewModel, bool>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final bool onDuty) => onDuty,
        _ => false,
      },
    );

    return Card(
      child: SwitchListTile(
        title: Text(l10n.trackingOnDutyTitle),
        subtitle: Text(
          onDuty
              ? l10n.trackingOnDutySubtitleActive
              : l10n.trackingOnDutySubtitleInactive,
        ),
        value: onDuty,
        onChanged: (_) => unawaited(vm.toggleDuty()),
      ),
    );
  }
}
