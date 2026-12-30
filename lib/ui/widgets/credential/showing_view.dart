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
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final bool ready = credential.standing == CredentialStanding.issued;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final String rating = (credential.ratingHundredths / 100).toStringAsFixed(
      2,
    );
    final String issued = DateTime.fromMillisecondsSinceEpoch(
      credential.issueDay * Duration.millisecondsPerDay,
      isUtc: true,
    ).toIso8601String().substring(0, 10);

    final (
      String standingLabel,
      KinetixTone standingTone,
      IconData badgeIcon,
    ) = switch (credential.standing) {
      CredentialStanding.issued => (
        l10n.credentialStandingReady,
        KinetixTone.success,
        Icons.check,
      ),
      CredentialStanding.pending => (
        l10n.credentialStandingPending,
        KinetixTone.warning,
        Icons.schedule,
      ),
      CredentialStanding.superseded => (
        l10n.credentialStandingSuperseded,
        KinetixTone.neutral,
        Icons.history,
      ),
    };

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(height: 5, color: scheme.primary),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const KinetixMark(size: 24),
                          const SizedBox(width: 10),
                          Flexible(
                            child: Text(
                              l10n.appTitle,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      KinetixStatusPill(
                        label: standingLabel,
                        tone: standingTone,
                        icon: badgeIcon,
                        compact: true,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (scale >= 1.4)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Column(
                      children: <Widget>[
                        ResponsiveKeyValueRow(
                          label: l10n.credentialFieldDeliveries,
                          value: '${credential.deliveries}',
                          tabularValue: true,
                          emphasizeValue: true,
                        ),
                        const Divider(height: 1),
                        ResponsiveKeyValueRow(
                          label: l10n.credentialFieldRating,
                          value: rating,
                          tabularValue: true,
                          emphasizeValue: true,
                        ),
                        const Divider(height: 1),
                        ResponsiveKeyValueRow(
                          label: l10n.credentialFieldDaysActive,
                          value: '${credential.daysActive}',
                          tabularValue: true,
                          emphasizeValue: true,
                        ),
                      ],
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 20,
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: _CredentialMetricCell(
                              value: '${credential.deliveries}',
                              label: l10n.credentialFieldDeliveries,
                            ),
                          ),
                          VerticalDivider(
                            width: 1,
                            color: scheme.outlineVariant,
                          ),
                          Expanded(
                            child: _CredentialMetricCell(
                              value: rating,
                              label: l10n.credentialFieldRating,
                            ),
                          ),
                          VerticalDivider(
                            width: 1,
                            color: scheme.outlineVariant,
                          ),
                          Expanded(
                            child: _CredentialMetricCell(
                              value: '${credential.daysActive}',
                              label: l10n.credentialFieldDaysActive,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Divider(height: 1),
                ColoredBox(
                  color: isDark
                      ? scheme.surfaceContainer
                      : scheme.surfaceContainerLow,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ResponsiveKeyValueRow(
                      label: l10n.credentialFieldAsOf,
                      value: issued,
                      tabularValue: true,
                      emphasizeValue: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  Icons.verified_user_outlined,
                  size: 16,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  l10n.credentialPrivacyBadge,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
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
            onPressed: ready ? onShow : null,
            child: Text(l10n.credentialShowToVerifierButton),
          ),
          const SizedBox(height: 10),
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

class _CredentialMetricCell extends StatelessWidget {
  const _CredentialMetricCell({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.headlineMedium?.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
