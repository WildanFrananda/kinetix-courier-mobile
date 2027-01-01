part of '../../screens/tracking/tracking_screen.dart';

class _NotificationPromptSection extends StatelessWidget {
  const _NotificationPromptSection();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final (NotificationPermissionStatus permission, bool dismissed) = context
        .select<TrackingViewModel, (NotificationPermissionStatus, bool)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final NotificationPermissionStatus notificationPermissionStatus,
              :final bool notificationPromptDismissed,
            ) =>
              (notificationPermissionStatus, notificationPromptDismissed),
            _ => (NotificationPermissionStatus.granted, true),
          },
        );

    if (dismissed || permission == NotificationPermissionStatus.granted) {
      return const SizedBox.shrink();
    }

    final bool blocked =
        permission == NotificationPermissionStatus.permanentlyDenied;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: KinetixNotificationBanner(
        title: l10n.notificationPromptTitle,
        body: l10n.notificationPromptBody,
        actionLabel: blocked
            ? l10n.notificationPromptSettingsAction
            : l10n.notificationPromptEnableAction,
        dismissTooltip: l10n.notificationPromptDismissTooltip,
        onAction: blocked
            ? () => unawaited(vm.openSystemNotificationSettings())
            : () => unawaited(vm.requestNotificationPermission()),
        onDismiss: vm.dismissNotificationPrompt,
      ),
    );
  }
}
