part of '../../screens/chat/chat_thread_screen.dart';

class _ChatThreadErrorView extends StatelessWidget {
  const _ChatThreadErrorView({required this.failure, required this.onRetry});

  final Failure failure;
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
