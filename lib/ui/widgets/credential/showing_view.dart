part of '../../screens/credential/credential_screen.dart';

class _Showing extends StatelessWidget {
  const _Showing({
    required this.credential,
    required this.requesting,
    required this.error,
    required this.onRequest,
    required this.onShow,
  });

  final CourierCredential credential;
  final bool requesting;
  final Failure? error;
  final VoidCallback onRequest;
  final VoidCallback onShow;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final bool ready = credential.standing == CredentialStanding.issued;
    final String rating = (credential.ratingHundredths / 100).toStringAsFixed(
      2,
    );
    final String issued = DateTime.fromMillisecondsSinceEpoch(
      credential.issueDay * Duration.millisecondsPerDay,
      isUtc: true,
    ).toIso8601String().substring(0, 10);

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: <Widget>[
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldDeliveries,
                    value: '${credential.deliveries}',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldRating,
                    value: rating,
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldDaysActive,
                    value: '${credential.daysActive}',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldAsOf,
                    value: issued,
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldStatus,
                    value: switch (credential.standing) {
                      CredentialStanding.issued => l10n.credentialStandingReady,
                      CredentialStanding.pending =>
                        l10n.credentialStandingPending,
                      CredentialStanding.superseded =>
                        l10n.credentialStandingSuperseded,
                    },
                  ),
                ],
              ),
            ),
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: 12),
            StatusBanner(
              message: FailureMessageMapper.resolve(l10n, error!),
              liveRegion: true,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: ready ? onShow : null,
            child: Text(l10n.credentialShowToVerifierButton),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: requesting ? null : onRequest,
            child: Text(
              requesting
                  ? l10n.credentialAskingButton
                  : l10n.credentialUpdateTodayButton,
            ),
          ),
        ],
      ),
    );
  }
}
