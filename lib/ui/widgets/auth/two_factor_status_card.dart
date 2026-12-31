part of '../../screens/auth/two_factor_settings_screen.dart';

class _TwoFactorStatusCard extends StatelessWidget {
  const _TwoFactorStatusCard({
    required this.email,
    required this.isTwoFactorEnabled,
  });

  final String email;
  final bool isTwoFactorEnabled;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final Widget statusPill = KinetixStatusPill(
      label: isTwoFactorEnabled
          ? l10n.accountTwoFactorEnabled
          : l10n.accountTwoFactorDisabled,
      tone: isTwoFactorEnabled ? KinetixTone.success : KinetixTone.warning,
      icon: isTwoFactorEnabled ? Icons.check : Icons.lock_open_outlined,
      compact: true,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                ExcludeSemantics(
                  child: KinetixIconBadge(
                    icon: isTwoFactorEnabled
                        ? Icons.verified_user_outlined
                        : Icons.shield_outlined,
                    tone: isTwoFactorEnabled
                        ? KinetixTone.success
                        : KinetixTone.warning,
                    size: 38,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.twoFactorStatusHeading,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                ),
                if (scale < 1.4) ...<Widget>[
                  const SizedBox(width: 8),
                  statusPill,
                ],
              ],
            ),
            if (scale >= 1.4) ...<Widget>[
              const SizedBox(height: 10),
              statusPill,
            ],
            if (email.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                email,
                style: context.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              isTwoFactorEnabled
                  ? l10n.twoFactorEnabledSummary
                  : l10n.twoFactorDisabledSummary,
              style: context.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.twoFactorOtherSessionsNotice,
              style: context.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
