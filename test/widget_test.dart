import 'package:flutter_test/flutter_test.dart';
import 'package:aquascan_app/features/history/data/models/history_model.dart';
import 'package:aquascan_app/features/scan/presentation/cubit/scan_state.dart';

void main() {
  test('HistoryModel toMap dan fromMap berjalan benar', () {
    final model = HistoryModel(
      label: 'natural_polution',
      confidence: 0.95,
      timestamp: '2026-12-19 10:00:00',
      imagePath: '/tmp/aqua.jpg',
      probabilities: '{"natural_polution":0.95}',
    );

    final map = model.toMap();
    final parsed = HistoryModel.fromMap({...map, 'id': 1});

    expect(parsed.id, 1);
    expect(parsed.label, 'natural_polution');
    expect(parsed.confidence, 0.95);
    expect(parsed.imagePath, '/tmp/aqua.jpg');
  });

  test('ScanState copyWith memperbarui state dengan benar', () {
    const state = ScanState(isModelLoaded: true);
    final updated = state.copyWith(
      imagePath: '/tmp/img.jpg',
      results: {'natural_polution': 0.9},
      isAnalyzing: false,
    );

    expect(updated.isModelLoaded, true);
    expect(updated.imagePath, '/tmp/img.jpg');
    expect(updated.results?['natural_polution'], 0.9);
  });
}