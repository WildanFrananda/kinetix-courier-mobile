import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_palette.dart';

class KinetixMark extends StatelessWidget {
  const KinetixMark({this.size = 32, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _KinetixMarkPainter()),
      ),
    );
  }
}

class _KinetixMarkPainter extends CustomPainter {
  const _KinetixMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 32.0;

    final Paint tilePaint = new Paint()
      ..color = KinetixPalette.darkTextPrimary
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(3.0 * scale)),
      tilePaint,
    );

    final Paint strokePaint = new Paint()
      ..color = KinetixPalette.darkCanvas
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
  bool shouldRepaint(covariant _KinetixMarkPainter oldDelegate) => false;
}
