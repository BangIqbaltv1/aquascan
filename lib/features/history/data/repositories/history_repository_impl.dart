import '../../domain/entities/history.dart';
import '../../domain/repositories/history_repository.dart';
import '../datasources/database_helper.dart';
import '../models/history_model.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final DatabaseHelper _dbHelper;
  HistoryRepositoryImpl(this._dbHelper);

  @override
  Future<void> saveHistory(History history) async {
    final model = HistoryModel(
      id: history.id,
      label: history.label,
      confidence: history.confidence,
      timestamp: history.timestamp,
      imagePath: history.imagePath,
      probabilities: history.probabilities,
    );
    await _dbHelper.insertHistory(model);
  }

  @override
  Future<List<History>> getHistories() async {
    return _dbHelper.getHistory();
  }

  @override
  Future<void> deleteHistory(int id) async {
    await _dbHelper.deleteHistory(id);
  }
}