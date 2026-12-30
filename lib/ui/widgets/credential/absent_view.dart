part of '../../screens/credential/credential_screen.dart';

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
    final AppLocalizations l10n = context.l10n;

    return AdaptivePageBody(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(l10n.credentialAbsentIntro),
          if (error != null) ...<Widget>[
            const SizedBox(height: 16),
            StatusBanner(
              message: FailureMessageMapper.resolve(l10n, error!),
              liveRegion: true,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: requesting ? null : onRequest,
            child: Text(
              requesting
                  ? l10n.credentialAskingButton
                  : l10n.credentialGetButton,
            ),
          ),
        ],
      ),
    );
  }
}
