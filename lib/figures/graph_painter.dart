import 'package:flutter/material.dart';

class GraphPainter extends CustomPainter {
  final double x1;
  final double pointX1;
  final double x2;
  final double pointX2;

  GraphPainter({
    required this.x1,
    required this.pointX1,
    required this.x2,
    required this.pointX2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    // Define margins and graph area
    const margin = 40.0;
    final graphWidth = size.width - 2 * margin;
    final graphHeight = size.height - 2 * margin;

    // Draw axes
    // X-axis (horizontal)
    canvas.drawLine(
      Offset(margin, size.height - margin),
      Offset(size.width - margin, size.height - margin),
      paint,
    );

    // Y-axis (vertical)
    canvas.drawLine(
      Offset(margin, margin),
      Offset(margin, size.height - margin),
      paint,
    );

    // Draw axis labels
    // X2 label (bottom right)
    textPainter.text = TextSpan(
      text: 'x2',
      style: TextStyle(color: Colors.black, fontSize: 14),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(size.width - margin + 5, size.height - margin - 7),
    );

    // X1 label (top left)
    textPainter.text = TextSpan(
      text: 'x1',
      style: TextStyle(color: Colors.black, fontSize: 14),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(margin - 15, margin - 20));

    // Draw scale markers and labels
    // Y-axis markers (x1 values)
    final y1Position = margin + (1 - x1) * graphHeight; // x1 = 1
    final yPointPosition =
        margin + (1 - pointX1) * graphHeight; // pointX1 = 0.4

    // Draw x1 value marker and label
    canvas.drawLine(
      Offset(margin - 5, y1Position),
      Offset(margin + 5, y1Position),
      paint,
    );
    textPainter.text = TextSpan(
      text: x1.toString(),
      style: TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(margin - 25, y1Position - 6));

    // Draw pointX1 value marker and label
    canvas.drawLine(
      Offset(margin - 5, yPointPosition),
      Offset(margin + 5, yPointPosition),
      paint,
    );
    textPainter.text = TextSpan(
      text: formatNumber(pointX1),
      style: TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(margin - 30, yPointPosition - 6));

    // X-axis markers (x2 values)
    final x2Position = margin + (x2) * graphWidth; // x2 = 1
    final xPointPosition = margin + (pointX2) * graphWidth; // pointX2 = 0.6

    // Draw x2 value marker and label
    canvas.drawLine(
      Offset(x2Position, size.height - margin - 5),
      Offset(x2Position, size.height - margin + 5),
      paint,
    );
    textPainter.text = TextSpan(
      text: x2.toString(),
      style: TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x2Position - 5, size.height - margin + 10),
    );

    // Draw pointX2 value marker and label
    canvas.drawLine(
      Offset(xPointPosition, size.height - margin - 5),
      Offset(xPointPosition, size.height - margin + 5),
      paint,
    );
    textPainter.text = TextSpan(
      text: formatNumber(pointX2),
      style: TextStyle(color: Colors.black, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(xPointPosition - 10, size.height - margin + 10),
    );

    // Draw the line connecting the two points
    final linePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(margin, yPointPosition), // Start point (0, pointX1)
      Offset(xPointPosition, size.height - margin), // End point (pointX2, 0)
      linePaint,
    );

    // Draw points as asterisks
    final pointPaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 3;

    // Draw asterisk at (0, pointX1)
    _drawAsterisk(canvas, Offset(margin, yPointPosition), pointPaint);

    // Draw additional points along the line for visualization
    final numPoints = 4;
    for (int i = 1; i <= numPoints; i++) {
      final t = i / (numPoints + 1);
      final x = margin + t * (xPointPosition - margin);
      final y = yPointPosition + t * (size.height - margin - yPointPosition);
      _drawAsterisk(canvas, Offset(x, y), pointPaint);
    }

    // Draw asterisk at (pointX2, 0)
    _drawAsterisk(
      canvas,
      Offset(xPointPosition, size.height - margin),
      pointPaint,
    );
  }

  void _drawAsterisk(Canvas canvas, Offset center, Paint paint) {
    const size = 4.0;
    // Draw + shape
    canvas.drawLine(
      Offset(center.dx - size, center.dy),
      Offset(center.dx + size, center.dy),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - size),
      Offset(center.dx, center.dy + size),
      paint,
    );
    // Draw x shape
    canvas.drawLine(
      Offset(center.dx - size * 0.7, center.dy - size * 0.7),
      Offset(center.dx + size * 0.7, center.dy + size * 0.7),
      paint,
    );
    canvas.drawLine(
      Offset(center.dx - size * 0.7, center.dy + size * 0.7),
      Offset(center.dx + size * 0.7, center.dy - size * 0.7),
      paint,
    );
  }

  String formatNumber(double number) => number.toString().substring(
    0,
    number.toString().length >= 4 ? 4 : number.toString().length,
  );

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
