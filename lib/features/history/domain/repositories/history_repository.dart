import '../entities/history.dart';

abstract class HistoryRepository {
  Future<void> saveHistory(History history);
  Future<List<History>> getHistories();
  Future<void> deleteHistory(int id);
}