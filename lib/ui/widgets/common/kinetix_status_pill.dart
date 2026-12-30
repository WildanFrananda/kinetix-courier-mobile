import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

enum KinetixTone { neutral, accent, success, warning, info, error }

class KinetixStatusPill extends StatelessWidget {
  const KinetixStatusPill({
    required this.label,
    this.tone = KinetixTone.neutral,
    this.icon,
    this.compact = false,
    this.tabular = false,
    super.key,
  });

  final String label;
  final KinetixTone tone;
  final IconData? icon;
  final bool compact;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    final (Color bg, Color fg, Color border) = switch (tone) {
      KinetixTone.neutral => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
        scheme.outlineVariant,
      ),
      KinetixTone.accent => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.primary.withValues(alpha: 0.35),
      ),
      KinetixTone.success => (
        semantic.successContainer,
        semantic.onSuccessContainer,
        semantic.success.withValues(alpha: 0.35),
      ),
      KinetixTone.warning => (
        semantic.warningContainer,
        semantic.onWarningContainer,
        semantic.warning.withValues(alpha: 0.35),
      ),
      KinetixTone.info => (
        semantic.infoContainer,
        semantic.onInfoContainer,
        semantic.info.withValues(alpha: 0.35),
      ),
      KinetixTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        scheme.error.withValues(alpha: 0.35),
      ),
    };

    final double scale = MediaQuery.textScalerOf(context).scale(1);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: KinetixShapes.smallRadius,
        border: Border.all(color: border),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: compact ? 3 : 5,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              ExcludeSemantics(child: Icon(icon, size: 14, color: fg)),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: scale >= 1.4 ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.labelMedium?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w600,
                  fontFeatures: tabular
                      ? const <FontFeature>[FontFeature.tabularFigures()]
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class KinetixSectionHeader extends StatelessWidget {
  const KinetixSectionHeader({
    required this.title,
    this.countBadge,
    this.trailing,
    super.key,
  });

  final String title;
  final String? countBadge;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Semantics(
            header: true,
            child: MergeSemantics(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(title, style: context.textTheme.titleMedium),
                  ),
                  if (countBadge != null) ...<Widget>[
                    const SizedBox(width: 8),
                    KinetixStatusPill(
                      label: countBadge!,
                      tone: KinetixTone.accent,
                      compact: true,
                      tabular: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class KinetixIconBadge extends StatelessWidget {
  const KinetixIconBadge({
    required this.icon,
    this.tone = KinetixTone.accent,
    this.size = 56,
    this.iconSize = 28,
    super.key,
  });

  final IconData icon;
  final KinetixTone tone;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    final (Color bg, Color fg, Color border) = switch (tone) {
      KinetixTone.neutral => (
        scheme.surfaceContainerHigh,
        scheme.onSurface,
        scheme.outlineVariant,
      ),
      KinetixTone.accent => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        scheme.primary.withValues(alpha: 0.35),
      ),
      KinetixTone.success => (
        semantic.successContainer,
        semantic.onSuccessContainer,
        semantic.success.withValues(alpha: 0.35),
      ),
      KinetixTone.warning => (
        semantic.warningContainer,
        semantic.onWarningContainer,
        semantic.warning.withValues(alpha: 0.35),
      ),
      KinetixTone.info => (
        semantic.infoContainer,
        semantic.onInfoContainer,
        semantic.info.withValues(alpha: 0.35),
      ),
      KinetixTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        scheme.error.withValues(alpha: 0.35),
      ),
    };

    return ExcludeSemantics(
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: KinetixShapes.largeRadius,
            border: Border.all(color: border),
          ),
          child: SizedBox.square(
            dimension: size,
            child: Icon(icon, size: iconSize, color: fg),
          ),
        ),
      ),
    );
  }
}
