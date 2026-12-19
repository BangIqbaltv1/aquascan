import '../entities/history.dart';
import '../repositories/history_repository.dart';

class SaveHistoryUsecase {
  final HistoryRepository _repository;
  SaveHistoryUsecase(this._repository);

  Future<void> call(History history) => _repository.saveHistory(history);
}