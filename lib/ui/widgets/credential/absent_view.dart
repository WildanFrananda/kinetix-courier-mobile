part of '../../screens/credential_screen.dart';

class _Absent extends StatelessWidget {
  const _Absent({
    required this.requesting,
    required this.error,
    required this.onRequest,
  });

  final bool requesting;
  final Failure? error;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    return AdaptivePageBody(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'A credential lets you show a lender or an employer how much you '
            'have delivered and how you are rated, without sharing your '
            'account.',
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: 16),
            StatusBanner(message: error!.message, liveRegion: true),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: requesting ? null : onRequest,
            child: Text(requesting ? 'Asking…' : 'Get my credential'),
          ),
        ],
      ),
    );
  }
}
