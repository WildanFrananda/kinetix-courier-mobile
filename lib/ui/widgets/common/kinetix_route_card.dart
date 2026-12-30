import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

part 'kinetix_mini_stop_row.dart';
part 'kinetix_route_stop_row.dart';
part 'kinetix_stage_node.dart';

class KinetixStageStep {
  const KinetixStageStep({required this.label, required this.semanticsLabel});

  final String label;
  final String semanticsLabel;
}

class KinetixStageStepper extends StatelessWidget {
  const KinetixStageStepper({
    required this.steps,
    required this.activeIndex,
    this.framed = false,
    super.key,
  });

  final List<KinetixStageStep> steps;
  final int activeIndex;
  final bool framed;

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
        borderRadius: framed ? KinetixShapes.largeRadius : null,
        border: framed
            ? Border.all(color: scheme.outlineVariant)
            : Border(bottom: BorderSide(color: scheme.outlineVariant)),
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
                          selected:
                              i == activeIndex ||
                              (activeIndex >= steps.length &&
                                  i == steps.length - 1),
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
                                color:
                                    i == activeIndex ||
                                        (activeIndex >= steps.length &&
                                            i == steps.length - 1)
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                                fontWeight:
                                    i == activeIndex ||
                                        (activeIndex >= steps.length &&
                                            i == steps.length - 1)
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
    this.highlightPickup = false,
    this.highlightDropoff = false,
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
  final bool highlightPickup;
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
              emphasizeNavigate: highlightPickup,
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
