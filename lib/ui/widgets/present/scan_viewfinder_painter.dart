part of '../../screens/credential/present_screen.dart';

class _ScanViewfinderPainter extends CustomPainter {
  const _ScanViewfinderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double boxSize = min(size.width, size.height) * 0.62;
    final double left = (size.width - boxSize) / 2;
    final double top = (size.height - boxSize) / 2;
    final double right = left + boxSize;
    final double bottom = top + boxSize;
    const double corner = 22;

    final Paint halo = new Paint()
      ..color = const Color(0xB3000000)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.square;

    final Paint paint = new Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.square;

    for (final Paint p in <Paint>[halo, paint]) {
      canvas
        ..drawLine(Offset(left, top + corner), Offset(left, top), p)
        ..drawLine(Offset(left, top), Offset(left + corner, top), p)
        ..drawLine(Offset(right - corner, top), Offset(right, top), p)
        ..drawLine(Offset(right, top), Offset(right, top + corner), p)
        ..drawLine(Offset(left, bottom - corner), Offset(left, bottom), p)
        ..drawLine(Offset(left, bottom), Offset(left + corner, bottom), p)
        ..drawLine(Offset(right - corner, bottom), Offset(right, bottom), p)
        ..drawLine(Offset(right, bottom), Offset(right, bottom - corner), p);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanViewfinderPainter oldDelegate) =>
      oldDelegate.color != color;
}
