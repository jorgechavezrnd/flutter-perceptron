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
  final animationDurationSeconds = 1;
  final double iconsSize = 30;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: animationDurationSeconds),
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
                      showDialog<int>(
                        context: context,
                        builder: (BuildContext context) {
                          final TextEditingController controller =
                              TextEditingController();
                          return AlertDialog(
                            title: const Text('Enter Node Value'),
                            content: TextField(
                              controller: controller,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: 'Value',
                              ),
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
                                  int value =
                                      int.tryParse(controller.text) ?? 0;
                                  Navigator.of(context).pop(value);
                                },
                                child: const Text('OK'),
                              ),
                            ],
                          );
                        },
                      ).then((value) {
                        if (value != null) {
                          _addNode(
                            details.localPosition.dx,
                            details.localPosition.dy,
                            radius,
                            value,
                            NodeType.input,
                          );
                        }
                      });
                    } else if (editorMode == EditorMode.addPerceptronNode) {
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

  void _startTraining() {
    _controller.repeat();

    _timer = Timer.periodic(Duration(seconds: animationDurationSeconds), (
      timer,
    ) {
      setState(() {
        _controller.reset();
        if (stretches.isNotEmpty) {
          StretchModel maxStretch = stretches.reduce(
            (a, b) => a.stretch > b.stretch ? a : b,
          );

          activeStretch = (activeStretch + 1) % (maxStretch.stretch + 1);
        }
        _controller.repeat();
      });
    });
  }
}
