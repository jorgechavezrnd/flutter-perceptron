import 'dart:math';
import 'package:flutter/material.dart';
import 'package:perceptron_and_or/enums/node_type.dart';
import 'package:perceptron_and_or/models/arc_model.dart';

class ArcsPainter extends CustomPainter {
  List<ArcModel> arcs;
  ArcsPainter(this.arcs);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black
      ..strokeWidth = 2;

    for (var arc in arcs) {
      canvas.drawLine(
        Offset(arc.start.x, arc.start.y),
        Offset(arc.end.x, arc.end.y),
        paint,
      );
      // Draw the weight above the line, offset perpendicular to the line
      final midX = (arc.start.x + arc.end.x) / 2;
      final midY = (arc.start.y + arc.end.y) / 2;
      final dx = arc.end.x - arc.start.x;
      final dy = arc.end.y - arc.start.y;
      final length = sqrt(dx * dx + dy * dy);
      double perpX = 0, perpY = 0;
      if (length != 0) {
        perpX = dy / length;
        perpY = -dx / length;
      }
      const separation = 18.0; // pixels above the line
      final labelX = midX + perpX * separation;
      final labelY = midY + perpY * separation;
      final textSpan = TextSpan(
        text: _isFromInputToPerceptron(arc) ? formatNumber(arc.weight) : '',
        style: TextStyle(
          color: Colors.black,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      final offset = Offset(
        labelX - textPainter.width / 2,
        labelY - textPainter.height / 2,
      );
      textPainter.paint(canvas, offset);
    }
  }

  bool _isFromInputToPerceptron(ArcModel arc) {
    return arc.start.type == NodeType.input &&
        arc.end.type == NodeType.perceptron;
  }

  String formatNumber(double number) => number.toString().substring(
    0,
    number.toString().length >= 5 ? 5 : number.toString().length,
  );

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
