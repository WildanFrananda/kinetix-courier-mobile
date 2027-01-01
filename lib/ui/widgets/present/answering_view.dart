part of '../../screens/credential/present_screen.dart';

class _Answering extends StatelessWidget {
  const _Answering({
    required this.answer,
    required this.onShare,
    required this.onDone,
  });

  final PresentedAnswer answer;
  final VoidCallback onShare;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            l10n.presentAnsweringIntro,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: _QrFramePresenter(frames: answer.frames),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.share_outlined, size: 18),
            label: Text(l10n.presentAnsweringSendLink),
          ),
          const SizedBox(height: 10),
          OutlinedButton(onPressed: onDone, child: Text(l10n.commonDone)),
        ],
      ),
    );
  }
}
