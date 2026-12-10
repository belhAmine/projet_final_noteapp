import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({
    super.key,
    this.size = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Colors.white,
            Color(0xFFE9DFFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4034218C),
            blurRadius: 25,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size * 0.7, size * 0.7),
          painter: LogoPainter(),
        ),
      ),
    );
  }
}

class LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    final contour = Paint()
      ..color = const Color(0xFF6D5CE8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Carnet.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(17, 8, 62, 82),
        const Radius.circular(10),
      ),
      contour,
    );

    // Lignes du carnet.
    canvas.drawLine(
      const Offset(31, 29),
      const Offset(65, 29),
      contour,
    );

    canvas.drawLine(
      const Offset(31, 44),
      const Offset(61, 44),
      contour,
    );

    canvas.drawLine(
      const Offset(31, 59),
      const Offset(48, 59),
      contour,
    );

    // Crayon.
    final crayon = Path()
      ..moveTo(52, 75)
      ..lineTo(83, 44)
      ..lineTo(94, 55)
      ..lineTo(63, 86)
      ..lineTo(48, 90)
      ..close();

    final remplissage = Paint()
      ..color = const Color(0xFF6D5CE8)
      ..style = PaintingStyle.fill;

    canvas.drawPath(crayon, remplissage);

    final bordure = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(crayon, bordure);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant LogoPainter oldDelegate) {
    return false;
  }
}