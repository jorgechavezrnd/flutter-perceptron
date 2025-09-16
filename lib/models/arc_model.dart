import 'package:perceptron_and_or/models/node_model.dart';

class ArcModel {
  NodeModel start, end;
  double weight;
  ArcModel(this.start, this.end, this.weight);
}
