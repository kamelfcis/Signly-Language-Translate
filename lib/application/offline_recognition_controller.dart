import 'dart:typed_data';

import '../domain/contracts.dart';
import '../domain/landmarks.dart';
import '../domain/prediction.dart';
import 'prediction_post_processor.dart';

class OfflineRecognitionController {
  OfflineRecognitionController({
    required HandLandmarkExtractor landmarkExtractor,
    required GestureClassifier classifier,
    required PredictionPostProcessor postProcessor,
  })  : _landmarkExtractor = landmarkExtractor,
        _classifier = classifier,
        _postProcessor = postProcessor;

  final HandLandmarkExtractor _landmarkExtractor;
  final GestureClassifier _classifier;
  final PredictionPostProcessor _postProcessor;

  PredictionPostProcessor get postProcessor => _postProcessor;

  NormalizedLandmarks? _lastLandmarks;
  NormalizedLandmarks? get lastLandmarks => _lastLandmarks;

  Future<void> initialize() async {
    await _landmarkExtractor.initialize();
    await _classifier.load();
    await _postProcessor.loadSettings();
  }

  Future<Prediction?> onFrame({
    required Uint8List bytes,
    required int width,
    required int height,
    required int rotation,
  }) async {
    final landmarks = await _landmarkExtractor.processFrame(
      bytes: bytes,
      width: width,
      height: height,
      rotation: rotation,
    );
    if (landmarks == null) {
      return null;
    }

    _lastLandmarks = landmarks;
    final prediction = _classifier.classify(landmarks.features42);
    return _postProcessor.stable(prediction);
  }
}
