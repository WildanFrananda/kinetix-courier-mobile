part of '../../screens/credential_screen.dart';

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
                    label: 'Deliveries',
                    value: '${credential.deliveries}',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(label: 'Rating', value: rating),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: 'Days active',
                    value: '${credential.daysActive}',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(label: 'As of', value: issued),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: 'Status',
                    value: switch (credential.standing) {
                      CredentialStanding.issued => 'Ready',
                      CredentialStanding.pending => 'Being issued',
                      CredentialStanding.superseded =>
                        'Replaced by a newer one',
                    },
                  ),
                ],
              ),
            ),
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: 12),
            StatusBanner(message: error!.message, liveRegion: true),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: ready ? onShow : null,
            child: const Text('Show to a verifier'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: requesting ? null : onRequest,
            child: Text(requesting ? 'Asking…' : 'Update with today’s numbers'),
          ),
        ],
      ),
    );
  }
}
