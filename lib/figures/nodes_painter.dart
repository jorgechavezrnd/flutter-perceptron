import 'package:flutter/material.dart';
import 'package:perceptron_and_or/enums/node_type.dart';
import 'package:perceptron_and_or/models/node_model.dart';

class NodesPainter extends CustomPainter {
  List<NodeModel> nodes;
  NodesPainter(this.nodes);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..style = PaintingStyle.fill;

    for (var node in nodes) {
      paint.color = node.color;
      canvas.drawCircle(Offset(node.x, node.y), node.radius, paint);
      // Draw the value in the center of the circle
      final textSpan = TextSpan(
        text: node.type == NodeType.input ? node.value.toString() : '',
        style: TextStyle(
          color: Colors.black,
          fontSize: node.radius * 0.8,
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
        node.x - textPainter.width / 2,
        node.y - textPainter.height / 2,
      );
      textPainter.paint(canvas, offset);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
