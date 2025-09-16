import 'package:flutter/material.dart';
import 'package:perceptron_and_or/enums/node_type.dart';

class NodeModel {
  int id;
  double x, y, radius;
  int value;
  Color color;
  NodeType type;

  NodeModel(
    this.id,
    this.x,
    this.y,
    this.radius,
    this.value,
    this.color,
    this.type,
  );
}
