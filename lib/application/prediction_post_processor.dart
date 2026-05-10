import 'dart:collection';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/prediction.dart';

class PredictionPostProcessor {
  PredictionPostProcessor({
    this.confidenceThreshold = 0.65,
    this.windowSize = 5,
  });

  double confidenceThreshold;
  int windowSize;
  final Queue<Prediction> _window = Queue<Prediction>();
  String _lastEmitted = "";

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    confidenceThreshold = prefs.getDouble('confidence_threshold') ?? 0.65;
    windowSize = prefs.getInt('window_size') ?? 5;
  }

  void updateSettings({
    double? confidenceThreshold,
    int? windowSize,
  }) {
    if (confidenceThreshold != null) {
      this.confidenceThreshold = confidenceThreshold;
    }
    if (windowSize != null) {
      this.windowSize = windowSize;
    }
  }

  Prediction? stable(Prediction input) {
    if (input.confidence < confidenceThreshold) {
      return null;
    }

    _window.addLast(input);
    while (_window.length > windowSize) {
      _window.removeFirst();
    }

    final counts = <String, int>{};
    for (final p in _window) {
      counts[p.label] = (counts[p.label] ?? 0) + 1;
    }

    String bestLabel = input.label;
    int bestCount = 0;
    counts.forEach((label, count) {
      if (count > bestCount) {
        bestLabel = label;
        bestCount = count;
      }
    });

    if (bestCount < ((windowSize / 2).floor() + 1)) {
      return null;
    }

    if (bestLabel == _lastEmitted) {
      return null;
    }
    _lastEmitted = bestLabel;
    return Prediction(label: bestLabel, confidence: input.confidence, ts: input.ts);
  }
}
