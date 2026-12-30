part of '../../screens/tracking/tracking_screen.dart';

class _PermissionBlockedAction extends StatelessWidget {
  const _PermissionBlockedAction();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final bool permissionBlocked = context.select<TrackingViewModel, bool>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final bool permissionBlocked) => permissionBlocked,
        _ => false,
      },
    );

    if (!permissionBlocked) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: vm.openSettings,
          icon: const Icon(Icons.settings_outlined),
          label: Text(l10n.trackingOpenLocationSettings),
        ),
      ),
    );
  }
}
