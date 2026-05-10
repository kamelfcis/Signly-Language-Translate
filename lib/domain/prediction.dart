class Prediction {
  final String label;
  final double confidence;
  final int ts;

  const Prediction({
    required this.label,
    required this.confidence,
    required this.ts,
  });
}
