import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

enum StatusBannerTone { error, success, info, warning }

class StatusBanner extends StatelessWidget {
  const StatusBanner({
    required this.message,
    this.tone = StatusBannerTone.error,
    this.liveRegion = true,
    super.key,
  });

  final String message;
  final StatusBannerTone tone;
  final bool liveRegion;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    final (Color bg, Color fg, IconData icon) = switch (tone) {
      StatusBannerTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline,
      ),
      StatusBannerTone.success => (
        semantic.successContainer,
        semantic.onSuccessContainer,
        Icons.check_circle_outline,
      ),
      StatusBannerTone.warning => (
        semantic.warningContainer,
        semantic.onWarningContainer,
        Icons.warning_amber_outlined,
      ),
      StatusBannerTone.info => (
        semantic.infoContainer,
        semantic.onInfoContainer,
        Icons.info_outline,
      ),
    };

    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: KinetixShapes.largeRadius,
          border: Border.all(color: fg.withValues(alpha: 0.24)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ExcludeSemantics(child: Icon(icon, size: 20, color: fg)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: context.textTheme.bodyMedium?.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
