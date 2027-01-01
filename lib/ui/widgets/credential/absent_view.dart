part of '../../screens/credential/credential_screen.dart';

class _Absent extends StatelessWidget {
  const _Absent({
    required this.requesting,
    required this.error,
    required this.onRequest,
    required this.onRefresh,
  });

  final bool requesting;
  final Failure? error;
  final VoidCallback onRequest;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return KinetixPullToRefresh(
      onRefresh: onRefresh,
      pullLabel: l10n.commonPullToRefresh,
      releaseLabel: l10n.commonReleaseToRefresh,
      refreshingLabel: l10n.commonRefreshing,
      child: AdaptivePageBody(
        centerVertically: true,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const KinetixIconBadge(
              icon: Icons.verified_user_outlined,
              tone: KinetixTone.accent,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(
                  l10n.credentialAbsentIntro,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodyLarge,
                ),
              ),
            ),
            if (error != null) ...<Widget>[
              const SizedBox(height: 16),
              StatusBanner(
                message: FailureMessageMapper.resolve(l10n, error!),
                liveRegion: true,
              ),
            ],
            const SizedBox(height: 20),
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
      ),
    );
  }
}
