part of 'chat_inbox_body.dart';

class _ChatInboxLoadingView extends StatelessWidget {
  const _ChatInboxLoadingView({required this.connectionStatus});

  final ChatConnectionStatus connectionStatus;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (largeText) ...<Widget>[
            KinetixSectionHeader(title: l10n.chatInboxConversationsHeading),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: _ChatConnectionPill(status: connectionStatus),
            ),
          ] else
            Row(
              children: <Widget>[
                Expanded(
                  child: KinetixSectionHeader(
                    title: l10n.chatInboxConversationsHeading,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  flex: 0,
                  child: _ChatConnectionPill(status: connectionStatus),
                ),
              ],
            ),
          const SizedBox(height: 10),
          Semantics(
            liveRegion: true,
            child: KinetixLinearLoader(
              height: 3,
              semanticsLabel: l10n.chatInboxLoadingSemantics,
            ),
          ),
          const SizedBox(height: 14),
          const KinetixCardSkeleton(lines: 2),
          const SizedBox(height: 12),
          const KinetixCardSkeleton(lines: 2),
          const SizedBox(height: 12),
          const KinetixCardSkeleton(lines: 2),
        ],
      ),
    );
  }
}
