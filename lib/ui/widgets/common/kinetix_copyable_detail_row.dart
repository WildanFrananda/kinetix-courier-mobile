import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_pod_preview.dart';

class KinetixCopyableDetailRow extends StatelessWidget {
  const KinetixCopyableDetailRow({
    required this.label,
    required this.value,
    required this.copyTooltip,
    required this.copiedMessage,
    this.copyValue,
    this.tabularValue = false,
    this.emphasizeValue = false,
    super.key,
  });

  final String label;
  final String value;
  final String? copyValue;
  final String copyTooltip;
  final String copiedMessage;
  final bool tabularValue;
  final bool emphasizeValue;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final ColorScheme scheme = context.colorScheme;
    final TextStyle? valueStyle = textTheme.bodyLarge?.copyWith(
      fontWeight: emphasizeValue ? FontWeight.w600 : FontWeight.w500,
      fontFeatures: tabularValue
          ? const <FontFeature>[FontFeature.tabularFigures()]
          : null,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: MergeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(value, style: valueStyle),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          KinetixCopyButton(
            value: copyValue ?? value,
            tooltip: copyTooltip,
            copiedMessage: copiedMessage,
          ),
        ],
      ),
    );
  }
}
