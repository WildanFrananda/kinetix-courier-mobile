import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

abstract final class LayoutBreakpoints {
  static const double compact = 600;
  static const double expanded = 840;
  static const double formMaxWidth = 520;
  static const double contentMaxWidth = 720;
}

class AdaptivePageBody extends StatelessWidget {
  const AdaptivePageBody({
    required this.child,
    this.maxWidth = LayoutBreakpoints.formMaxWidth,
    this.centerVertically = false,
    this.fillViewport = false,
    this.scrollable = true,
    this.physics,
    this.scrollKey,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final bool centerVertically;
  final bool fillViewport;
  final bool scrollable;
  final ScrollPhysics? physics;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double horizontal =
              constraints.maxWidth >= LayoutBreakpoints.compact ? 28 : 20;
          final EdgeInsets padding = EdgeInsets.fromLTRB(
            horizontal,
            16,
            horizontal,
            28,
          );

          final Widget constrained = Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          );

          if (!scrollable) {
            return Padding(padding: padding, child: constrained);
          }

          if (centerVertically || fillViewport) {
            final double minHeight = max(
              0.0,
              constraints.maxHeight - padding.vertical,
            );

            return SingleChildScrollView(
              key: scrollKey,
              physics: physics,
              padding: padding,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Align(
                  alignment: centerVertically
                      ? Alignment.center
                      : Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: child,
                  ),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            key: scrollKey,
            physics: physics,
            padding: padding,
            child: constrained,
          );
        },
      ),
    );
  }
}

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

class ResponsiveKeyValueRow extends StatelessWidget {
  const ResponsiveKeyValueRow({
    required this.label,
    required this.value,
    this.tabularValue = false,
    this.emphasizeValue = false,
    super.key,
  });

  final String label;
  final String value;
  final bool tabularValue;
  final bool emphasizeValue;

  @override
  Widget build(BuildContext context) {
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final TextTheme textTheme = context.textTheme;
    final ColorScheme scheme = context.colorScheme;
    final TextStyle? valueStyle = textTheme.bodyLarge?.copyWith(
      fontWeight: emphasizeValue ? FontWeight.w600 : FontWeight.w500,
      fontFeatures: tabularValue
          ? const <FontFeature>[FontFeature.tabularFigures()]
          : null,
    );

    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: scale >= 1.4
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(value, style: valueStyle),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Flexible(
                    flex: 2,
                    child: Text(
                      label,
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 3,
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: valueStyle,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
