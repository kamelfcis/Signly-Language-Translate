import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../domain/contracts.dart';
import '../domain/prediction.dart';

class TfliteGestureClassifier implements GestureClassifier {
  Interpreter? _interpreter;
  late Map<int, String> _labels;

  @override
  Future<void> load() async {
    _interpreter = await Interpreter.fromAsset("assets/models/asl_classifier.tflite");
    final labelsRaw = await rootBundle.loadString("assets/models/labels.json");
    final parsed = jsonDecode(labelsRaw) as Map<String, dynamic>;
    _labels = parsed.map((k, v) => MapEntry(int.parse(k), v.toString()));
  }

  @override
  Prediction classify(List<double> features) {
    final interpreter = _interpreter;
    if (interpreter == null) {
      throw StateError("Classifier is not loaded");
    }
    if (features.length != 42) {
      throw ArgumentError("Expected 42 features, got ${features.length}");
    }

    final input = [List<double>.from(features)];
    final output = [List<double>.filled(37, 0)];
    interpreter.run(input, output);

    final probs = output[0];
    int bestIdx = 0;
    double bestScore = probs[0];
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > bestScore) {
        bestScore = probs[i];
        bestIdx = i;
      }
    }

    return Prediction(
      label: _labels[bestIdx] ?? "?",
      confidence: bestScore,
      ts: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
