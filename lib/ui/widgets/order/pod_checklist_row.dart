part of '../../screens/order/order_screen.dart';

class _PodChecklistRow extends StatelessWidget {
  const _PodChecklistRow({
    required this.completed,
    required this.busy,
    required this.idleIcon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.preview,
  });

  final bool completed;
  final bool busy;
  final IconData idleIcon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final Widget badge = KinetixStatusPill(
      label: completed ? l10n.orderPodDoneBadge : l10n.orderPodRequiredBadge,
      tone: completed ? KinetixTone.success : KinetixTone.accent,
      compact: true,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          container: true,
          button: true,
          enabled: onTap != null,
          child: MergeSemantics(
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      ExcludeSemantics(
                        child: busy
                            ? SizedBox(
                                width: 22,
                                child: Center(
                                  child: KinetixDotsLoader(
                                    dotSize: 4.5,
                                    spacing: 3,
                                    color: scheme.primary,
                                  ),
                                ),
                              )
                            : Icon(
                                completed ? Icons.check_circle : idleIcon,
                                size: 22,
                                color: completed
                                    ? semantic.success
                                    : scheme.onSurfaceVariant,
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(title, style: context.textTheme.titleMedium),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            if (scale >= 1.4) ...<Widget>[
                              const SizedBox(height: 8),
                              badge,
                            ],
                          ],
                        ),
                      ),
                      if (scale < 1.4) ...<Widget>[
                        const SizedBox(width: 10),
                        badge,
                      ],
                      const SizedBox(width: 6),
                      ExcludeSemantics(
                        child: Icon(
                          Icons.chevron_right,
                          size: 20,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (preview != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: preview,
          ),
      ],
    );
  }
}
