import 'package:flutter/material.dart';

class CanvasPainter extends CustomPainter {
  final List<Color> pixels;
  final int n;

  CanvasPainter(this.pixels, this.n);

  @override
  void paint(Canvas canvas, Size size) {
    double cellSize = size.width / n;

    for (int row = 0; row < n; row++) {
      for (int col = 0; col < n; col++) {
        Paint paint = Paint()..color = pixels[row * n + col];

        canvas.drawRect(
          Rect.fromLTWH(
            col * cellSize,
            row * cellSize,
            cellSize,
            cellSize,
          ),
          paint,
        );
      }
    }

    Paint gridPaint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 0.5;

    for (int i = 0; i <= n; i++) {
      canvas.drawLine(
        Offset(i * cellSize, 0),
        Offset(i * cellSize, size.height),
        gridPaint,
      );

      canvas.drawLine(
        Offset(0, i * cellSize),
        Offset(size.width, i * cellSize),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CanvasPainter oldDelegate) {
    return true;
  }
}
