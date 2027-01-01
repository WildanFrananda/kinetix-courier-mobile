import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';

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
