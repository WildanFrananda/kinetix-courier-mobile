import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';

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
