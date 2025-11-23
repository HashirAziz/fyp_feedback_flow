import 'package:flutter/material.dart';

class ScanWindowOverlay extends CustomPainter {
  final Rect scanWindow;

  const ScanWindowOverlay({required this.scanWindow});

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint =
        Paint()
          ..color = Colors.black54
          ..style = PaintingStyle.fill;

    // Draw background overlay
    final backgroundPath =
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final scanWindowPath = Path()..addRect(scanWindow);
    final combinedPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      scanWindowPath,
    );

    canvas.drawPath(combinedPath, backgroundPaint);

    // Draw scan window border
    final borderPaint =
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;

    canvas.drawRect(scanWindow, borderPaint);

    // Draw corner accents
    final cornerPaint =
        Paint()
          ..color = Colors.blue
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.0
          ..strokeCap = StrokeCap.round;

    const cornerLength = 25.0;
    const cornerPadding = 2.0;

    // Top-left corner
    canvas.drawLine(
      scanWindow.topLeft + const Offset(cornerPadding, cornerPadding),
      scanWindow.topLeft + const Offset(cornerLength, cornerPadding),
      cornerPaint,
    );
    canvas.drawLine(
      scanWindow.topLeft + const Offset(cornerPadding, cornerPadding),
      scanWindow.topLeft + const Offset(cornerPadding, cornerLength),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      scanWindow.topRight -
          const Offset(cornerLength, 0) +
          const Offset(-cornerPadding, cornerPadding),
      scanWindow.topRight + const Offset(-cornerPadding, cornerPadding),
      cornerPaint,
    );
    canvas.drawLine(
      scanWindow.topRight + const Offset(-cornerPadding, cornerPadding),
      scanWindow.topRight + const Offset(-cornerPadding, cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      scanWindow.bottomLeft + const Offset(cornerPadding, -cornerPadding),
      scanWindow.bottomLeft + const Offset(cornerLength, -cornerPadding),
      cornerPaint,
    );
    canvas.drawLine(
      scanWindow.bottomLeft + const Offset(cornerPadding, -cornerPadding),
      scanWindow.bottomLeft + const Offset(cornerPadding, -cornerLength),
      cornerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      scanWindow.bottomRight -
          const Offset(cornerLength, 0) +
          const Offset(-cornerPadding, -cornerPadding),
      scanWindow.bottomRight + const Offset(-cornerPadding, -cornerPadding),
      cornerPaint,
    );
    canvas.drawLine(
      scanWindow.bottomRight + const Offset(-cornerPadding, -cornerPadding),
      scanWindow.bottomRight + const Offset(-cornerPadding, -cornerLength),
      cornerPaint,
    );

    // Draw scan window label
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'POSITION QR CODE HERE',
        style: TextStyle(
          color: Colors.white.withValues(alpha: (0.8)),
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(scanWindow.center.dx - textPainter.width / 2, scanWindow.top - 40),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
