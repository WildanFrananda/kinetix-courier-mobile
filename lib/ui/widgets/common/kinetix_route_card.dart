import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

class KinetixStageStep {
  const KinetixStageStep({required this.label, required this.semanticsLabel});

  final String label;
  final String semanticsLabel;
}

class KinetixStageStepper extends StatelessWidget {
  const KinetixStageStepper({
    required this.steps,
    required this.activeIndex,
    super.key,
  });

  final List<KinetixStageStep> steps;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final bool isDark = scheme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isDark
            ? scheme.surfaceContainerLow
            : scheme.surfaceContainerLowest,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    for (int i = 0; i < steps.length; i++) ...<Widget>[
                      _StageNode(
                        completed: i < activeIndex,
                        active: i == activeIndex,
                        successColor: semantic.success,
                        onSuccessColor: semantic.onSuccess,
                        accentColor: scheme.primary,
                        mutedBorder: scheme.outline,
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            height: 2,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            color: i < activeIndex
                                ? semantic.success
                                : scheme.outlineVariant,
                          ),
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    for (int i = 0; i < steps.length; i++)
                      Expanded(
                        child: Semantics(
                          selected: i == activeIndex,
                          label: steps[i].semanticsLabel,
                          child: ExcludeSemantics(
                            child: Text(
                              steps[i].label,
                              textAlign: i == 0
                                  ? TextAlign.start
                                  : i == steps.length - 1
                                  ? TextAlign.end
                                  : TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.labelMedium?.copyWith(
                                color: i == activeIndex
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight: i == activeIndex
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StageNode extends StatelessWidget {
  const _StageNode({
    required this.completed,
    required this.active,
    required this.successColor,
    required this.onSuccessColor,
    required this.accentColor,
    required this.mutedBorder,
  });

  final bool completed;
  final bool active;
  final Color successColor;
  final Color onSuccessColor;
  final Color accentColor;
  final Color mutedBorder;

  @override
  Widget build(BuildContext context) {
    if (completed) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: successColor,
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 20,
            child: Icon(Icons.check, size: 14, color: onSuccessColor),
          ),
        ),
      );
    }

    if (active) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: SizedBox.square(
            dimension: 20,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: const SizedBox.square(dimension: 11),
              ),
            ),
          ),
        ),
      );
    }

    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: mutedBorder, width: 1.5),
        ),
        child: const SizedBox.square(dimension: 16),
      ),
    );
  }
}

class KinetixRouteStopsCard extends StatelessWidget {
  const KinetixRouteStopsCard({
    required this.pickupTitle,
    required this.pickupAddress,
    required this.pickupNavigateTooltip,
    required this.onNavigatePickup,
    required this.dropoffTitle,
    required this.dropoffAddress,
    required this.dropoffNavigateTooltip,
    required this.onNavigateDropoff,
    required this.highlightDropoff,
    super.key,
  });

  final String pickupTitle;
  final String pickupAddress;
  final String pickupNavigateTooltip;
  final VoidCallback onNavigatePickup;
  final String dropoffTitle;
  final String dropoffAddress;
  final String dropoffNavigateTooltip;
  final VoidCallback onNavigateDropoff;
  final bool highlightDropoff;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _RouteStopRow(
              icon: Icons.storefront_outlined,
              nodeBg: semantic.infoContainer,
              nodeFg: semantic.onInfoContainer,
              title: pickupTitle,
              address: pickupAddress,
              navigateTooltip: pickupNavigateTooltip,
              onNavigate: onNavigatePickup,
              emphasizeNavigate: !highlightDropoff,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 36,
                    child: Center(
                      child: Container(
                        width: 2,
                        height: 20,
                        color: scheme.outlineVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Divider(height: 1)),
                ],
              ),
            ),
            _RouteStopRow(
              icon: Icons.location_on_outlined,
              nodeBg: scheme.primaryContainer,
              nodeFg: scheme.onPrimaryContainer,
              title: dropoffTitle,
              address: dropoffAddress,
              navigateTooltip: dropoffNavigateTooltip,
              onNavigate: onNavigateDropoff,
              emphasizeNavigate: highlightDropoff,
            ),
          ],
        ),
      ),
    );
  }
}

class _RouteStopRow extends StatelessWidget {
  const _RouteStopRow({
    required this.icon,
    required this.nodeBg,
    required this.nodeFg,
    required this.title,
    required this.address,
    required this.navigateTooltip,
    required this.onNavigate,
    required this.emphasizeNavigate,
  });

  final IconData icon;
  final Color nodeBg;
  final Color nodeFg;
  final String title;
  final String address;
  final String navigateTooltip;
  final VoidCallback onNavigate;
  final bool emphasizeNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: nodeBg,
              shape: BoxShape.circle,
              border: Border.all(color: nodeFg.withValues(alpha: 0.25)),
            ),
            child: SizedBox.square(
              dimension: 36,
              child: Icon(icon, size: 18, color: nodeFg),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: context.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  address,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: emphasizeNavigate
                ? scheme.primaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: KinetixShapes.mediumRadius,
            border: Border.all(
              color: emphasizeNavigate
                  ? scheme.primary.withValues(alpha: 0.45)
                  : scheme.outlineVariant,
            ),
          ),
          child: IconButton(
            tooltip: navigateTooltip,
            onPressed: onNavigate,
            color: emphasizeNavigate
                ? scheme.onPrimaryContainer
                : scheme.onSurface,
            icon: const Icon(Icons.near_me_outlined, size: 20),
          ),
        ),
      ],
    );
  }
}

class KinetixMiniRoutePreview extends StatelessWidget {
  const KinetixMiniRoutePreview({
    required this.pickupPrimary,
    required this.dropoffPrimary,
    required this.pickupSemanticsPrefix,
    required this.dropoffSemanticsPrefix,
    this.pickupSecondary,
    this.dropoffSecondary,
    super.key,
  });

  final String pickupPrimary;
  final String? pickupSecondary;
  final String dropoffPrimary;
  final String? dropoffSecondary;
  final String pickupSemanticsPrefix;
  final String dropoffSemanticsPrefix;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _MiniStopRow(
          marker: ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: semantic.info,
                shape: BoxShape.circle,
              ),
              child: const SizedBox.square(dimension: 9),
            ),
          ),
          semanticsPrefix: pickupSemanticsPrefix,
          primary: pickupPrimary,
          secondary: pickupSecondary,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 7, top: 2, bottom: 2),
          child: Container(width: 1.5, height: 14, color: scheme.outline),
        ),
        _MiniStopRow(
          marker: ExcludeSemantics(
            child: Icon(Icons.location_on, size: 15, color: scheme.primary),
          ),
          semanticsPrefix: dropoffSemanticsPrefix,
          primary: dropoffPrimary,
          secondary: dropoffSecondary,
        ),
      ],
    );
  }
}

class _MiniStopRow extends StatelessWidget {
  const _MiniStopRow({
    required this.marker,
    required this.semanticsPrefix,
    required this.primary,
    this.secondary,
  });

  final Widget marker;
  final String semanticsPrefix;
  final String primary;
  final String? secondary;

  @override
  Widget build(BuildContext context) {
    final String spoken = secondary != null && secondary!.isNotEmpty
        ? '$semanticsPrefix: $primary, $secondary'
        : '$semanticsPrefix: $primary';

    return Semantics(
      label: spoken,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(width: 16, height: 20, child: Center(child: marker)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    primary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (secondary != null && secondary!.isNotEmpty)
                    Text(
                      secondary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
