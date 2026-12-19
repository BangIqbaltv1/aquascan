class History {
  final int? id;
  final String label;
  final double confidence;
  final String timestamp;
  final String imagePath;
  final String probabilities;

  const History({
    this.id,
    required this.label,
    required this.confidence,
    required this.timestamp,
    required this.imagePath,
    required this.probabilities,
  });
}