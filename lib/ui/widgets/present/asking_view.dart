part of '../../screens/present_screen.dart';

class _Asking extends StatelessWidget {
  const _Asking({
    required this.offer,
    required this.error,
    required this.onConfirm,
    required this.onDecline,
  });

  final PresentationOffer offer;
  final Failure? error;
  final VoidCallback onConfirm;
  final VoidCallback onDecline;

  @override
  Widget build(BuildContext context) {
    final String rating = (offer.ratingHundredths / 100).toStringAsFixed(2);

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(offer.label, style: context.textTheme.titleLarge),
          ),
          const SizedBox(height: 8),
          const Text(
            'The verifier will learn only that all of this is true of you:',
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: <Widget>[
                  ResponsiveKeyValueRow(
                    label: 'Deliveries',
                    value: 'at least ${offer.deliveries}',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: 'Rating',
                    value: 'at least $rating',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: 'Days active',
                    value: 'at least ${offer.daysActive}',
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: 'Numbers as of',
                    value: '${offer.issuedSince} or later',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'They will not see your name, your exact numbers or your account.',
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: 12),
            StatusBanner(message: error!.message, liveRegion: true),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: onConfirm, child: const Text('Show')),
          const SizedBox(height: 8),
          TextButton(onPressed: onDecline, child: const Text('Not now')),
        ],
      ),
    );
  }
}
