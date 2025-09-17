import 'dart:async';

import 'package:flutter/material.dart';
import 'package:perceptron_and_or/enums/editor_mode.dart';
import 'package:perceptron_and_or/enums/node_type.dart';
import 'package:perceptron_and_or/enums/perceptron_type.dart';
import 'package:perceptron_and_or/figures/arcs_painter.dart';
import 'package:perceptron_and_or/figures/graph_painter.dart';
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
  EditorMode editorMode = EditorMode.addInputNode;
  List<NodeModel> nodes = [];
  List<ArcModel> arcs = [];
  List<StretchModel> stretches = [];
  int startNodeIndex = -1;
  late AnimationController _controller;
  Timer? _timer;
  int activeStretch = -1;
  int animationDurationMilliseconds = 1000;
  final double iconsSize = 30;
  double learningRate = -1; // 0.2
  double threshold = -1; // 0.4
  PerceptronType perceptronType = PerceptronType.or;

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
        title: const Text('R.N.'),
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
          buildStartStopButton(),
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
                            labelText: 'Índice Ap.',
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
                            labelText: 'Umbral',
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
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<PerceptronType>(
                          initialValue: perceptronType,
                          decoration: const InputDecoration(
                            labelText: 'Tipo',
                            border: OutlineInputBorder(),
                          ),
                          items: PerceptronType.values
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type.name.toUpperCase()),
                                ),
                              )
                              .toList(),
                          onChanged: (type) {
                            if (type != null) {
                              setState(() {
                                perceptronType = type;
                              });
                            }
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
                buildTrainingText(),
                buildGrapPainter(),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _cleanAll,
                icon: const Icon(Icons.clear_all),
                label: const Text('Limpiar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _setAnimationDuration,
                icon: const Icon(Icons.speed),
                label: const Text('Velocidad'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _testPerceptron,
                icon: const Icon(Icons.quiz),
                label: const Text('Probar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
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
      NodeType.perceptron => Colors.blue,
      NodeType.output => Colors.green,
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
          title: const Text('Ingresa el Peso'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(hintText: 'Peso'),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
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

  void _stopTraining() {
    setState(() {
      activeStretch = -1;
      _controller.stop();
      _timer?.cancel();
    });
  }

  void _startTraining() {
    if (nodes.isEmpty || arcs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Crea Nodos y Arcos'),
          backgroundColor: Colors.red,
        ),
      );
      _updateMode(EditorMode.stop);
      return;
    }

    if (learningRate == -1 || threshold == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Asigna un Índice de Aprendizaje y Umbral'),
          backgroundColor: Colors.red,
        ),
      );
      _updateMode(EditorMode.stop);
      return;
    }

    Map<List<int>, int> datosEntOr = {
      [0, 0]: 0,
      [0, 1]: 1,
      [1, 0]: 1,
      [1, 1]: 1,
    };

    Map<List<int>, int> datosEntAnd = {
      [0, 0]: 0,
      [0, 1]: 0,
      [1, 0]: 0,
      [1, 1]: 1,
    };

    final datosEnt = perceptronType == PerceptronType.or
        ? datosEntOr
        : datosEntAnd;

    _train(datosEnt);
  }

  void _train(Map<List<int>, int> datosEnt) async {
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

    threshold = t;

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
              nodes[3].color = Colors.green;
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

  Widget buildStartStopButton() {
    return editorMode == EditorMode.run
        ? IconButton(
            onPressed: () {
              _updateMode(EditorMode.stop);
              _stopTraining();
            },
            icon: Icon(Icons.stop_circle, color: Colors.blue, size: iconsSize),
          )
        : IconButton(
            onPressed: () {
              _updateMode(EditorMode.run);
              _startTraining();
            },
            icon: Icon(Icons.play_circle, color: Colors.blue, size: iconsSize),
          );
  }

  Widget buildTrainingText() {
    return Center(
      child: Text(
        editorMode == EditorMode.run ? 'Entrenando' : '',
        style: TextStyle(
          color: Colors.blue,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget buildGrapPainter() {
    return arcs.length > 2
        ? buildGraph(
            x1: 1,
            pointX1: arcs[0].weight,
            x2: 1,
            pointX2: arcs[1].weight,
          )
        : buildGraph(x1: 1, pointX1: 0, x2: 1, pointX2: 0);
  }

  Widget buildGraph({
    required double x1,
    required double pointX1,
    required double x2,
    required double pointX2,
  }) {
    return CustomPaint(
      size: Size(300, 250),
      painter: GraphPainter(x1: x1, pointX1: pointX1, x2: x2, pointX2: pointX2),
    );
  }

  void _cleanAll() {
    setState(() {
      nodes.clear();
      arcs.clear();
      stretches.clear();
      startNodeIndex = -1;
      activeStretch = -1;
      _controller.stop();
      _timer?.cancel();
      editorMode = EditorMode.addInputNode;
    });
  }

  void _setAnimationDuration() {
    final TextEditingController durationController = TextEditingController();
    durationController.text = animationDurationMilliseconds.toString();

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Configurar Velocidad de Animación'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Ingresa la duración en milisegundos:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: durationController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Milisegundos',
                  border: OutlineInputBorder(),
                  hintText: '1000',
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Valores más bajos = animación más rápida',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                int? newDuration = int.tryParse(durationController.text);

                if (newDuration == null ||
                    newDuration < 100 ||
                    newDuration > 5000) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Ingresa un valor entre 100 y 5000 milisegundos',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }

                setState(() {
                  animationDurationMilliseconds = newDuration;

                  // Cancel any running timer and dispose the controller
                  _timer?.cancel();
                  _controller.dispose();

                  // Update the AnimationController with new duration
                  _controller = AnimationController(
                    vsync: this,
                    duration: Duration(
                      milliseconds: animationDurationMilliseconds,
                    ),
                  );

                  _controller.addListener(() {
                    setState(() {});
                  });
                });

                Navigator.of(context).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Velocidad actualizada: ${newDuration}ms'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Aplicar'),
            ),
          ],
        );
      },
    );
  }

  void _testPerceptron() {
    // Check if we have the minimum required setup
    if (nodes.isEmpty || arcs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Crea Nodos y Arcos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (learningRate == -1 || threshold == -1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Asigna un Índice de Aprendizaje y Umbral'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (arcs.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Se necesitan al menos 2 arcos para probar'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Show test dialog
    _showTestDialog();
  }

  void _showTestDialog() {
    final TextEditingController input1Controller = TextEditingController();
    final TextEditingController input2Controller = TextEditingController();
    final TextEditingController thresholdDisplayController =
        TextEditingController();
    final TextEditingController resultController = TextEditingController();

    // Set the threshold display value
    thresholdDisplayController.text = threshold.toString();

    // Make the result field read-only
    resultController.text = '';

    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Probar Perceptrón'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: input1Controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Entrada 1 (0 o 1)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: input2Controller,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Entrada 2 (0 o 1)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: thresholdDisplayController,
                    readOnly: true,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'Umbral',
                      border: OutlineInputBorder(),
                      filled: true,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: resultController,
                    readOnly: true,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      fillColor: Colors.grey,
                      filled: true,
                    ),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cancelar'),
                ),
                TextButton(
                  onPressed: () {
                    int? input1 = int.tryParse(input1Controller.text);
                    int? input2 = int.tryParse(input2Controller.text);

                    if (input1 == null ||
                        input2 == null ||
                        (input1 != 0 && input1 != 1) ||
                        (input2 != 0 && input2 != 1)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Ingresa Entradas Válidas (0 o 1)'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    // Calculate result
                    List<double> inputs = [
                      input1.toDouble(),
                      input2.toDouble(),
                    ];
                    List<double> weights = [arcs[0].weight, arcs[1].weight];
                    int result = salida(inputs, weights, threshold);

                    // Update the result field
                    setDialogState(() {
                      resultController.text = result.toString();
                    });

                    // Update visual representation
                    setState(() {
                      if (nodes.length > 1) {
                        nodes[0].value = input1;
                        nodes[1].value = input2;
                      }
                      if (nodes.length > 3) {
                        nodes[3].value = result; // Output node
                      }
                    });
                  },
                  child: const Text('Probar'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
