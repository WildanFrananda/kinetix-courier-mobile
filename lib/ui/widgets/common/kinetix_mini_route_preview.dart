import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

part 'kinetix_mini_stop_row.dart';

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
