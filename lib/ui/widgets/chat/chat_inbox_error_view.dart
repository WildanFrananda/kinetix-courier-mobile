part of 'chat_inbox_body.dart';

class _ChatInboxErrorView extends StatelessWidget {
  const _ChatInboxErrorView({
    required this.failure,
    required this.connectionStatus,
    required this.onRetry,
  });

  final Failure failure;
  final ChatConnectionStatus connectionStatus;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(child: _ChatConnectionPill(status: connectionStatus)),
          const SizedBox(height: 16),
          StatusBanner(
            message: FailureMessageMapper.resolve(l10n, failure),
            liveRegion: true,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(l10n.chatInboxRetryAction),
          ),
        ],
      ),
    );
  }
}
