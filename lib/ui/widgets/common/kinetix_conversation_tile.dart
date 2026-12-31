import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

class KinetixConversationTile extends StatelessWidget {
  const KinetixConversationTile({
    required this.counterpartLabel,
    required this.previewText,
    required this.timestampLabel,
    required this.presenceLabel,
    required this.counterpartOnline,
    required this.unreadCount,
    required this.onTap,
    super.key,
    this.orderTag,
    this.semanticsLabel,
  });

  final String counterpartLabel;
  final String previewText;
  final String timestampLabel;
  final String presenceLabel;
  final bool counterpartOnline;
  final int unreadCount;
  final String? orderTag;
  final String? semanticsLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final Color presenceColor = counterpartOnline
        ? semantic.success
        : scheme.outline;
    final bool largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.4;

    final TextStyle? titleStyle = context.textTheme.titleSmall?.copyWith(
      fontWeight: unreadCount > 0 ? FontWeight.w700 : FontWeight.w600,
    );
    final TextStyle? timestampStyle = context.textTheme.labelSmall?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    return Semantics(
      container: true,
      button: true,
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 74),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ExcludeSemantics(
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: KinetixShapes.largeRadius,
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Icon(
                      Icons.forum_outlined,
                      size: 20,
                      color: scheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (largeText) ...<Widget>[
                        Text(
                          counterpartLabel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: titleStyle,
                        ),
                        if (timestampLabel.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(timestampLabel, style: timestampStyle),
                        ],
                      ] else
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                counterpartLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: titleStyle,
                              ),
                            ),
                            if (timestampLabel.isNotEmpty) ...<Widget>[
                              const SizedBox(width: 8),
                              Text(timestampLabel, style: timestampStyle),
                            ],
                          ],
                        ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              ExcludeSemantics(
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: presenceColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                presenceLabel,
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: counterpartOnline
                                      ? semantic.success
                                      : scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          if (orderTag != null && orderTag!.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerHigh,
                                borderRadius: KinetixShapes.smallRadius,
                                border: Border.all(
                                  color: scheme.outlineVariant,
                                ),
                              ),
                              child: Text(
                                orderTag!,
                                style: context.textTheme.labelSmall?.copyWith(
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              previewText,
                              maxLines: largeText ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: unreadCount > 0
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight: unreadCount > 0
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                          if (unreadCount > 0) ...<Widget>[
                            const SizedBox(width: 8),
                            Container(
                              constraints: const BoxConstraints(
                                minWidth: 22,
                                minHeight: 22,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                borderRadius: KinetixShapes.mediumRadius,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: context.textTheme.labelSmall?.copyWith(
                                  color: scheme.onPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
