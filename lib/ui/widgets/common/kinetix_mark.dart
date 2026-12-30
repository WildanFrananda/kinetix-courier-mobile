import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_palette.dart';

part 'kinetix_mark_painter.dart';

class KinetixMark extends StatelessWidget {
  const KinetixMark({this.size = 32, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(painter: _KinetixMarkPainter(isDark: isDark)),
      ),
    );
  }
}
