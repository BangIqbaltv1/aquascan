import '../../domain/entities/history.dart';

class HistoryModel extends History {
  const HistoryModel({
    super.id,
    required super.label,
    required super.confidence,
    required super.timestamp,
    required super.imagePath,
    required super.probabilities,
  });

  factory HistoryModel.fromMap(Map<String, dynamic> map) => HistoryModel(
        id: map['id'] as int?,
        label: map['label'] as String,
        confidence: (map['confidence'] as num).toDouble(),
        timestamp: map['timestamp'] as String,
        imagePath: map['imagePath'] as String,
        probabilities: map['probabilities'] as String,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'confidence': confidence,
        'timestamp': timestamp,
        'imagePath': imagePath,
        'probabilities': probabilities,
      };
}