import '../entities/history.dart';
import '../repositories/history_repository.dart';

class GetHistoryUsecase {
  final HistoryRepository _repository;
  GetHistoryUsecase(this._repository);

  Future<List<History>> call() => _repository.getHistories();
}