part of '../../screens/chat/chat_thread_screen.dart';

class _ChatThreadHeaderSubtitle extends StatelessWidget {
  const _ChatThreadHeaderSubtitle({
    required this.counterpartOnline,
    this.orderNumber,
  });

  final bool counterpartOnline;
  final String? orderNumber;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final KinetixSemanticColors semantic = context.semanticColors;
    final ColorScheme scheme = context.colorScheme;

    return MergeSemantics(
      child: Row(
        children: <Widget>[
          ExcludeSemantics(
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: counterpartOnline ? semantic.success : scheme.outline,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              counterpartOnline
                  ? l10n.chatPresenceOnline
                  : l10n.chatPresenceOffline,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelSmall?.copyWith(
                color: counterpartOnline
                    ? semantic.success
                    : scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (orderNumber != null && orderNumber!.isNotEmpty) ...<Widget>[
            ExcludeSemantics(
              child: Text(
                ' · ',
                style: context.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Flexible(
              child: Text(
                l10n.chatOrderTag(orderNumber!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
