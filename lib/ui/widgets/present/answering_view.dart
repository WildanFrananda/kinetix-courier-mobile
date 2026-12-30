part of '../../screens/present_screen.dart';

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
    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Let the verifier scan this, or send them the link. It is valid '
            'for an hour.',
          ),
          const SizedBox(height: 16),
          _QrFramePresenter(frames: answer.frames),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onShare,
            child: const Text('Send the link instead'),
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onDone, child: const Text('Done')),
        ],
      ),
    );
  }
}
