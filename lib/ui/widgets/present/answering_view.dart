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
          Text(l10n.presentAnsweringIntro),
          const SizedBox(height: 16),
          _QrFramePresenter(frames: answer.frames),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onShare,
            child: Text(l10n.presentAnsweringSendLink),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onDone, child: Text(l10n.commonDone)),
        ],
      ),
    );
  }
}
