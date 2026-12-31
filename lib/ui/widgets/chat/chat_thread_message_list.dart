part of '../../screens/chat/chat_thread_screen.dart';

class _ChatThreadMessageList extends StatelessWidget {
  const _ChatThreadMessageList({
    required this.scrollController,
    required this.counterpartLabel,
    required this.items,
    required this.hasEarlier,
    required this.loadingOlder,
    required this.onLoadOlder,
    required this.onRetryItem,
  });

  final ScrollController scrollController;
  final String counterpartLabel;
  final List<ChatTimelineItem> items;
  final bool hasEarlier;
  final bool loadingOlder;
  final VoidCallback onLoadOlder;
  final void Function(String localKey) onRetryItem;

  String _formatTime(int epochMillis) {
    if (epochMillis <= 0) {
      return '';
    }

    final DateTime local = DateTime.fromMillisecondsSinceEpoch(
      epochMillis,
      isUtc: true,
    ).toLocal();
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');

    return '$hh:$mm';
  }

  String? _statusLabel(AppLocalizations l10n, ChatTimelineItem item) {
    if (!item.isFromCourier) {
      return null;
    }

    return switch (item.outgoingStatus) {
      ChatOutgoingStatus.sending => l10n.chatMessageStatusSending,
      ChatOutgoingStatus.sent =>
        item.isReadByCounterpart
            ? l10n.chatMessageStatusRead
            : l10n.chatMessageStatusSent,
      ChatOutgoingStatus.failed => l10n.chatMessageStatusFailed,
      null => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    if (items.isEmpty) {
      return LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - 32).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 24,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const KinetixIconBadge(
                          icon: Icons.chat_bubble_outline,
                          tone: KinetixTone.accent,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.chatThreadEmptyTitle,
                          textAlign: TextAlign.center,
                          style: context.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.chatThreadEmptyBody,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    final int headerOffset = hasEarlier ? 1 : 0;

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      itemCount: items.length + headerOffset,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        if (hasEarlier && index == 0) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                OutlinedButton.icon(
                  onPressed: loadingOlder ? null : onLoadOlder,
                  icon: const Icon(Icons.history, size: 18),
                  label: Text(l10n.chatLoadEarlierAction),
                ),
                if (loadingOlder)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Semantics(
                      liveRegion: true,
                      child: KinetixDotsLoader(
                        semanticsLabel: l10n.chatLoadingEarlierSemantics,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }

        final ChatTimelineItem item = items[index - headerOffset];
        final bool failed = item.outgoingStatus == ChatOutgoingStatus.failed;

        return KinetixChatBubble(
          key: ValueKey<String>(item.localKey),
          body: item.body,
          timestampLabel: _formatTime(item.sentAtEpochMillis),
          isFromCourier: item.isFromCourier,
          senderLabel: item.isFromCourier
              ? l10n.chatSenderYou
              : counterpartLabel,
          outgoingStatus: item.outgoingStatus,
          statusLabel: _statusLabel(l10n, item),
          isReadByCounterpart: item.isReadByCounterpart,
          retryTapHint: failed ? l10n.chatMessageRetryTapHint : null,
          onRetry: failed ? () => onRetryItem(item.localKey) : null,
        );
      },
    );
  }
}
