part of '../../screens/credential/present_screen.dart';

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
    final AppLocalizations l10n = context.l10n;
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
          Text(l10n.presentAskingIntro),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: <Widget>[
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldDeliveries,
                    value: l10n.presentAskingAtLeast('${offer.deliveries}'),
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldRating,
                    value: l10n.presentAskingAtLeast(rating),
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldDaysActive,
                    value: l10n.presentAskingAtLeast('${offer.daysActive}'),
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.presentAskingNumbersAsOfLabel,
                    value: l10n.presentAskingOrLater(offer.issuedSince),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.presentAskingPrivacyNote),
          if (error != null) ...<Widget>[
            const SizedBox(height: 12),
            StatusBanner(
              message: FailureMessageMapper.resolve(l10n, error!),
              liveRegion: true,
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onConfirm,
            child: Text(l10n.presentAskingConfirmButton),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: onDecline,
            child: Text(l10n.presentAskingDeclineButton),
          ),
        ],
      ),
    );
  }
}
