part of '../../screens/notification/notification_settings_screen.dart';

class _NotificationDeviceCard extends StatelessWidget {
  const _NotificationDeviceCard({
    required this.platformWireName,
    required this.snapshot,
    required this.syncing,
    required this.syncSucceeded,
    required this.onSync,
    this.syncError,
  });

  final String platformWireName;
  final PushDeviceSnapshot snapshot;
  final bool syncing;
  final bool syncSucceeded;
  final String? syncError;
  final VoidCallback onSync;

  String _formatTokenPreview(String? token, String unavailableLabel) {
    final String trimmed = token?.trim() ?? '';
    if (trimmed.isEmpty) {
      return unavailableLabel;
    }

    if (trimmed.length <= 16) {
      return trimmed;
    }

    return '${trimmed.substring(0, 8)}…${trimmed.substring(trimmed.length - 6)}';
  }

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
    ) = switch (snapshot.status) {
      PushRegistrationStatus.registered => (
        l10n.notificationDeviceBadgeRegistered,
        KinetixTone.success,
        Icons.verified_outlined,
      ),
      PushRegistrationStatus.verificationPending => (
        l10n.notificationDeviceBadgeVerifying,
        KinetixTone.warning,
        Icons.hourglass_top,
      ),
      PushRegistrationStatus.rateLimited => (
        l10n.notificationDeviceBadgeRateLimited,
        KinetixTone.warning,
        Icons.schedule_outlined,
      ),
      PushRegistrationStatus.rejected => (
        l10n.notificationDeviceBadgeRejected,
        KinetixTone.error,
        Icons.error_outline,
      ),
      PushRegistrationStatus.unavailable => (
        l10n.notificationDeviceBadgeUnavailable,
        KinetixTone.error,
        Icons.cloud_off_outlined,
      ),
      PushRegistrationStatus.unregistered => (
        l10n.notificationDeviceBadgeUnregistered,
        KinetixTone.neutral,
        Icons.phonelink_erase_outlined,
      ),
    };

    final String ownershipLabel = switch (snapshot.status) {
      PushRegistrationStatus.registered => l10n.notificationOwnershipVerified,
      PushRegistrationStatus.verificationPending =>
        l10n.notificationOwnershipPending,
      PushRegistrationStatus.rateLimited =>
        l10n.notificationOwnershipRateLimited,
      PushRegistrationStatus.rejected => l10n.notificationOwnershipRejected,
      PushRegistrationStatus.unavailable ||
      PushRegistrationStatus.unregistered =>
        l10n.notificationOwnershipUnregistered,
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
                            l10n.notificationDeviceCardTitle,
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
                              l10n.notificationDeviceCardTitle,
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
            ResponsiveKeyValueRow(
              label: l10n.notificationMetaPlatform,
              value: platformWireName,
              tabularValue: true,
            ),
            const Divider(height: 1),
            ResponsiveKeyValueRow(
              label: l10n.notificationMetaToken,
              value: _formatTokenPreview(
                snapshot.currentToken,
                l10n.notificationTokenUnavailable,
              ),
              tabularValue: true,
            ),
            const Divider(height: 1),
            ResponsiveKeyValueRow(
              label: l10n.notificationMetaOwnership,
              value: ownershipLabel,
            ),
            if (syncError != null) ...<Widget>[
              const SizedBox(height: 12),
              StatusBanner(message: syncError!, liveRegion: true),
            ] else if (syncSucceeded) ...<Widget>[
              const SizedBox(height: 12),
              StatusBanner(
                message: l10n.notificationSyncSucceededNotice,
                tone: StatusBannerTone.success,
                liveRegion: true,
              ),
            ],
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: const ValueKey<String>('notification-sync-device-button'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onPressed: syncing ? null : onSync,
              icon: syncing
                  ? const SizedBox.shrink()
                  : const Icon(Icons.sync, size: 18),
              label: syncing
                  ? Semantics(
                      liveRegion: true,
                      label: l10n.notificationSyncingSemantics,
                      child: KinetixDotsLoader(color: scheme.primary),
                    )
                  : Text(l10n.notificationSyncDeviceAction),
            ),
          ],
        ),
      ),
    );
  }
}
