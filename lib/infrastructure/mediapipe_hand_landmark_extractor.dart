import 'package:flutter/services.dart';

import '../domain/contracts.dart';
import '../domain/landmarks.dart';

class MediaPipeHandLandmarkExtractor implements HandLandmarkExtractor {
  static const MethodChannel _channel = MethodChannel("asl/offline/landmarks");

  @override
  Future<void> initialize() async {
    await _channel.invokeMethod("initializeHandLandmarker");
  }

  @override
  Future<NormalizedLandmarks?> processFrame({
    required Uint8List bytes,
    required int width,
    required int height,
    required int rotation,
  }) async {
    final response = await _channel.invokeMapMethod<String, dynamic>(
      "processFrame",
      {
        "bytes": bytes,
        "width": width,
        "height": height,
        "rotation": rotation,
      },
    );

    if (response == null) {
      return null;
    }

    final rawFeatures = response["features42"] as List<dynamic>?;
    if (rawFeatures == null || rawFeatures.length != 42) {
      return null;
    }

    final features = rawFeatures.map((e) => (e as num).toDouble()).toList(growable: false);
    final ts = (response["ts"] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;
    return NormalizedLandmarks(features42: features, ts: ts);
  }
}
