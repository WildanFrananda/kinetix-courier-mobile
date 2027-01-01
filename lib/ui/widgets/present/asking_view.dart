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
    final ColorScheme scheme = context.colorScheme;
    final String rating = (offer.ratingHundredths / 100).toStringAsFixed(2);

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            alignment: Alignment.centerLeft,
            child: KinetixStatusPill(
              label: l10n.presentStepPrivacyBadge,
              icon: Icons.verified_user_outlined,
              tone: KinetixTone.accent,
              compact: true,
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            header: true,
            child: Text(offer.label, style: context.textTheme.headlineSmall),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.presentAskingIntro,
            style: context.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: <Widget>[
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldDeliveries,
                    value: l10n.presentAskingAtLeast('${offer.deliveries}'),
                    tabularValue: true,
                    emphasizeValue: true,
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldRating,
                    value: l10n.presentAskingAtLeast(rating),
                    tabularValue: true,
                    emphasizeValue: true,
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.credentialFieldDaysActive,
                    value: l10n.presentAskingAtLeast('${offer.daysActive}'),
                    tabularValue: true,
                    emphasizeValue: true,
                  ),
                  const Divider(height: 1),
                  ResponsiveKeyValueRow(
                    label: l10n.presentAskingNumbersAsOfLabel,
                    value: l10n.presentAskingOrLater(offer.issuedSince),
                    tabularValue: true,
                    emphasizeValue: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: KinetixShapes.mediumRadius,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  ExcludeSemantics(
                    child: Icon(
                      Icons.lock_outline,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.presentAskingPrivacyNote,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (error != null) ...<Widget>[
            const SizedBox(height: 14),
            StatusBanner(
              message: FailureMessageMapper.resolve(l10n, error!),
              liveRegion: true,
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: onConfirm,
            child: Text(l10n.presentAskingConfirmButton),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: onDecline,
            child: Text(l10n.presentAskingDeclineButton),
          ),
        ],
      ),
    );
  }
}
