import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_stage_step.dart';

part 'kinetix_stage_node.dart';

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
