import 'dart:async';

import 'package:flutter/material.dart';
import 'package:perceptron_and_or/enums/editor_mode.dart';
import 'package:perceptron_and_or/enums/node_type.dart';
import 'package:perceptron_and_or/figures/arcs_painter.dart';
import 'package:perceptron_and_or/figures/nodes_painter.dart';
import 'package:perceptron_and_or/figures/stretches_painter.dart';
import 'package:perceptron_and_or/models/arc_model.dart';
import 'package:perceptron_and_or/models/node_model.dart';

import 'dart:math' as math;

import 'package:perceptron_and_or/models/stretch_model.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with TickerProviderStateMixin {
  void _stopTraining() {
    setState(() {
      activeStretch = -1;
      _controller.stop();
      _timer?.cancel();
    });
  }

  EditorMode editorMode = EditorMode.addInputNode;
  List<NodeModel> nodes = [];
  List<ArcModel> arcs = [];
  List<StretchModel> stretches = [];
  int startNodeIndex = -1;
  late AnimationController _controller;
  Timer? _timer;
  int activeStretch = -1;
  final animationDurationMilliseconds = 1000;
  final double iconsSize = 30;
  double learningRate = -1; // 0.2
  double threshold = -1; // 0.4

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: animationDurationMilliseconds),
    );

    _controller.addListener(() {
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      appBar: AppBar(
        title: const Text('Perceptron'),
        actions: [
          IconButton(
            onPressed: () => _updateMode(EditorMode.addInputNode),
            icon: Icon(
              Icons.input_outlined,
              color: (editorMode == EditorMode.addInputNode)
                  ? Colors.green
                  : Colors.red,
              size: iconsSize,
            ),
          ),
          IconButton(
            onPressed: () => _updateMode(EditorMode.addPerceptronNode),
            icon: Icon(
              Icons.psychology,
              color: (editorMode == EditorMode.addPerceptronNode)
                  ? Colors.green
                  : Colors.red,
              size: iconsSize,
            ),
          ),
          IconButton(
            onPressed: () => _updateMode(EditorMode.addOutputNode),
            icon: Icon(
              Icons.output_outlined,
              color: (editorMode == EditorMode.addOutputNode)
                  ? Colors.green
                  : Colors.red,
              size: iconsSize,
            ),
          ),
          IconButton(
            onPressed: () => _updateMode(EditorMode.addArc),
            icon: Icon(
              Icons.architecture,
              color: (editorMode == EditorMode.addArc)
                  ? Colors.green
                  : Colors.red,
              size: iconsSize,
            ),
          ),
          editorMode == EditorMode.run
              ? IconButton(
                  onPressed: () {
                    _updateMode(EditorMode.stop);
                    _stopTraining();
                  },
                  icon: Icon(
                    Icons.stop_circle,
                    color: Colors.blue,
                    size: iconsSize,
                  ),
                )
              : IconButton(
                  onPressed: () {
                    _updateMode(EditorMode.run);
                    _startTraining();
                  },
                  icon: Icon(
                    Icons.play_circle,
                    color: Colors.blue,
                    size: iconsSize,
                  ),
                ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // device size
          final double w = constraints.maxWidth;
          final double h = constraints.maxHeight;
          final double shortTest = math.min(w, h);

          // responsive parameters
          final double radius = shortTest * 0.07;

          return SizedBox.expand(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Learning Rate',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (value) {
                            setState(() {
                              learningRate =
                                  double.tryParse(value) ?? learningRate;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Threshold',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (value) {
                            setState(() {
                              threshold = double.tryParse(value) ?? threshold;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    children: [
                      CustomPaint(painter: ArcsPainter(arcs)),
                      CustomPaint(painter: NodesPainter(nodes)),
                      CustomPaint(
                        painter: StretchesPainter(
                          stretches,
                          _controller.value,
                          activeStretch,
                        ),
                      ),
                      GestureDetector(
                        onPanDown: (details) {
                          if (editorMode == EditorMode.addInputNode) {
                            _addNode(
                              details.localPosition.dx,
                              details.localPosition.dy,
                              radius,
                              -1,
                              NodeType.input,
                            );
                          } else if (editorMode ==
                              EditorMode.addPerceptronNode) {
                            _addNode(
                              details.localPosition.dx,
                              details.localPosition.dy,
                              radius,
                              -1,
                              NodeType.perceptron,
                            );
                          } else if (editorMode == EditorMode.addOutputNode) {
                            _addNode(
                              details.localPosition.dx,
                              details.localPosition.dy,
                              radius,
                              -1,
                              NodeType.output,
                            );
                          } else if (editorMode == EditorMode.addArc) {
                            _processAddArc(
                              details.localPosition.dx,
                              details.localPosition.dy,
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
                arcs.length > 2
                    ? buildPerceptronGraph(
                        x1: 1,
                        pointX1: arcs[0].weight,
                        x2: 1,
                        pointX2: arcs[1].weight,
                      )
                    : buildPerceptronGraph(
                        x1: 1,
                        pointX1: 0,
                        x2: 1,
                        pointX2: 0,
                      ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _updateMode(EditorMode editorMode) {
    setState(() {
      this.editorMode = editorMode;
    });
  }

  void _addNode(double x, double y, double radius, int value, NodeType type) {
    Color color = switch (type) {
      NodeType.input => Colors.purple,
      NodeType.perceptron => Colors.green,
      NodeType.output => Colors.blue,
    };

    setState(() {
      nodes.add(NodeModel(nodes.length + 1, x, y, radius, value, color, type));
    });
  }

  int _getNodeIndex(double x, double y) {
    for (int i = 0; i < nodes.length; i++) {
      double distance = math.sqrt(
        math.pow(nodes[i].x - x, 2) + math.pow(nodes[i].y - y, 2),
      );

      if (distance < nodes[i].radius) {
        return i;
      }
    }

    return -1;
  }

  void _processAddArc(double x, double y) {
    int nodeIndex = _getNodeIndex(x, y);

    if (nodeIndex > -1) {
      if (startNodeIndex == -1) {
        startNodeIndex = nodeIndex;
        return;
      }

      NodeModel startNode = nodes[startNodeIndex];
      startNodeIndex = -1;
      NodeModel endNode = nodes[nodeIndex];

      if (startNode.type == NodeType.input &&
          endNode.type == NodeType.perceptron) {
        _askForWeightAndAddArc(startNode, endNode);
      }

      if (startNode.type == NodeType.perceptron &&
          endNode.type == NodeType.output) {
        _addArc(startNode, endNode, -1);
      }
    }
  }

  void _askForWeightAndAddArc(NodeModel startNode, NodeModel endNode) {
    showDialog<double>(
      context: context,
      builder: (BuildContext context) {
        final TextEditingController controller = TextEditingController();
        return AlertDialog(
          title: const Text('Enter Arc Weight'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Weight'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                double value = double.tryParse(controller.text) ?? 0.0;
                Navigator.of(context).pop(value);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    ).then((weight) {
      if (weight != null) {
        _addArc(startNode, endNode, weight);
      }
    });
  }

  void _addArc(NodeModel startNode, NodeModel endNode, double weight) {
    setState(() {
      arcs.add(ArcModel(startNode, endNode, weight));

      if (startNode.type == NodeType.input &&
          endNode.type == NodeType.perceptron) {
        stretches.add(StretchModel(startNode, endNode, 1));
      }

      if (startNode.type == NodeType.perceptron &&
          endNode.type == NodeType.output) {
        stretches.add(StretchModel(startNode, endNode, 2));
      }
    });
  }

  void _startTraining() async {
    Map<List<int>, int> datosEnt = {
      [0, 0]: 0,
      [0, 1]: 1,
      [1, 0]: 1,
      [1, 1]: 1,
    };
    List<double> pesos = [arcs[0].weight, arcs[1].weight];
    double t = threshold;
    double l = learningRate;

    bool errores = true;

    while (errores) {
      errores = false;
      // entrenar perceptron
      for (var entry in datosEnt.entries) {
        List<int> k = entry.key;
        int y = entry.value;
        int z = salida(k.map((e) => e.toDouble()).toList(), pesos, t);

        await _startAnimation(k[0], k[1], pesos[0], pesos[1], y, z);

        if (z != y) {
          errores = true;
          // error
          int e = y - z;
          // calcular ajustes
          double deltaT = -(l * e);
          t += deltaT;
          for (int i = 0; i < k.length; i++) {
            double deltaW = l * e * k[i];
            pesos[i] += deltaW;
          }
        }
      }
    }

    print('Traning Finished!!!');
    _stopTraining();
    _updateMode(EditorMode.stop);
  }

  Future<void> _startAnimation(
    int x1,
    int x2,
    double w1,
    double w2,
    int y,
    int z,
  ) async {
    // SET INPUT VALUES
    nodes[0].value = x1;
    nodes[1].value = x2;
    // SET WEIGHTS
    arcs[0].weight = w1;
    arcs[1].weight = w2;

    _controller.repeat();
    List<int> stretchSequence = [];
    final completer = Completer<void>();
    _timer = Timer.periodic(
      Duration(milliseconds: animationDurationMilliseconds),
      (timer) {
        setState(() {
          _controller.reset();
          if (stretches.isNotEmpty) {
            StretchModel maxStretch = stretches.reduce(
              (a, b) => a.stretch > b.stretch ? a : b,
            );
            activeStretch = (activeStretch + 1) % (maxStretch.stretch + 1);

            if (activeStretch == 2) {
              nodes[3].value = z;
              if (z != y) {
                nodes[3].color = Colors.red;
              }
            }

            stretchSequence.add(activeStretch);
            if (stretchSequence.length > 4) {
              stretchSequence.removeAt(0);
            }

            // Check for the sequence [0, 1, 2, 0]
            if (stretchSequence.length == 4 &&
                stretchSequence[0] == 0 &&
                stretchSequence[1] == 1 &&
                stretchSequence[2] == 2 &&
                stretchSequence[3] == 0) {
              _stopTraining();
              nodes[3].value = -1;
              nodes[3].color = Colors.blue;
              if (!completer.isCompleted) completer.complete();
              return;
            }
          }
          _controller.repeat();
        });
      },
    );
    await completer.future;
  }

  int salida(List<double> k, List<double> pesos, double t) {
    double z = -t;
    for (int i = 0; i < k.length; i++) {
      z += k[i] * pesos[i];
    }
    return z >= 0 ? 1 : 0;
  }

  Widget buildPerceptronGraph({
    required double x1,
    required double pointX1,
    required double x2,
    required double pointX2,
  }) {
    return CustomPaint(
      size: Size(300, 250),
      painter: PerceptronGraphPainter(
        x1: x1,
        pointX1: pointX1,
        x2: x2,
        pointX2: pointX2,
      ),
    );
  }
}

class PerceptronGraphPainter extends CustomPainter {
  final double x1;
  final double pointX1;
  final double x2;
  final double pointX2;

  PerceptronGraphPainter({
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
      text: pointX1.toString(),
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
      text: pointX2.toString(),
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

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
