part of '../../screens/tracking/tracking_screen.dart';

class _DispatchHistoryRow extends StatelessWidget {
  const _DispatchHistoryRow({required this.order, this.onTap});

  final Order order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final String? fee = order.formattedShippingFee;
    final String? recipient = order.recipientName?.trim();
    final KinetixTone statusTone = switch (order.status) {
      OrderStatus.delivered => KinetixTone.success,
      OrderStatus.assigned => KinetixTone.info,
      OrderStatus.pickedUp => KinetixTone.accent,
      OrderStatus.cancelled => KinetixTone.error,
      OrderStatus.pending => KinetixTone.neutral,
    };

    final String subtitle = <String>[
      if (recipient != null && recipient.isNotEmpty) recipient,
      order.dropoffSummary,
    ].join(' · ');

    final Widget feeText = fee != null
        ? Text(
            fee,
            style: context.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          )
        : const SizedBox.shrink();

    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    Text(
                      order.localizedTitle(l10n),
                      style: context.textTheme.titleMedium?.copyWith(
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    KinetixStatusPill(
                      label: order.status.localizedLabel(l10n),
                      tone: statusTone,
                      compact: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (scale >= 1.4 && fee != null) ...<Widget>[
                  const SizedBox(height: 6),
                  feeText,
                ],
              ],
            ),
          ),
          if (scale < 1.4 && fee != null) ...<Widget>[
            const SizedBox(width: 12),
            feeText,
          ],
          if (onTap != null) ...<Widget>[
            const SizedBox(width: 4),
            ExcludeSemantics(
              child: Icon(
                Icons.chevron_right,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) {
      return MergeSemantics(child: content);
    }

    return Semantics(
      container: true,
      button: true,
      enabled: true,
      child: MergeSemantics(
        child: InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
