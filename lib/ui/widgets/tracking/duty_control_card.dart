part of '../../screens/tracking_screen.dart';

class _DutyControlCard extends StatelessWidget {
  const _DutyControlCard();

  @override
  Widget build(BuildContext context) {
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final bool onDuty = context.select<TrackingViewModel, bool>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final bool onDuty) => onDuty,
        _ => false,
      },
    );

    return Card(
      child: SwitchListTile(
        title: const Text('On duty'),
        subtitle: Text(
          onDuty
              ? 'Sharing live location for nearby dispatches'
              : 'Turn on to receive delivery jobs',
        ),
        value: onDuty,
        onChanged: (_) => unawaited(vm.toggleDuty()),
      ),
    );
  }
}
