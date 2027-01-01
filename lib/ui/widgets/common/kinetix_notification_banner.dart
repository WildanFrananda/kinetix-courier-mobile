import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';

class KinetixNotificationBanner extends StatelessWidget {
  const KinetixNotificationBanner({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.dismissTooltip,
    required this.onAction,
    required this.onDismiss,
    super.key,
  });

  final String title;
  final String body;
  final String actionLabel;
  final String dismissTooltip;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final bool largeText =
        MediaQuery.textScalerOf(context).scale(1) >= 1.4 ||
        MediaQuery.sizeOf(context).width < 360;

    const Widget badge = KinetixIconBadge(
      icon: Icons.notifications_active_outlined,
      tone: KinetixTone.warning,
      size: 36,
      iconSize: 20,
    );

    final Widget dismissButton = IconButton(
      key: const ValueKey<String>('notification-prompt-dismiss-button'),
      color: semantic.onWarningContainer,
      tooltip: dismissTooltip,
      onPressed: onDismiss,
      icon: const Icon(Icons.close, size: 18),
    );

    final Widget copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            style: textTheme.titleSmall?.copyWith(
              color: semantic.onWarningContainer,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          body,
          style: textTheme.bodySmall?.copyWith(
            color: semantic.onWarningContainer,
          ),
        ),
      ],
    );

    return Semantics(
      container: true,
      child: Card(
        color: semantic.warningContainer,
        shape: RoundedRectangleBorder(
          borderRadius: KinetixShapes.largeRadius,
          side: BorderSide(color: semantic.warning),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (largeText) ...<Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[badge, dismissButton],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 8),
                  child: copy,
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: badge,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: copy,
                      ),
                    ),
                    dismissButton,
                  ],
                ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilledButton.icon(
                  key: const ValueKey<String>(
                    'notification-prompt-action-button',
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onPressed: onAction,
                  icon: const Icon(Icons.notifications_outlined, size: 18),
                  label: Text(actionLabel),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
