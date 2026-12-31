part of '../../screens/notification/notification_settings_screen.dart';

class _NotificationPermissionCard extends StatelessWidget {
  const _NotificationPermissionCard({
    required this.status,
    required this.requesting,
    required this.onRequestPermission,
    required this.onOpenSystemSettings,
  });

  final NotificationPermissionStatus status;
  final bool requesting;
  final VoidCallback onRequestPermission;
  final VoidCallback onOpenSystemSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool stackHeader =
        MediaQuery.textScalerOf(context).scale(1) >= 1.4 ||
        MediaQuery.sizeOf(context).width < 360;

    final (
      String badgeLabel,
      KinetixTone tone,
      IconData icon,
    ) = switch (status) {
      NotificationPermissionStatus.granted => (
        l10n.notificationPermissionBadgeOn,
        KinetixTone.success,
        Icons.notifications_active_outlined,
      ),
      NotificationPermissionStatus.notRequested ||
      NotificationPermissionStatus.deniedCanAsk => (
        l10n.notificationPermissionBadgeOff,
        KinetixTone.warning,
        Icons.notifications_off_outlined,
      ),
      NotificationPermissionStatus.permanentlyDenied => (
        l10n.notificationPermissionBadgeBlocked,
        KinetixTone.error,
        Icons.notifications_paused_outlined,
      ),
    };

    final String body = switch (status) {
      NotificationPermissionStatus.granted =>
        l10n.notificationPermissionGrantedBody,
      NotificationPermissionStatus.notRequested =>
        l10n.notificationPermissionPromptBody,
      NotificationPermissionStatus.deniedCanAsk =>
        l10n.notificationPermissionDeniedBody,
      NotificationPermissionStatus.permanentlyDenied =>
        l10n.notificationPermissionBlockedBody,
    };

    final Widget pill = KinetixStatusPill(
      label: badgeLabel,
      tone: tone,
      icon: icon,
      compact: true,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            MergeSemantics(
              child: stackHeader
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.notificationPermissionCardTitle,
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        const SizedBox(height: 8),
                        pill,
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Flexible(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.notificationPermissionCardTitle,
                              style: context.textTheme.titleMedium,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(flex: 0, child: pill),
                      ],
                    ),
            ),
            const SizedBox(height: 10),
            Text(
              body,
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (status == NotificationPermissionStatus.notRequested ||
                status ==
                    NotificationPermissionStatus.deniedCanAsk) ...<Widget>[
              const SizedBox(height: 14),
              FilledButton(
                key: const ValueKey<String>(
                  'notification-allow-permission-button',
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onPressed: requesting ? null : onRequestPermission,
                child: requesting
                    ? Semantics(
                        liveRegion: true,
                        label: l10n.notificationRequestingPermissionSemantics,
                        child: KinetixDotsLoader(color: scheme.primary),
                      )
                    : Text(l10n.notificationAllowAction),
              ),
            ] else if (status ==
                NotificationPermissionStatus.permanentlyDenied) ...<Widget>[
              const SizedBox(height: 14),
              OutlinedButton.icon(
                key: const ValueKey<String>(
                  'notification-permission-system-settings-button',
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onPressed: onOpenSystemSettings,
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: Text(l10n.notificationOpenSystemSettingsAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
