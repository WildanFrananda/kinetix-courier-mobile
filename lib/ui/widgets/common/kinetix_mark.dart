import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_palette.dart';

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

class _KinetixMarkPainter extends CustomPainter {
  const _KinetixMarkPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 32.0;

    final Paint tilePaint = new Paint()
      ..color = isDark
          ? KinetixPalette.darkTextPrimary
          : KinetixPalette.lightTextPrimary
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(4.0 * scale)),
      tilePaint,
    );

    final Paint strokePaint = new Paint()
      ..color = isDark
          ? KinetixPalette.darkCanvas
          : KinetixPalette.darkTextPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * scale
      ..strokeCap = StrokeCap.square;

    canvas
      ..drawLine(
        Offset(10 * scale, 7 * scale),
        Offset(10 * scale, 25 * scale),
        strokePaint,
      )
      ..drawLine(
        Offset(10 * scale, 16 * scale),
        Offset(22 * scale, 7.5 * scale),
        strokePaint,
      )
      ..drawLine(
        Offset(10 * scale, 16 * scale),
        Offset(22 * scale, 24.5 * scale),
        strokePaint,
      );

    final Paint dotPaint = new Paint()
      ..color = KinetixPalette.darkAccent
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(10 * scale, 16 * scale), 3.4 * scale, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _KinetixMarkPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
