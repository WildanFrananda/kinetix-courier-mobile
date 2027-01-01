import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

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
