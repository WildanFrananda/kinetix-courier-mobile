part of '../../screens/chat/chat_thread_screen.dart';

class _ChatThreadStatusPill extends StatelessWidget {
  const _ChatThreadStatusPill({required this.status});

  final ChatConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final (String label, KinetixTone tone, IconData icon) = switch (status) {
      ChatConnectionStatus.live => (
        l10n.chatStatusLive,
        KinetixTone.success,
        Icons.bolt,
      ),
      ChatConnectionStatus.connecting => (
        l10n.chatStatusConnecting,
        KinetixTone.info,
        Icons.sync,
      ),
      ChatConnectionStatus.reconnecting => (
        l10n.chatStatusReconnecting,
        KinetixTone.warning,
        Icons.sync_problem_outlined,
      ),
      ChatConnectionStatus.disconnected => (
        l10n.chatStatusOffline,
        KinetixTone.neutral,
        Icons.cloud_off_outlined,
      ),
    };

    final bool degraded =
        status == ChatConnectionStatus.reconnecting ||
        status == ChatConnectionStatus.disconnected;

    return Semantics(
      container: true,
      liveRegion: degraded,
      label: l10n.chatConnectionStatusSemantics(label),
      excludeSemantics: true,
      child: KinetixStatusPill(
        label: label,
        tone: tone,
        icon: icon,
        compact: true,
      ),
    );
  }
}
