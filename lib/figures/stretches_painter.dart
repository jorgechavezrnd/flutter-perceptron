import 'package:flutter/material.dart';
import 'package:perceptron_and_or/models/stretch_model.dart';

class StretchesPainter extends CustomPainter {
  List<StretchModel> stretches;
  double progress;
  int activeStretch;

  StretchesPainter(this.stretches, this.progress, this.activeStretch);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.amber;

    double t = progress;
    dynamic w = 1 - t;
    Offset center;

    for (final stretch in stretches) {
      if (stretch.stretch == activeStretch) {
        final b0 = Offset(stretch.start.x, stretch.start.y);
        final b1 = Offset(stretch.end.x, stretch.end.y);
        center = b0 * w + b1 * t;
        canvas.drawCircle(center, 10, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
