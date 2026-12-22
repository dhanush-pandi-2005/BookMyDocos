import 'package:material_ui/material_ui.dart';

/// Crisp vector stethoscope icon matching the BookMyDOC brand mark.
///
/// Drawn with [CustomPainter] so it renders consistently across every Flutter
/// SDK version and Android device without extra packages or icon fonts.
class StethoscopeIcon extends StatelessWidget {
  final double size;
  final Color color;
  final double strokeWidth;

  const StethoscopeIcon({
    super.key,
    this.size = 28,
    required this.color,
    this.strokeWidth = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _StethoscopePainter(
        color: color,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _StethoscopePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  const _StethoscopePainter({
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final Paint strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * (w / 28)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Earpiece tips
    canvas.drawLine(
      Offset(w * 0.20, h * 0.14),
      Offset(w * 0.26, h * 0.14),
      strokePaint,
    );
    canvas.drawLine(
      Offset(w * 0.48, h * 0.14),
      Offset(w * 0.54, h * 0.14),
      strokePaint,
    );

    // U-shaped binaural headset
    final Path headsetPath = Path()
      ..moveTo(w * 0.20, h * 0.14)
      ..lineTo(w * 0.20, h * 0.34)
      ..cubicTo(
        w * 0.20,
        h * 0.56,
        w * 0.54,
        h * 0.56,
        w * 0.54,
        h * 0.34,
      )
      ..lineTo(w * 0.54, h * 0.14);
    canvas.drawPath(headsetPath, strokePaint);

    // Flexible tubing down and looping up to chest piece
    final Path tubePath = Path()
      ..moveTo(w * 0.37, h * 0.505)
      ..lineTo(w * 0.37, h * 0.69)
      ..cubicTo(
        w * 0.37,
        h * 0.89,
        w * 0.78,
        h * 0.89,
        w * 0.78,
        h * 0.69,
      )
      ..lineTo(w * 0.78, h * 0.54);
    canvas.drawPath(tubePath, strokePaint);

    // Chest piece circle + inner dot
    final Offset chestCenter = Offset(w * 0.78, h * 0.43);
    canvas.drawCircle(chestCenter, w * 0.11, strokePaint);
    canvas.drawCircle(chestCenter, w * 0.036, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _StethoscopePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Circular soft-mint avatar featuring the BookMyDOC stethoscope mark.
class StethoscopeAvatar extends StatelessWidget {
  final double size;

  const StethoscopeAvatar({
    super.key,
    this.size = 58,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bgColor =
        isDark ? const Color(0xFF134E4A) : const Color(0xFFE6F3F2);
    final Color iconColor =
        isDark ? const Color(0xFF5EEAD4) : const Color(0xFF005B52);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: StethoscopeIcon(
        size: size * 0.54,
        color: iconColor,
        strokeWidth: 2.1,
      ),
    );
  }
}
